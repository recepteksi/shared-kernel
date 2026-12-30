import type { FailureCode } from './failure-code.js';
import { FailureCodes } from './failure-codes.js';
import type { FailureKind } from './failure-kind.js';

export interface FailureDetails {
  /** The input to blame, when one can be. */
  readonly field?: string | undefined;
  /** Values for the translated sentence, such as a minimum length. */
  readonly params?: Readonly<Record<string, string | number>> | undefined;
  /** A more exact key for the words than the code, when the server sent one. */
  readonly messageKey?: string | undefined;
  /** What happened, in English. For the log, never for the screen. */
  readonly message?: string | undefined;
  /** What was thrown. For the log, never for the screen. */
  readonly cause?: unknown;
}

const BY_STATUS: Readonly<Record<number, FailureCode>> = {
  400: FailureCodes.validation,
  401: FailureCodes.unauthorized,
  403: FailureCodes.forbidden,
  404: FailureCodes.notFound,
  408: FailureCodes.timeout,
  409: FailureCodes.conflict,
  410: FailureCodes.notFound,
  422: FailureCodes.validation,
  429: FailureCodes.tooManyRequests,
  502: FailureCodes.badResponse,
  503: FailureCodes.unavailable,
  504: FailureCodes.timeout,
};
const FIRST_SERVER_ERROR = 500;

/**
 * Why something could not be done.
 *
 * It carries a `code`, never a sentence to show: the words live in the app's translations.
 */
export class Failure {
  readonly field?: string;
  readonly messageKey?: string;
  readonly params: Readonly<Record<string, string | number>>;
  /** What happened, in English. For the log, never for the screen. The code's word when nothing better was given. */
  readonly message: string;
  readonly cause?: unknown;

  constructor(
    readonly code: FailureCode,
    details: FailureDetails = {},
  ) {
    if (details.field !== undefined) this.field = details.field;
    if (details.messageKey !== undefined) this.messageKey = details.messageKey;
    if (details.cause !== undefined) this.cause = details.cause;
    this.message = details.message ?? code.value;
    this.params = details.params ?? {};
  }

  /**
   * The failure an HTTP status stands for, when the server sent no code of its own. Only 400 and 422 blame what was sent;
   * a 4xx nobody expected, such as one from a proxy, is unexpected.
   */
  static fromHttpStatus(status: number, details: FailureDetails = {}): Failure {
    const known = BY_STATUS[status];
    if (known !== undefined) return new Failure(known, details);
    if (status >= FIRST_SERVER_ERROR) return new Failure(FailureCodes.server, details);
    return new Failure(FailureCodes.unexpected, details);
  }

  /** How a screen answers it. */
  get kind(): FailureKind {
    return this.code.kind;
  }

  /** What may leave the process: neither message nor cause, because they can hold anything. */
  toJSON(): { code: string; field?: string; messageKey?: string; params?: Readonly<Record<string, string | number>> } {
    return {
      code: this.code.value,
      ...(this.field === undefined ? {} : { field: this.field }),
      ...(this.messageKey === undefined ? {} : { messageKey: this.messageKey }),
      ...(Object.keys(this.params).length === 0 ? {} : { params: this.params }),
    };
  }

  toString(): string {
    return `Failure(${this.code.value}${this.field === undefined ? '' : `, field: ${this.field}`})`;
  }
}
