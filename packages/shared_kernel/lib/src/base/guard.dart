// The one place that catches, which is what the rule sends everyone else to.
// ignore_for_file: shared_kernel_lints/catch_only_in_guard

import 'package:meta/meta.dart';
import 'package:shared_kernel/src/failure/failure.dart';
import 'package:shared_kernel/src/failure/failure_codes.dart';
import 'package:shared_kernel/src/logging/logger.dart';
import 'package:shared_kernel/src/result/result.dart';

/// The one place an app catches an error. Everything else writes the happy path and hands it over:
///
/// * [guard] turns a throw into an [Err];
/// * [guardOr] turns it into a fallback, for work that may quietly fail.
///
/// Every throw is logged with its stack, so nothing fails in silence.
mixin Guard {
  /// Where throws are reported: the app's logger, unless a class has its own.
  Logger get logger => Logger.app;

  /// [body]'s value, or the failure [toFailure] makes of what it threw.
  ///
  /// Without [toFailure], or when it answers `null`, the failure is `FailureCodes.unexpected`.
  @nonVirtual
  Future<Result<T>> guard<T>(Future<T> Function() body, {Failure? Function(Object error)? toFailure}) async {
    try {
      return Ok(await body());
    } catch (error, stackTrace) {
      _report(error, stackTrace);
      return Err(_failureOf(error, stackTrace, toFailure));
    }
  }

  /// [body]'s value, or [fallback] when it threw.
  @nonVirtual
  Future<T> guardOr<T>(Future<T> Function() body, T fallback) async {
    try {
      return await body();
    } catch (error, stackTrace) {
      _report(error, stackTrace);
      return fallback;
    }
  }

  /// `toFailure` is an app's own code: when it throws too, the answer is still a failure and not that throw.
  Failure _failureOf(Object error, StackTrace stackTrace, Failure? Function(Object error)? toFailure) {
    final unexpected = Failure(FailureCodes.unexpected, cause: error, stackTrace: stackTrace);
    try {
      return toFailure?.call(error) ?? unexpected;
    } catch (second, secondTrace) {
      _report(second, secondTrace);
      return unexpected;
    }
  }

  void _report(Object error, StackTrace stackTrace) =>
      logger.error('$runtimeType: $error', error: error, stackTrace: stackTrace);
}
