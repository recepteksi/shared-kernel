import 'package:shared_kernel/src/failure/failure.dart';
import 'package:shared_kernel/src/failure/failure_code.dart';
import 'package:shared_kernel/src/failure/failure_codes.dart';
import 'package:shared_kernel/src/validators/validator.dart';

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
