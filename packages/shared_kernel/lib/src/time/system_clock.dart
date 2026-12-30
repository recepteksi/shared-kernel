import 'package:shared_kernel/src/time/clock.dart';

/// The device's own clock.
final class SystemClock implements Clock {
  /// The only one needed.
  const SystemClock();

  @override
  DateTime now() => DateTime.now();
}
