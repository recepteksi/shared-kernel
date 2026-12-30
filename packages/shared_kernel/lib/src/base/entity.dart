import 'package:meta/meta.dart';
import 'package:shared_kernel/src/base/props_equality.dart';

/// A thing tracked by its identity: a task whose title changes is still that task. Ask with [isSameAs].
///
/// `==` answers another question, whether anything changed, and compares every field in [props]. Flutter, Bloc and
/// Riverpod skip a redraw when two states are `==`, so an entity equal by its id alone would keep its old title on screen.
///
/// ```dart
/// final class Task extends Entity<String> {
///   const Task({required this.id, required this.title});
///
///   @override
///   final String id;
///   final String title;
///
///   @override
///   List<Object?> get props => [id, title];
/// }
/// ```
abstract class Entity<Id extends Object> extends PropsEquality {
  /// Lets subclasses be `const`.
  const Entity();

  /// What makes it this one and no other.
  Id get id;

  /// Whether [other] is this one, whatever else changed.
  @nonVirtual
  bool isSameAs(Entity<Object>? other) => other != null && other.runtimeType == runtimeType && other.id == id;
}
