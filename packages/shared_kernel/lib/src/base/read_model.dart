import 'package:meta/meta.dart';
import 'package:shared_kernel/src/internal/deep_equality.dart';

/// A picture put together for one screen. Nothing tracks it and it has no rules; two with the same
/// [props] are equal, so a screen that reloads the same data does not draw again.
@immutable
abstract class ReadModel {
  /// Lets subclasses be `const`.
  const ReadModel();

  /// Every field.
  List<Object?> get props;

  @override
  @nonVirtual
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other.runtimeType == runtimeType && other is ReadModel && deepEquals(other.props, props));

  @override
  @nonVirtual
  int get hashCode => Object.hash(runtimeType, deepHash(props));

  @override
  String toString() => '$runtimeType(${props.join(', ')})';
}
