import 'package:shared_kernel/src/base/guard.dart';
import 'package:shared_kernel/src/ports/logger.dart';

/// Data kept or fetched for the domain. Its callers get a `Result`, never a throw.
abstract class Repository with Guard {
  /// Reports throws to [logger].
  const Repository({this.logger = const SilentLogger()});

  @override
  final Logger logger;
}
