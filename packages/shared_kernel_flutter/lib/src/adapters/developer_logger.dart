import 'dart:developer' as developer;

import 'package:shared_kernel/shared_kernel.dart';

/// Writes to the log the IDE and DevTools show.
final class DeveloperLogger extends Logger {
  /// Names every line [name], usually the app.
  const DeveloperLogger(this.name);

  /// Who is speaking.
  final String name;

  // The levels of package:logging, which DevTools sorts and colours by.
  static int _levelOf(LogLevel level) => switch (level) {
    LogLevel.debug => 500,
    LogLevel.info => 800,
    LogLevel.warning => 900,
    LogLevel.error => 1000,
  };

  @override
  void log(LogLevel level, String message, {Object? error, StackTrace? stackTrace}) =>
      developer.log(message, name: name, level: _levelOf(level), error: error, stackTrace: stackTrace);
}
