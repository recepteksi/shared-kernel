/**
 * A thing tracked by its identity, not by its fields: a task whose title changes is still that task.
 *
 * ```ts
 * class Task extends Entity<{ readonly id: string; readonly title: string }> {
 *   static create(props: { readonly id: string; readonly title: string }): Task {
 *     return new Task(props);
 *   }
 *   get title(): string {
 *     return this.props.title;
 *   }
 * }
 * ```
 */
export abstract class Entity<Props extends { readonly id: string | number }> {
  protected constructor(protected readonly props: Props) {}

  /** What makes it this one and no other. */
  get id(): Props['id'] {
    return this.props.id;
  }

  equals(other: unknown): boolean {
    return other instanceof Entity && other.constructor === this.constructor && other.id === this.id;
  }
}
