/** How much a log line matters. */
export const LogLevel = { debug: 'debug', info: 'info', warning: 'warning', error: 'error' } as const;

export type LogLevel = (typeof LogLevel)[keyof typeof LogLevel];

export interface LogDetails {
  readonly error?: unknown;
  readonly [key: string]: unknown;
}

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

/** Writes nothing. */
export class SilentLogger extends Logger {
  log(): void {}
}
