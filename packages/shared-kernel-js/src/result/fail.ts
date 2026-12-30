import type { Failure } from '../failure/failure.js';
import type { Result } from './result.js';

/** It failed, and this is why. */
export interface Fail<F = Failure> {
  readonly ok: false;
  readonly failure: F;
}

/** It did not. */
export const fail = <F>(failure: F): Fail<F> => ({ ok: false, failure });

export const isFail = <T, F>(result: Result<T, F>): result is Fail<F> => !result.ok;
