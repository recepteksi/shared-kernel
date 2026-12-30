import { Failure } from '../failure/failure.js';
import { FailureCodes } from '../failure/failure-codes.js';

/** What every store answers when the thing under it threw. */
export const readFailed = (cause: unknown): Failure => new Failure(FailureCodes.storageRead, { cause });

export const writeFailed = (cause: unknown): Failure => new Failure(FailureCodes.storageWrite, { cause });
