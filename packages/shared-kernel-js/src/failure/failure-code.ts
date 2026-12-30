import type { FailureKind } from './failure-kind.js';

/** The exact thing that went wrong, as a stable word both the app and the server know. Make one with `failureCode`. */
export class FailureCode {
  constructor(
    /** The word on the wire and in the translation files, in `snake_case`. */
    readonly value: string,
    /** How a screen answers it. */
    readonly kind: FailureKind,
    /** The HTTP status that carries it, for a code a server sends. */
    readonly httpStatus?: number,
  ) {
    Object.freeze(this);
  }

  /** So that a log line or a JSON body says `not_found`, never `[object Object]`. */
  toString(): string {
    return this.value;
  }

  toJSON(): string {
    return this.value;
  }
}

/**
 * Names a failure of an app's own. The shared ones are in `FailureCodes`; keep the app's in one file:
 *
 * ```ts
 * export const AppFailureCodes = {
 *   wrongPin: failureCode('wrong_pin', FailureKind.validation),
 * } as const;
 * ```
 */
export const failureCode = (value: string, kind: FailureKind, httpStatus?: number): FailureCode =>
  new FailureCode(value, kind, httpStatus);
