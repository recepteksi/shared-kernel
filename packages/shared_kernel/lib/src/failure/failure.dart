import 'package:meta/meta.dart';
import 'package:shared_kernel/src/failure/failure_code.dart';
import 'package:shared_kernel/src/failure/failure_codes.dart';
import 'package:shared_kernel/src/failure/failure_kind.dart';

/// Why something could not be done.
///
/// It carries a [code], never a sentence to show: the words live in the app's translations. Two failures
/// are equal when code, field, key and parameters are; [message], [cause] and [stackTrace] are for the log only.
@immutable
final class Failure {
  /// A failure with this [code].
  const Failure(
    this.code, {
    this.field,
    this.messageKey,
    this.params = const <String, Object>{},
    this.message,
    this.cause,
    this.stackTrace,
  });

  /// The failure an HTTP [status] stands for, when the server sent no code of its own.
  factory Failure.fromHttpStatus(int status, {Object? cause}) => Failure(_codeOf(status), cause: cause);

  /// What went wrong, exactly.
  final FailureCode code;

  /// The input to blame, when one can be.
  final String? field;

  /// A more exact key for the words than the code, when the server sent one.
  final String? messageKey;

  /// Values for the translated sentence, such as a minimum length.
  final Map<String, Object> params;

  /// What happened, in English. For the log, never for the screen.
  final String? message;

  /// What was thrown. For the log, never for the screen.
  final Object? cause;

  /// Where it was thrown.
  final StackTrace? stackTrace;

  /// How a screen answers it.
  FailureKind get kind => code.kind;

  static FailureCode _codeOf(int status) => switch (status) {
    401 => FailureCodes.unauthorized,
    403 => FailureCodes.forbidden,
    404 || 410 => FailureCodes.notFound,
    408 || 504 => FailureCodes.timeout,
    409 => FailureCodes.conflict,
    429 => FailureCodes.tooManyRequests,
    502 => FailureCodes.badResponse,
    503 => FailureCodes.unavailable,
    >= 500 => FailureCodes.server,
    >= 400 => FailureCodes.validation,
    _ => FailureCodes.unexpected,
  };

  @override
  bool operator ==(Object other) =>
      other is Failure &&
      other.code == code &&
      other.field == field &&
      other.messageKey == messageKey &&
      _sameParams(other.params);

  bool _sameParams(Map<String, Object> other) =>
      other.length == params.length && params.entries.every((entry) => other[entry.key] == entry.value);

  @override
  int get hashCode => Object.hash(
    code,
    field,
    messageKey,
    Object.hashAllUnordered(params.entries.map((entry) => Object.hash(entry.key, entry.value))),
  );

  @override
  String toString() =>
      'Failure($code${field == null ? '' : ', field: $field'}${message == null ? '' : ', $message'}${cause == null ? '' : ', cause: $cause'})';
}
