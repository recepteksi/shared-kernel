import 'package:meta/meta.dart';
import 'package:shared_kernel/src/failure/failure_code.dart';
import 'package:shared_kernel/src/failure/failure_codes.dart';
import 'package:shared_kernel/src/failure/failure_kind.dart';
import 'package:shared_kernel/src/failure/server_message.dart';

/// Why something could not be done.
///
/// It carries a [code], never a sentence to show: the words live in the app's translations. Two failures
/// are equal when everything a person could notice is; [message], [cause] and [stackTrace] are for the log only.
@immutable
final class Failure {
  /// A failure with this [code].
  const Failure(
    this.code, {
    this.field,
    this.messageKey,
    this.serverMessage,
    this.params = const <String, Object>{},
    this.message,
    this.cause,
    this.stackTrace,
  });

  /// The failure an HTTP [status] stands for, when the server sent no code of its own.
  ///
  /// Only 400 and 422 blame what was sent. A 4xx nobody expected, such as one from a proxy, is unexpected and may be worth
  /// another try.
  factory Failure.fromHttpStatus(int status, {ServerMessage? serverMessage, String? message, Object? cause}) =>
      Failure(_codeOf(status), serverMessage: serverMessage, message: message, cause: cause);

  /// What went wrong, exactly.
  final FailureCode code;

  /// The input to blame, when one can be.
  final String? field;

  /// A more exact key for the words than the code, when the server sent one.
  final String? messageKey;

  /// The server's own sentence, when it sent one.
  final ServerMessage? serverMessage;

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

  /// The same failure under a more exact [code], for a caller that knows what it means there: a 401 at sign-in is a
  /// wrong password, not an ended session.
  Failure as(FailureCode code) => Failure(
    code,
    field: field,
    messageKey: messageKey,
    serverMessage: serverMessage,
    params: params,
    message: message,
    cause: cause,
    stackTrace: stackTrace,
  );

  static FailureCode _codeOf(int status) => switch (status) {
    400 || 422 => FailureCodes.validation,
    401 => FailureCodes.unauthorized,
    403 => FailureCodes.forbidden,
    404 || 410 => FailureCodes.notFound,
    408 || 504 => FailureCodes.timeout,
    409 => FailureCodes.conflict,
    429 => FailureCodes.tooManyRequests,
    502 => FailureCodes.badResponse,
    503 => FailureCodes.unavailable,
    >= 500 => FailureCodes.server,
    _ => FailureCodes.unexpected,
  };

  @override
  bool operator ==(Object other) =>
      other is Failure &&
      other.code == code &&
      other.field == field &&
      other.messageKey == messageKey &&
      other.serverMessage == serverMessage &&
      _sameParams(other.params);

  bool _sameParams(Map<String, Object> other) =>
      other.length == params.length && params.entries.every((entry) => other[entry.key] == entry.value);

  @override
  int get hashCode => Object.hash(
    code,
    field,
    messageKey,
    serverMessage,
    Object.hashAllUnordered(params.entries.map((entry) => Object.hash(entry.key, entry.value))),
  );

  @override
  String toString() =>
      'Failure($code${field == null ? '' : ', field: $field'}${message == null ? '' : ', $message'}${cause == null ? '' : ', cause: $cause'})';
}
