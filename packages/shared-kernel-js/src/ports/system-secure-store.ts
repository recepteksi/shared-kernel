import { Repository } from '../base/repository.js';
import type { Logger } from './logger.js';
import type { Result } from '../result/result.js';
import type { SecureStore } from './key-value-store.js';
import { readFailed, writeFailed } from './storage-failures.js';

/** The system's own safe, as `expo-secure-store` offers it. Any other fits with three small functions. */
export interface SecretBackend {
  getItemAsync(key: string): Promise<string | null>;
  setItemAsync(key: string, value: string): Promise<void>;
  deleteItemAsync(key: string): Promise<void>;
}

/**
 * Secrets in the Keychain or the Keystore:
 *
 * ```ts
 * import * as SecureStorage from 'expo-secure-store';
 * const secrets = new SystemSecureStore(SecureStorage);
 * ```
 */
export class SystemSecureStore extends Repository implements SecureStore {
  readonly isSecure = true;

  constructor(
    private readonly backend: SecretBackend,
    logger?: Logger,
  ) {
    super(logger);
  }

  read(key: string): Promise<Result<string | null>> {
    return this.guard(() => this.backend.getItemAsync(key), readFailed);
  }

  write(key: string, value: string): Promise<Result<void>> {
    return this.guard(() => this.backend.setItemAsync(key, value), writeFailed);
  }

  remove(key: string): Promise<Result<void>> {
    return this.guard(() => this.backend.deleteItemAsync(key), writeFailed);
  }
}
