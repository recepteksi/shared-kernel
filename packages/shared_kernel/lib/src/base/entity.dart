import 'package:meta/meta.dart';

/// A thing tracked by its identity, not by its fields: a task whose title changes is still that task.
@immutable
abstract class Entity<Id extends Object> {
  /// Lets subclasses be `const`.
  const Entity();

  /// What makes it this one and no other.
  Id get id;

  @override
  @nonVirtual
  bool operator ==(Object other) =>
      identical(this, other) || (other.runtimeType == runtimeType && other is Entity<Id> && other.id == id);

  @override
  @nonVirtual
  int get hashCode => Object.hash(runtimeType, id);

  @override
  String toString() => '$runtimeType($id)';
}
