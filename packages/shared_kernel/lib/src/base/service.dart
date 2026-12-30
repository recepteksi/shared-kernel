import 'package:shared_kernel/src/base/guard.dart';
import 'package:shared_kernel/src/ports/logger.dart';

/// Work done for the domain: the device, a download, an update. Its callers get a `Result`, never a throw.
abstract class Service with Guard {
  /// Reports throws to [logger].
  const Service({this.logger = const SilentLogger()});

  @override
  final Logger logger;
}
