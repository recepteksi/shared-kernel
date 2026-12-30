// GENERATED from spec/kernel.json by tool/generate.mjs. Do not edit: change the spec.

/**
 * What went wrong, in the few ways a screen can answer it.
 * Switch over it exhaustively: a new kind is then a type error wherever words are chosen.
 */
export const FailureKind = {
  /** The device could not reach the server at all. */
  network: 'network',
  /** The server did not answer in time. */
  timeout: 'timeout',
  /** The person, or the app, stopped it. Usually shown as nothing. */
  cancelled: 'cancelled',
  /** Nobody is signed in, or the session is over. */
  unauthorized: 'unauthorized',
  /** Signed in, but not allowed to do this. */
  forbidden: 'forbidden',
  /** The input was refused; `field` may name which one. */
  validation: 'validation',
  /** The thing asked for does not exist, or no longer does. */
  notFound: 'notFound',
  /** It clashes with what is already there. */
  conflict: 'conflict',
  /** Too many tries in a short time: wait, then try again. */
  tooManyRequests: 'tooManyRequests',
  /** The server, or a service behind it, is down or broken. */
  unavailable: 'unavailable',
  /** The device's own storage could not be read or written. */
  storage: 'storage',
  /** Nothing above fits. Always the last resort, and always worth a log line. */
  unexpected: 'unexpected',
} as const;

export type FailureKind = (typeof FailureKind)[keyof typeof FailureKind];
