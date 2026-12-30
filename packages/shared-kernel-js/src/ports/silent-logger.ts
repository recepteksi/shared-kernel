import { Logger } from './logger.js';

/** Writes nothing. */
export class SilentLogger extends Logger {
  log(): void {}
}
