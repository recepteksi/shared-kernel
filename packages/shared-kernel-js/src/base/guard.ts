import { Failure } from '../failure/failure.js';
import { FailureCodes } from '../failure/failure-codes.js';
import { messageOf } from '../internal/message-of.js';
import { type Logger, SilentLogger } from '../ports/logger.js';
import { fail, ok, type Result } from '../result/result.js';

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
      return fail(toFailure?.(error) ?? new Failure(FailureCodes.unexpected, { message: messageOf(error), cause: error }));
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

  private report(error: unknown): void {
    this.logger.error(`${this.constructor.name}: ${String(error)}`, { error });
  }
}
