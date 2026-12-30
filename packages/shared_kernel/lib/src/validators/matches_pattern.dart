import 'package:shared_kernel/src/failure/failure.dart';
import 'package:shared_kernel/src/failure/failure_code.dart';
import 'package:shared_kernel/src/failure/failure_codes.dart';
import 'package:shared_kernel/src/validators/validator.dart';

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
