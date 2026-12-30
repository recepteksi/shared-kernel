/** How much a log line matters. */
export const LogLevel = { debug: 'debug', info: 'info', warning: 'warning', error: 'error' } as const;

export type LogLevel = (typeof LogLevel)[keyof typeof LogLevel];
