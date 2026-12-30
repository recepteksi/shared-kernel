import 'package:shared_kernel/src/failure/failure.dart';
import 'package:shared_kernel/src/failure/failure_code.dart';
import 'package:shared_kernel/src/failure/failure_codes.dart';
import 'package:shared_kernel/src/validators/validator.dart';

/// A length from [min] to [max], counted in Unicode code points, so an emoji is not two.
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
