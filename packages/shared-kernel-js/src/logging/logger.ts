import type { LogDetails } from './log-details.js';
import { LogLevel } from './log-level.js';

/** Where an app writes what happened. Implement `log`; the rest come with it. */
export abstract class Logger {
  abstract log(level: LogLevel, message: string, details?: LogDetails): void;

  debug(message: string, details?: LogDetails): void {
    this.log(LogLevel.debug, message, details);
  }

  info(message: string, details?: LogDetails): void {
    this.log(LogLevel.info, message, details);
  }

  warning(message: string, details?: LogDetails): void {
    this.log(LogLevel.warning, message, details);
  }

  error(message: string, details?: LogDetails): void {
    this.log(LogLevel.error, message, details);
  }
}
