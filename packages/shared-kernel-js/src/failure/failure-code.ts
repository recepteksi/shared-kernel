import type { FailureKind } from './failure-kind.js';

/** The exact thing that went wrong, as a stable word both the app and the server know. */
export interface FailureCode {
  /** The word on the wire and in the translation files, in `snake_case`. */
  readonly value: string;
  /** How a screen answers it. */
  readonly kind: FailureKind;
  /** The HTTP status that carries it, for a code a server sends. */
  readonly httpStatus?: number;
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
  Object.freeze(httpStatus === undefined ? { value, kind } : { value, kind, httpStatus });
