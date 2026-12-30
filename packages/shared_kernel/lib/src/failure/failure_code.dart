import 'package:meta/meta.dart';
import 'package:shared_kernel/src/failure/failure_kind.dart';

/// The exact thing that went wrong, as a stable word both the app and the server know.
///
/// The shared ones are in `FailureCodes`. An app adds only what is its own, in one file:
///
/// ```dart
/// abstract final class AppFailureCodes {
///   static const FailureCode wrongPin = FailureCode('wrong_pin', FailureKind.validation);
/// }
/// ```
@immutable
final class FailureCode {
  /// Names a failure [value] of a [kind]; [httpStatus] is what a server answers with it.
  const FailureCode(this.value, this.kind, {this.httpStatus});

  /// The word on the wire and in the translation files, in `snake_case`.
  final String value;

  /// How a screen answers it.
  final FailureKind kind;

  /// The HTTP status that carries it, for a code a server sends.
  final int? httpStatus;

  @override
  bool operator ==(Object other) => other is FailureCode && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => value;
}
