import 'package:shared_kernel/src/failure/failure.dart';

/// One check a value must pass. It checks one thing, so a list of them reads as the value's rules.
abstract class Validator<T> {
  /// Lets subclasses be `const`.
  const Validator();

  /// `null` when [value] passes, otherwise why it does not.
  Failure? check(T value);
}
