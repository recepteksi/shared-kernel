/** What time it is. Asked for, not read from the system, so a test can say. */
export interface Clock {
  now(): Date;
}

/** The machine's own clock. */
export class SystemClock implements Clock {
  now(): Date {
    return new Date();
  }
}
