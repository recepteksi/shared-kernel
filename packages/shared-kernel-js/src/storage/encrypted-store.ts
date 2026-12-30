import { Repository } from '../base/repository.js';
import type { Logger } from '../logging/logger.js';
import { ok } from '../result/ok.js';
import type { Result } from '../result/result.js';
import type { KeyValueStore } from './key-value-store.js';
import type { SecureStore } from './secure-store.js';
import { readFailed, writeFailed } from './storage-failures.js';

const ALGORITHM = 'AES-GCM';
const KEY_BYTES = 32;
/** What AES-GCM is specified for; a new one is drawn for every write. */
const NONCE_BYTES = 12;

/** The part of Web Crypto this uses, spelled out so that no DOM or Node types are needed. */
interface WebCrypto {
  getRandomValues(bytes: Uint8Array): Uint8Array;
  readonly subtle: {
    importKey(format: 'raw', key: Uint8Array, algorithm: string, extractable: false, uses: readonly string[]): Promise<unknown>;
    encrypt(how: object, key: unknown, data: Uint8Array): Promise<ArrayBuffer>;
    decrypt(how: object, key: unknown, data: Uint8Array): Promise<ArrayBuffer>;
  };
}
interface Platform {
  readonly crypto?: WebCrypto;
  readonly TextEncoder: new () => { encode(text: string): Uint8Array };
  readonly TextDecoder: new () => { decode(bytes: ArrayBuffer): string };
  btoa(text: string): string;
  atob(text: string): string;
}
const platform = globalThis as unknown as Platform;

/**
 * Encrypts every value before it reaches another store, with AES-256-GCM.
 *
 * It protects what lies in a file, a database or a backup. It is only as safe as its key: keep that in the system's safe
 * or in the server's secrets, never in the same store and never in a web page, whose code everyone can read.
 *
 * A value belongs to its name. Moved to another one, or changed by a single bit, it no longer opens. For Node and
 * browsers; React Native has no Web Crypto, so use `SystemSecureStore` there.
 */
export class EncryptedStore extends Repository implements SecureStore {
  readonly isSecure = true;
  private readonly secret: Uint8Array;
  private imported: Promise<unknown> | undefined;

  /** @param secret 32 random bytes. A password is not a key: derive one from it first. */
  constructor(
    private readonly store: KeyValueStore,
    secret: Uint8Array,
    logger?: Logger,
  ) {
    super(logger);
    if (secret.length !== KEY_BYTES) throw new RangeError(`The key has ${secret.length} bytes, not ${KEY_BYTES}`);
    this.secret = secret.slice();
  }

  async read(key: string): Promise<Result<string | null>> {
    const kept = await this.store.read(key);
    if (!kept.ok || kept.value === null) return kept;
    const { value } = kept;
    return this.guard(() => this.open(key, value), readFailed);
  }

  async write(key: string, value: string): Promise<Result<void>> {
    const sealed = await this.guard(() => this.seal(key, value), writeFailed);
    return sealed.ok ? this.store.write(key, sealed.value) : sealed;
  }

  async remove(key: string): Promise<Result<void>> {
    const removed = await this.store.remove(key);
    return removed.ok ? ok() : removed;
  }

  private async seal(name: string, value: string): Promise<string> {
    const nonce = webCrypto().getRandomValues(new Uint8Array(NONCE_BYTES));
    const sealed = new Uint8Array(await webCrypto().subtle.encrypt(how(name, nonce), await this.key(), encode(value)));
    return platform.btoa(Array.from([...nonce, ...sealed], (byte) => String.fromCharCode(byte)).join(''));
  }

  private async open(name: string, kept: string): Promise<string> {
    const bytes = Uint8Array.from(platform.atob(kept), (char) => char.charCodeAt(0));
    const nonce = bytes.slice(0, NONCE_BYTES);
    const opened = await webCrypto().subtle.decrypt(how(name, nonce), await this.key(), bytes.slice(NONCE_BYTES));
    return new platform.TextDecoder().decode(opened);
  }

  private key(): Promise<unknown> {
    this.imported ??= webCrypto().subtle.importKey('raw', this.secret, ALGORITHM, false, ['encrypt', 'decrypt']);
    return this.imported;
  }
}

const encode = (text: string): Uint8Array => new platform.TextEncoder().encode(text);

/** The name is authenticated with the value, so two values cannot be swapped. */
const how = (name: string, iv: Uint8Array): object => ({ name: ALGORITHM, iv, additionalData: encode(name) });

const webCrypto = (): WebCrypto => {
  if (platform.crypto?.subtle === undefined) throw new Error('No Web Crypto here. On React Native use SystemSecureStore.');
  return platform.crypto;
};
