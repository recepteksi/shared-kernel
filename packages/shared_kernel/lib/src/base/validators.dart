import 'package:shared_kernel/src/base/validator.dart';
import 'package:shared_kernel/src/constants/patterns.dart';
import 'package:shared_kernel/src/failure/failure.dart';
import 'package:shared_kernel/src/failure/failure_code.dart';
import 'package:shared_kernel/src/failure/failure_codes.dart';

/// Something besides whitespace.
final class NotBlank extends Validator<String> {
  /// Fails with [code].
  const NotBlank({this.code = FailureCodes.required, this.field});

  /// The failure reported.
  final FailureCode code;

  /// The input to blame.
  final String? field;

  @override
  Failure? check(String value) => value.trim().isEmpty ? Failure(code, field: field) : null;
}

/// At least one item.
final class NotEmptyList<T> extends Validator<List<T>> {
  /// Fails with [code].
  const NotEmptyList({this.code = FailureCodes.required, this.field});

  /// The failure reported.
  final FailureCode code;

  /// The input to blame.
  final String? field;

  @override
  Failure? check(List<T> value) => value.isEmpty ? Failure(code, field: field) : null;
}

/// A length from [min] to [max], counted in characters a person sees as one code point.
final class LengthBetween extends Validator<String> {
  /// Fails with [tooShort] or [tooLong].
  const LengthBetween({
    this.min = 0,
    this.max,
    this.tooShort = FailureCodes.tooShort,
    this.tooLong = FailureCodes.tooLong,
    this.field,
  });

  /// The shortest allowed.
  final int min;

  /// The longest allowed; `null` for no limit.
  final int? max;

  /// The failure for fewer than [min].
  final FailureCode tooShort;

  /// The failure for more than [max].
  final FailureCode tooLong;

  /// The input to blame.
  final String? field;

  @override
  Failure? check(String value) {
    final length = value.runes.length;
    final most = max;
    if (length < min) return Failure(tooShort, field: field, params: {'min': min});
    if (most != null && length > most) return Failure(tooLong, field: field, params: {'max': most});
    return null;
  }
}

/// A number from [min] to [max].
final class WithinRange extends Validator<num> {
  /// Fails with [code].
  const WithinRange({required this.min, required this.max, this.code = FailureCodes.outOfRange, this.field});

  /// The least allowed.
  final num min;

  /// The most allowed.
  final num max;

  /// The failure reported.
  final FailureCode code;

  /// The input to blame.
  final String? field;

  @override
  Failure? check(num value) =>
      value < min || value > max || value.isNaN ? Failure(code, field: field, params: {'min': min, 'max': max}) : null;
}

/// One of [allowed].
final class ContainedIn<T> extends Validator<T> {
  /// Fails with [code].
  const ContainedIn(this.allowed, {this.code = FailureCodes.outOfRange, this.field});

  /// Everything that passes.
  final Iterable<T> allowed;

  /// The failure reported.
  final FailureCode code;

  /// The input to blame.
  final String? field;

  @override
  Failure? check(T value) => allowed.contains(value) ? null : Failure(code, field: field);
}

/// A text [pattern] is found in.
final class MatchesPattern extends Validator<String> {
  /// Fails with [code].
  const MatchesPattern(this.pattern, {this.code = FailureCodes.invalidFormat, this.field});

  /// What to look for.
  final Pattern pattern;

  /// The failure reported.
  final FailureCode code;

  /// The input to blame.
  final String? field;

  @override
  Failure? check(String value) => value.contains(pattern) ? null : Failure(code, field: field);
}

/// Something shaped like an email address. Loose on purpose: only the server knows whether it exists.
final class EmailShape extends Validator<String> {
  /// Fails with [code].
  const EmailShape({this.code = FailureCodes.invalidEmail, this.field});

  /// The failure reported.
  final FailureCode code;

  /// The input to blame.
  final String? field;

  @override
  Failure? check(String value) => Patterns.email.hasMatch(value) ? null : Failure(code, field: field);
}
