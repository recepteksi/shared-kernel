import { deepEquals } from '../internal/deep-equality.js';

/** A picture put together for one screen. Nothing tracks it and it has no rules; equal content is an equal model. */
export abstract class ReadModel {
  equals(other: unknown): boolean {
    if (!(other instanceof ReadModel) || other.constructor !== this.constructor) return false;
    return deepEquals({ ...this }, { ...other });
  }
}
