import { Failure } from '../failure/failure.js';
import { FailureCodes } from '../failure/failure-codes.js';
import { messageOf } from '../internal/message-of.js';
import type { Logger } from '../logging/logger.js';
import { SilentLogger } from '../logging/silent-logger.js';
import { fail } from '../result/fail.js';
import { ok } from '../result/ok.js';
import type { Result } from '../result/result.js';

/**
 * The one place an app catches an error. Everything else writes the happy path and hands it over:
 * `guard` turns a throw into a failure, `guardOr` into a fallback. Every throw is logged.
 */
export abstract class Guard {
  constructor(protected readonly logger: Logger = new SilentLogger()) {}

  /** `body`'s value, or the failure `toFailure` makes of what it threw (`unexpected` when it makes none). */
  protected async guard<T>(body: () => Promise<T>, toFailure?: (error: unknown) => Failure | null): Promise<Result<T>> {
    try {
      return ok(await body());
    } catch (error) {
      this.report(error);
      return fail(this.failureOf(error, toFailure));
    }
  }

  /** `body`'s value, or `fallback` when it threw. */
  protected async guardOr<T>(body: () => Promise<T>, fallback: T): Promise<T> {
    try {
      return await body();
    } catch (error) {
      this.report(error);
      return fallback;
    }
  }

  /** `toFailure` is an app's own code: when it throws too, the answer is still a failure and not that throw. */
  private failureOf(error: unknown, toFailure?: (error: unknown) => Failure | null): Failure {
    const unexpected = new Failure(FailureCodes.unexpected, { message: messageOf(error), cause: error });
    try {
      return toFailure?.(error) ?? unexpected;
    } catch (second) {
      this.report(second);
      return unexpected;
    }
  }

  private report(error: unknown): void {
    this.logger.error(`${this.constructor.name}: ${String(error)}`, { error });
  }
}
