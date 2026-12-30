part of 'result.dart';

/// It failed, and this is the [failure].
final class Err<T> extends Result<T> {
  /// Wraps [failure].
  const Err(this.failure);

  /// What stopped it.
  final Failure failure;

  @override
  T? get valueOrNull => null;

  @override
  Failure get failureOrNull => failure;

  @override
  R fold<R>(R Function(Failure failure) onErr, R Function(T value) onOk) => onErr(failure);

  @override
  bool operator ==(Object other) => other is Err<T> && other.failure == failure;

  @override
  int get hashCode => Object.hash(Err, failure);

  @override
  String toString() => 'Err($failure)';
}
