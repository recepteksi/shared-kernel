import 'package:meta/meta.dart';
import 'package:shared_kernel/src/validators/validator.dart';
import 'package:shared_kernel/src/failure/failure.dart';
import 'package:shared_kernel/src/internal/debug_text.dart';
import 'package:shared_kernel/src/internal/deep_equality.dart';
import 'package:shared_kernel/src/result/result.dart';

/// A value with rules and no identity: two with the same [value] are the same one.
///
/// ```dart
/// final class Email extends ValueObject<String> {
///   const Email(super.value);
///
///   @override
///   List<Validator<String>> get validators => const [NotBlank(), EmailShape()];
/// }
///
/// Email('a@b.co').validated; // Ok(a@b.co), or the first rule it breaks
/// ```
@immutable
abstract class ValueObject<T> {
  /// Wraps [value], valid or not; ask [validated].
  const ValueObject(this.value);

  /// What it holds.
  final T value;

  /// The rules, in the order a person should hear about them.
  List<Validator<T>> get validators => const [];

  /// The value, or the first rule it breaks.
  Result<T> get validated {
    for (final validator in validators) {
      final Failure? failure = validator.check(value);
      if (failure != null) return Err(failure);
    }
    return Ok(value);
  }

  /// Whether it breaks no rule.
  bool get isValid => validated.isOk;

  @override
  @nonVirtual
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other.runtimeType == runtimeType && other is ValueObject<T> && deepEquals(other.value, value));

  @override
  @nonVirtual
  int get hashCode => Object.hash(runtimeType, deepHash(value));

  /// The type, and its [value] while developing. A release build names the type only: the value can be a password.
  @override
  String toString() => '$runtimeType(${debugText(() => '$value')})';
}
