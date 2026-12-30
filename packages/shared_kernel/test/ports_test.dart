import 'package:shared_kernel/shared_kernel.dart';
import 'package:test/test.dart';

final class _Levels extends Logger {
  final List<LogLevel> levels = [];
  @override
  void log(LogLevel level, String message, {Object? error, StackTrace? stackTrace}) => levels.add(level);
}

void main() {
  test('the in-memory store keeps, reads and forgets', () async {
    final store = InMemoryKeyValueStore({'a': '1'});
    expect(await store.read('a'), const Ok<String?>('1'));
    await store.write('b', '2');
    expect(await store.keys('b'), isA<Ok<List<String>>>().having((ok) => ok.value, 'value', ['b']));
    expect((await store.keys()).requireValue, ['a', 'b']);
    await store.remove('a');
    await store.remove('never there');
    expect(await store.read('a'), const Ok<String?>(null));
    expect(store.values, {'b': '2'});
    expect(() => store.values['c'] = '3', throwsUnsupportedError);
  });

  test('a logger needs one method for all its levels', () {
    final log = _Levels()
      ..debug('a')
      ..info('b')
      ..warning('c')
      ..error('d');
    expect(log.levels, LogLevel.values);
    expect(() => const SilentLogger().error('nobody hears'), returnsNormally);
  });

  test('a fixed clock moves only when told', () {
    final clock = FixedClock(DateTime(2026, 12, 31, 23, 59));
    expect(clock.now(), DateTime(2026, 12, 31, 23, 59));
    clock.advance(const Duration(minutes: 1));
    expect(clock.now(), DateTime(2027));
    expect(const SystemClock().now().difference(DateTime.now()).inSeconds, 0);
  });
}
