/// How much a log line matters.
enum LogLevel {
  /// Only while developing.
  debug,

  /// Worth knowing.
  info,

  /// Wrong, but handled.
  warning,

  /// Broken.
  error,
}
