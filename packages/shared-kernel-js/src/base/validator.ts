import type { Failure } from '../failure/failure.js';

/** One check a value must pass: `null` when it does, otherwise why it does not. */
export type Validator<T> = (value: T) => Failure | null;
