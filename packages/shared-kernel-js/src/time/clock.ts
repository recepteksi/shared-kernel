/** What time it is. Asked for, not read from the system, so a test can say. */
export interface Clock {
  now(): Date;
}
