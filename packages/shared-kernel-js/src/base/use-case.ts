import type { Result } from '../result/result.js';

/** One thing a person can do with the app. `Input` is `void` when it needs nothing. */
export interface UseCase<Input, Output> {
  execute(input: Input): Promise<Result<Output>>;
}
