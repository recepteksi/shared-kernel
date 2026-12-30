import 'package:meta/meta.dart';
import 'package:shared_kernel/src/internal/debug_text.dart';
import 'package:shared_kernel/src/internal/deep_equality.dart';

/// Two of the same type with the same [props] are equal, lists, sets and maps inside them included.
///
/// `Entity` and `ReadModel` have it already. Extend it for what is neither: a screen's state, a form's draft.
@immutable
abstract class PropsEquality {
  /// Lets subclasses be `const`.
  const PropsEquality();

  /// Every field. One left out is a change nobody sees.
  List<Object?> get props;

  @override
  @nonVirtual
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other.runtimeType == runtimeType && other is PropsEquality && deepEquals(other.props, props));

  @override
  @nonVirtual
  int get hashCode => Object.hash(runtimeType, deepHash(props));

  /// The type, and its fields while developing. A release build names the type only: a field can be a password.
  @override
  String toString() => '$runtimeType(${debugText(() => props.join(', '))})';
}
