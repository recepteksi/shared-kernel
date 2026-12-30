import type { KeyValueStore } from './key-value-store.js';

/** A store the system encrypts. A type of its own, so a token cannot be handed to a plain one. */
export interface SecureStore extends KeyValueStore {
  readonly isSecure: true;
}
