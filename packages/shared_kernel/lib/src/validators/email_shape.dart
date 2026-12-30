import 'package:shared_kernel/src/constants/patterns.dart';
import 'package:shared_kernel/src/failure/failure.dart';
import 'package:shared_kernel/src/failure/failure_code.dart';
import 'package:shared_kernel/src/failure/failure_codes.dart';
import 'package:shared_kernel/src/validators/validator.dart';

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
