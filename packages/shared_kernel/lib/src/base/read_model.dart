import 'package:shared_kernel/src/base/props_equality.dart';

/// A picture put together for one screen. Nothing tracks it and it has no rules; two with the same
/// [props] are equal, so a screen that reloads the same data does not draw again.
abstract class ReadModel extends PropsEquality {
  /// Lets subclasses be `const`.
  const ReadModel();
}
