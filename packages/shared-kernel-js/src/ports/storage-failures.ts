import { Failure } from '../failure/failure.js';
import { FailureCodes } from '../failure/failure-codes.js';
import { messageOf } from '../internal/message-of.js';

/** What a store answers when reading threw. For the `toFailure` of an adapter's `guard`. */
export const readFailed = (cause: unknown): Failure => new Failure(FailureCodes.storageRead, { message: messageOf(cause), cause });

/** What a store answers when writing or removing threw. */
export const writeFailed = (cause: unknown): Failure => new Failure(FailureCodes.storageWrite, { message: messageOf(cause), cause });
