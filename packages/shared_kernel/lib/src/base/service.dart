import 'package:shared_kernel/src/base/guard.dart';
import 'package:shared_kernel/src/logging/logger.dart';

/// Work done for the domain: the device, a download, an update. Its callers get a `Result`, never a throw.
abstract class Service with Guard {
  /// Reports throws to [logger], or to `Logger.app`.
  const Service({Logger? logger}) : _logger = logger;

  final Logger? _logger;

  @override
  Logger get logger => _logger ?? Logger.app;
}
