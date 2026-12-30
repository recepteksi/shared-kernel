import 'package:shared_kernel/src/failure/failure.dart';
import 'package:shared_kernel/src/failure/failure_code.dart';
import 'package:shared_kernel/src/failure/failure_codes.dart';
import 'package:shared_kernel/src/validators/validator.dart';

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
