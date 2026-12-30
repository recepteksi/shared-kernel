/// What time it is. Asked for, not read from the system, so a test can say.
abstract interface class Clock {
  /// The moment, in local time.
  DateTime now();
}
