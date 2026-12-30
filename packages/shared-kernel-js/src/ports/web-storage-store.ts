import { Repository } from '../base/repository.js';
import type { Logger } from './logger.js';
import type { Result } from '../result/result.js';
import type { KeyValueStore } from './key-value-store.js';
import { readFailed, writeFailed } from './storage-failures.js';

/** `localStorage`, `sessionStorage`, or anything shaped like them. */
export interface WebStorageLike {
  getItem(key: string): string | null;
  setItem(key: string, value: string): void;
  removeItem(key: string): void;
}

/**
 * The browser's storage. It can be full, or switched off, so every call can fail.
 *
 * Pass a function (`() => localStorage`): only reading the name already throws where storage is switched off.
 */
export class WebStorageStore extends Repository implements KeyValueStore {
  constructor(
    private readonly storage: () => WebStorageLike,
    logger?: Logger,
  ) {
    super(logger);
  }

  read(key: string): Promise<Result<string | null>> {
    return this.guard(async () => this.storage().getItem(key), readFailed);
  }

  write(key: string, value: string): Promise<Result<void>> {
    return this.guard(async () => this.storage().setItem(key, value), writeFailed);
  }

  remove(key: string): Promise<Result<void>> {
    return this.guard(async () => this.storage().removeItem(key), writeFailed);
  }
}
