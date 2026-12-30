import type { Result } from './result.js';

/** It worked, and this is the value. */
export interface Ok<T> {
  readonly ok: true;
  readonly value: T;
}

/** It worked. */
export function ok(): Ok<void>;
export function ok<T>(value: T): Ok<T>;
export function ok<T>(value?: T): Ok<T | undefined> {
  return { ok: true, value };
}

export const isOk = <T, F>(result: Result<T, F>): result is Ok<T> => result.ok;
