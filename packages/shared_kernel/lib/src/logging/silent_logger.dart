import 'package:shared_kernel/src/logging/log_level.dart';
import 'package:shared_kernel/src/logging/logger.dart';

/// Writes nothing.
final class SilentLogger extends Logger {
  /// The only one needed.
  const SilentLogger();

  @override
  void log(LogLevel level, String message, {Object? error, StackTrace? stackTrace}) {}
}
