import 'package:meta/meta.dart';
import 'package:shared_kernel/src/failure/failure.dart';

/// What came of something that can fail: a value, or the [Failure] that stopped it.
///
/// A failure is part of the answer, so the caller cannot forget it the way an exception is forgotten:
///
/// ```dart
/// switch (await repository.load(id)) {
///   case Ok(:final value): show(value);
///   case Err(:final failure): explain(failure);
/// }
/// ```
@immutable
sealed class Result<T> {
  const Result();

  /// It worked.
  const factory Result.ok(T value) = Ok<T>;

  /// It did not.
  const factory Result.err(Failure failure) = Err<T>;

  /// Whether there is a value.
  bool get isOk => this is Ok<T>;

  /// Whether there is a failure.
  bool get isErr => this is Err<T>;

  /// The value, or `null` when it failed.
  T? get valueOrNull;

  /// The failure, or `null` when it worked.
  Failure? get failureOrNull;

  /// The value, where an error was already ruled out. Throws a [StateError] on a failure, which is a bug in the caller.
  ///
  /// ```dart
  /// if (orders.isErr) return emit(OrdersFailed(orders.requireFailure));
  /// show(orders.requireValue);
  /// ```
  T get requireValue => fold((failure) => throw StateError('Asked for the value of $failure'), (value) => value);

  /// The failure, where success was already ruled out. Throws a [StateError] on a value.
  Failure get requireFailure =>
      fold((failure) => failure, (value) => throw StateError('Asked for the failure of Ok($value)'));

  /// One answer from either side.
  R fold<R>(R Function(Failure failure) onErr, R Function(T value) onOk);

  /// The value, or what [fallback] makes of the failure.
  T getOrElse(T Function(Failure failure) fallback) => fold(fallback, (value) => value);

  /// The same result with its value changed; a failure passes through.
  Result<R> map<R>(R Function(T value) change) => fold(Err.new, (value) => Ok(change(value)));

  /// The next step, which can fail too; a failure skips it.
  Result<R> flatMap<R>(Result<R> Function(T value) next) => fold(Err.new, next);

  /// [flatMap] for a next step that takes time.
  Future<Result<R>> flatMapAsync<R>(Future<Result<R>> Function(T value) next) =>
      fold((failure) async => Err(failure), next);

  /// The same result with its failure changed; a value passes through.
  Result<T> mapFailure(Failure Function(Failure failure) change) => fold((failure) => Err(change(failure)), Ok.new);
}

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
