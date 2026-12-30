import 'package:shared_kernel/shared_kernel.dart';
import 'package:test/test.dart';

final class _Task extends Entity<String> {
  const _Task(this.id, this.title);
  @override
  final String id;
  final String title;
  @override
  List<Object?> get props => [id, title];
}

final class _Person extends Entity<String> {
  const _Person(this.id);
  @override
  final String id;
  @override
  List<Object?> get props => [id];
}

final class _Email extends ValueObject<String> {
  const _Email(super.value);
  @override
  List<Validator<String>> get validators => const [NotBlank(field: 'email'), EmailShape(field: 'email')];
}

final class _Tags extends ValueObject<List<String>> {
  const _Tags(super.value);
}

final class _Home extends ReadModel {
  const _Home(this.names, this.counts, this.open);
  final List<String> names;
  final Map<String, int> counts;
  final Set<int> open;
  @override
  List<Object?> get props => [names, counts, open];
}

final class _Lines extends Logger {
  final List<String> lines = [];
  @override
  void log(LogLevel level, String message, {Object? error, StackTrace? stackTrace}) =>
      lines.add('${level.name}: $message ${stackTrace == null ? '' : '+stack'}'.trim());
}

final class _Notes extends Repository {
  const _Notes({super.logger});
  Future<Result<int>> load(Future<int> Function() body, {Failure? Function(Object)? toFailure}) =>
      guard(body, toFailure: toFailure);
  Future<int> loadOr(Future<int> Function() body) => guardOr(body, 0);
}

final class _Sync extends Service {
  const _Sync();
  Future<Result<int>> run() => guard(() async => 1);
}

void main() {
  test('an entity is the same one whatever else changed', () {
    expect(const _Task('1', 'Buy milk').isSameAs(const _Task('1', 'Buy bread')), isTrue);
    expect(const _Task('1', 'a').isSameAs(const _Task('2', 'a')), isFalse);
    expect(const _Task('1', 'a').isSameAs(const _Person('1')), isFalse);
    expect(const _Task('1', 'a').isSameAs(null), isFalse);
  });

  test('an entity that changed is not equal, so a screen draws it again', () {
    expect(const _Task('1', 'Buy milk'), isNot(const _Task('1', 'Buy bread')));
    expect(_Task('1', 'a'.trim()), const _Task('1', 'a'));
    expect(_Task('1', 'a'.trim()).hashCode, const _Task('1', 'a').hashCode);
    expect('${const _Task('1', 'a')}', '_Task(1, a)');
  });

  test('a value object reports the first rule it breaks', () {
    expect(const _Email(' ').validated, const Err<String>(Failure(FailureCodes.required, field: 'email')));
    expect(const _Email('a@b').validated.failureOrNull?.code, FailureCodes.invalidEmail);
    expect((const _Email('a@b.co').isValid, const _Email('a@b.co').validated), (true, const Ok('a@b.co')));
  });

  test('a value object is equal by content, lists included', () {
    expect(_Tags(['a', 'b'].toList()), _Tags(['a', 'b'].toList()));
    expect(_Tags(['a'].toList()).hashCode, _Tags(['a'].toList()).hashCode);
    expect(const _Tags(['a']), isNot(const _Tags(['b'])));
    expect(const _Tags(['a']), isNot(const _Tags(['a', 'b'])));
    expect('${const _Email('a@b.co')}', '_Email(a@b.co)');
  });

  test('a read model with the same content does not draw a screen again', () {
    _Home home({int count = 1, Set<int>? open}) => _Home(['a'].toList(), {'x': count}, open ?? {1, 2});
    expect(home(), home(open: {2, 1}));
    expect(home().hashCode, home(open: {2, 1}).hashCode);
    expect(home(), isNot(home(count: 2)));
    expect(home(), isNot(home(open: {1, 3})));
    expect('${home()}', '_Home([a], {x: 1}, {1, 2})');
  });

  group('a guarded call', () {
    test('answers its value', () async => expect(await const _Notes().load(() async => 3), const Ok(3)));

    test('turns a throw into a failure and logs it with its stack', () async {
      final log = _Lines();
      final result = await _Notes(logger: log).load(() => throw StateError('broken'));
      expect(result.failureOrNull?.code, FailureCodes.unexpected);
      expect(result.failureOrNull?.cause, isA<StateError>());
      expect(result.failureOrNull?.stackTrace, isNotNull);
      expect(log.lines, ['error: _Notes: Bad state: broken +stack']);
    });

    test('lets the repository name the failure, or decline to', () async {
      Future<Failure?> failing(Failure? Function(Object) name) async =>
          (await const _Notes().load(() => throw const FormatException(), toFailure: name)).failureOrNull;
      expect((await failing((_) => const Failure(FailureCodes.network)))?.code, FailureCodes.network);
      expect((await failing((_) => null))?.code, FailureCodes.unexpected);
    });

    test('a throw from the function that names the failure does not escape either', () async {
      final result = await const _Notes().guard<int>(
        () async => throw const FormatException('first'),
        toFailure: (_) => throw StateError('second'),
      );
      expect(result.failureOrNull?.code, FailureCodes.unexpected);
      expect(result.failureOrNull?.cause, isA<FormatException>());
    });

    test('writes to the app\'s logger when it has none of its own', () async {
      final log = _Lines();
      Logger.app = log;
      addTearDown(() => Logger.app = const SilentLogger());
      await const _Notes().loadOr(() => throw StateError('x'));
      expect(log.lines, hasLength(1));
    });

    test('can fall back instead', () async {
      expect(await const _Notes().loadOr(() => throw StateError('x')), 0);
      expect(await const _Notes().loadOr(() async => 5), 5);
      expect(await const _Sync().run(), const Ok(1));
    });
  });
}
