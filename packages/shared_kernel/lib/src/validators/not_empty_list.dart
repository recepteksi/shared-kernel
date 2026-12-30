import 'package:shared_kernel/src/failure/failure.dart';
import 'package:shared_kernel/src/failure/failure_code.dart';
import 'package:shared_kernel/src/failure/failure_codes.dart';
import 'package:shared_kernel/src/validators/validator.dart';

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
