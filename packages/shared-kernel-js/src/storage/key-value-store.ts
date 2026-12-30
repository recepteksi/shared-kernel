import type { Result } from '../result/result.js';

/** Small things an app remembers: a setting, a choice, a cached answer. */
export interface KeyValueStore {
  /** What is kept under `key`, or `null`. */
  read(key: string): Promise<Result<string | null>>;
  write(key: string, value: string): Promise<Result<void>>;
  /** Forgets `key`. Forgetting what was never kept is fine. */
  remove(key: string): Promise<Result<void>>;
}
