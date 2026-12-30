import type { Failure } from '../failure/failure.js';
import { deepEquals } from '../internal/deep-equality.js';
import { fail } from '../result/fail.js';
import { ok } from '../result/ok.js';
import type { Result } from '../result/result.js';
import type { Validator } from './validator.js';

/**
 * A value with rules and no identity: two with the same `value` are the same one.
 *
 * ```ts
 * class Email extends ValueObject<string> {
 *   static create(raw: string): Result<Email> {
 *     return ValueObject.check(raw, [notBlank(), emailShape()], () => new Email(raw));
 *   }
 * }
 * ```
 */
export abstract class ValueObject<T> {
  protected constructor(readonly value: T) {}

  /** What `make` builds when `value` passes every rule, or the first rule it breaks. */
  protected static check<V, O>(value: V, validators: readonly Validator<V>[], make: () => O): Result<O> {
    for (const validate of validators) {
      const failure: Failure | null = validate(value);
      if (failure !== null) return fail(failure);
    }
    return ok(make());
  }

  equals(other: unknown): boolean {
    return other instanceof ValueObject && other.constructor === this.constructor && deepEquals(other.value, this.value);
  }

  toString(): string {
    return String(this.value);
  }
}
