/// What time it is. Asked for, not read from the system, so a test can say.
abstract interface class Clock {
  /// The moment, in local time.
  DateTime now();
}

/// The device's own clock.
final class SystemClock implements Clock {
  /// The only one needed.
  const SystemClock();

  @override
  DateTime now() => DateTime.now();
}

/// A clock that stands still until told otherwise.
final class FixedClock implements Clock {
  /// Stands at [_now].
  FixedClock(this._now);

  DateTime _now;

  @override
  DateTime now() => _now;

  /// Moves on by [time].
  void advance(Duration time) => _now = _now.add(time);
}
