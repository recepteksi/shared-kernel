import 'package:shared_kernel/src/time/clock.dart';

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
