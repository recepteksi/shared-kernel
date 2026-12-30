part of 'result.dart';

/// It worked, and this is the [value].
final class Ok<T> extends Result<T> {
  /// Wraps [value].
  const Ok(this.value);

  /// What came of it.
  final T value;

  @override
  T get valueOrNull => value;

  @override
  Failure? get failureOrNull => null;

  @override
  R fold<R>(R Function(Failure failure) onErr, R Function(T value) onOk) => onOk(value);

  @override
  bool operator ==(Object other) => other is Ok<T> && other.value == value;

  @override
  int get hashCode => Object.hash(Ok, value);

  @override
  String toString() => 'Ok($value)';
}
