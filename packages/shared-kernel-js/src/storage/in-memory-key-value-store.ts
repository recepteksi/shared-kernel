import { ok } from '../result/ok.js';
import type { Result } from '../result/result.js';
import type { SecureStore } from './secure-store.js';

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
