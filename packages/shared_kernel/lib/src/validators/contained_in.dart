import 'package:shared_kernel/src/failure/failure.dart';
import 'package:shared_kernel/src/failure/failure_code.dart';
import 'package:shared_kernel/src/failure/failure_codes.dart';
import 'package:shared_kernel/src/validators/validator.dart';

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
