/** A thing tracked by its identity, not by its fields: a task whose title changes is still that task. */
export abstract class Entity<Id extends string | number = string> {
  /** What makes it this one and no other. */
  abstract get id(): Id;

  equals(other: unknown): boolean {
    return other instanceof Entity && other.constructor === this.constructor && other.id === this.id;
  }
}
