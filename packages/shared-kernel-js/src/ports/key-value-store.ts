import { ok, type Result } from '../result/result.js';

/** Small things an app remembers: a setting, a choice, a cached answer. */
export interface KeyValueStore {
  /** What is kept under `key`, or `null`. */
  read(key: string): Promise<Result<string | null>>;
  write(key: string, value: string): Promise<Result<void>>;
  /** Forgets `key`. Forgetting what was never kept is fine. */
  remove(key: string): Promise<Result<void>>;
}

/** A store the system encrypts. A type of its own, so a token cannot be handed to a plain one. */
export interface SecureStore extends KeyValueStore {
  readonly isSecure: true;
}

/** Keeps everything in memory. For tests, and for a platform with nothing better. */
export class InMemoryKeyValueStore implements SecureStore {
  readonly isSecure = true;
  private readonly kept: Map<string, string>;

  constructor(initial: Readonly<Record<string, string>> = {}) {
    this.kept = new Map(Object.entries(initial));
  }

  /** Everything kept, for a test to look at. */
  get values(): ReadonlyMap<string, string> {
    return new Map(this.kept);
  }

  async read(key: string): Promise<Result<string | null>> {
    return ok(this.kept.get(key) ?? null);
  }

  async write(key: string, value: string): Promise<Result<void>> {
    this.kept.set(key, value);
    return ok();
  }

  async remove(key: string): Promise<Result<void>> {
    this.kept.delete(key);
    return ok();
  }
}
