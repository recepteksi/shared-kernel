import 'package:shared_kernel/src/logging/log_level.dart';
import 'package:shared_kernel/src/logging/silent_logger.dart';

/// Where an app writes what happened. Implement [log]; the rest come with it.
abstract class Logger {
  /// Lets subclasses be `const`.
  const Logger();

  /// The app's logger, which every `Repository` and `Service` without one of its own writes to.
  ///
  /// Silent until the app says otherwise, once, in `main`.
  static Logger app = const SilentLogger();

  /// Writes one line.
  void log(LogLevel level, String message, {Object? error, StackTrace? stackTrace});

  /// Only while developing.
  void debug(String message) => log(LogLevel.debug, message);

  /// Worth knowing.
  void info(String message) => log(LogLevel.info, message);

  /// Wrong, but handled.
  void warning(String message, {Object? error, StackTrace? stackTrace}) =>
      log(LogLevel.warning, message, error: error, stackTrace: stackTrace);

  /// Broken.
  void error(String message, {Object? error, StackTrace? stackTrace}) =>
      log(LogLevel.error, message, error: error, stackTrace: stackTrace);
}
