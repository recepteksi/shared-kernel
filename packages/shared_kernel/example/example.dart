import 'package:shared_kernel/shared_kernel.dart';

/// The app's own failure codes. Everything else is in [FailureCodes].
abstract final class NotesFailureCodes {
  static const FailureCode notebookFull = FailureCode('notebook_full', FailureKind.conflict);
}

final class NoteTitle extends ValueObject<String> {
  const NoteTitle(super.value);

  @override
  List<Validator<String>> get validators => const [NotBlank(field: 'title'), LengthBetween(max: 40, field: 'title')];
}

final class NoteRepository extends Repository {
  const NoteRepository(this._store, {super.logger});

  final KeyValueStore _store;

  Future<Result<void>> save(NoteTitle title) async => switch (title.validated) {
    Ok(:final value) => await _store.write('note', value),
    Err(:final failure) => Err(failure),
  };
}

/// Every kind has an answer, or this does not compile.
String explain(Failure failure) => switch (failure.kind) {
  FailureKind.network || FailureKind.timeout => 'Check your connection.',
  FailureKind.unauthorized => 'Sign in first.',
  FailureKind.validation => 'Look at "${failure.field}" again (${failure.code}).',
  FailureKind.cancelled => Chars.empty,
  FailureKind.forbidden ||
  FailureKind.notFound ||
  FailureKind.conflict ||
  FailureKind.tooManyRequests ||
  FailureKind.unavailable ||
  FailureKind.storage ||
  FailureKind.unexpected => 'That did not work.',
};

Future<void> main() async {
  final notes = NoteRepository(InMemoryKeyValueStore());
  for (final title in const [NoteTitle('Groceries'), NoteTitle(' ')]) {
    final saved = await notes.save(title);
    print(saved.fold(explain, (_) => 'Saved "${title.value}".'));
  }
  print(explain(const Failure(NotesFailureCodes.notebookFull)));
}
