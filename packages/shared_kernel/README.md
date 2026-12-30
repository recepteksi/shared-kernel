# shared_kernel

The small core every app shares, so no app writes it again. Pure Dart, one dependency (`meta`).

- **`Result`**: a value, or the failure that stopped it. The compiler asks you to handle both.
- **`Failure` and `FailureCodes`**: one list of codes for every app and its server. An app adds only its own.
- **`Entity`, `ValueObject`, `ReadModel`, `UseCase`, `Repository`, `Service`**: equality, rules and error handling, done once.
  An entity is `==` only when every field is, so Bloc and Riverpod draw what changed; ask `isSameAs` for "the same one".
- **`KeyValueStore`, `Logger`, `Clock`**: ports you plug an adapter into, with one ready for tests.
- **`Chars`, `Numbers`, `TimeUnits`, `Patterns`**: the literals that otherwise repeat in every file.
- **`Spacing`, `Radii`, `TextSizes`, `Motion`, `Breakpoints`, `contrastRatio`**: design tokens as plain numbers.

## Install

```sh
dart pub add shared_kernel
```

## Use

```dart
import 'package:shared_kernel/shared_kernel.dart';

final class NoteRepository extends Repository {
  const NoteRepository(this._api, {super.logger});
  final NotesApi _api;

  // Write the happy path. A throw becomes a failure, and is logged with its stack.
  Future<Result<Note>> load(String id) => guard(() => _api.note(id));
}

switch (await notes.load(id)) {
  case Ok(:final value): show(value);
  case Err(:final failure): explain(failure.kind);
}
```

## Failures

A `FailureCode` says exactly what happened (`email_in_use`). Its `FailureKind` says how a screen answers it (`conflict`).
There are twelve kinds, and a `switch` over them has to cover every one. An app's own codes go in one file:

```dart
abstract final class AppFailureCodes {
  static const FailureCode wrongPin = FailureCode('wrong_pin', FailureKind.validation);
}
```

A failure holds no sentence to show. The words live in your translations, under the code.

## Sizes are called by their number

`Spacing.s8` is 8. Names like `xs` meant 4 in one app and 8 in the next.

## Companions

[`shared_kernel_flutter`](https://pub.dev/packages/shared_kernel_flutter) has a palette, a theme and a store.
[`shared_kernel_lints`](https://pub.dev/packages/shared_kernel_lints) refuses a second copy.
[`@shared-kernel/core`](https://www.npmjs.com/package/@shared-kernel/core) is the same library in TypeScript, generated from the same list.
