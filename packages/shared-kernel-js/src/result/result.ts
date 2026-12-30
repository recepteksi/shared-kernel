import type { Failure } from '../failure/failure.js';

/** It worked, and this is the value. */
export interface Ok<T> {
  readonly ok: true;
  readonly value: T;
}

/** It failed, and this is why. */
export interface Fail<F = Failure> {
  readonly ok: false;
  readonly failure: F;
}

/**
 * What came of something that can fail: a value, or the failure that stopped it.
 *
 * Plain data, so it survives JSON, a store and a worker. The compiler asks for the check:
 *
 * ```ts
 * const loaded = await repository.load(id);
 * if (!loaded.ok) return explain(loaded.failure);
 * show(loaded.value);
 * ```
 */
export type Result<T, F = Failure> = Ok<T> | Fail<F>;

/** It worked. */
export function ok(): Ok<void>;
export function ok<T>(value: T): Ok<T>;
export function ok<T>(value?: T): Ok<T | undefined> {
  return { ok: true, value };
}

/** It did not. */
export const fail = <F>(failure: F): Fail<F> => ({ ok: false, failure });

export const isOk = <T, F>(result: Result<T, F>): result is Ok<T> => result.ok;

export const isFail = <T, F>(result: Result<T, F>): result is Fail<F> => !result.ok;

/** One answer from either side. */
export const foldResult = <T, F, R>(result: Result<T, F>, onFail: (failure: F) => R, onOk: (value: T) => R): R =>
  result.ok ? onOk(result.value) : onFail(result.failure);

/** The value, or what `fallback` makes of the failure. */
export const getOrElse = <T, F>(result: Result<T, F>, fallback: (failure: F) => T): T =>
  result.ok ? result.value : fallback(result.failure);

/** The same result with its value changed; a failure passes through. */
export const mapResult = <T, F, R>(result: Result<T, F>, change: (value: T) => R): Result<R, F> =>
  result.ok ? ok(change(result.value)) : result;

/** The next step, which can fail too; a failure skips it. */
export const flatMapResult = <T, F, R, G>(result: Result<T, F>, next: (value: T) => Result<R, G>): Result<R, F | G> =>
  result.ok ? next(result.value) : result;

/** The same result with its failure changed; a value passes through. */
export const mapFailure = <T, F, G>(result: Result<T, F>, change: (failure: F) => G): Result<T, G> =>
  result.ok ? result : fail(change(result.failure));
