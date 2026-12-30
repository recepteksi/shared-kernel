import 'package:shared_kernel/src/base/guard.dart';
import 'package:shared_kernel/src/logging/logger.dart';

/// Data kept or fetched for the domain. Its callers get a `Result`, never a throw.
abstract class Repository with Guard {
  /// Reports throws to [logger], or to `Logger.app`.
  const Repository({Logger? logger}) : _logger = logger;

  final Logger? _logger;

  @override
  Logger get logger => _logger ?? Logger.app;
}
