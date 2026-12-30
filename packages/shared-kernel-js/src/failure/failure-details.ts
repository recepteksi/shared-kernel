/** What a failure may say besides its code. */
export interface FailureDetails {
  /** The input to blame, when one can be. */
  readonly field?: string | undefined;
  /** Values for the translated sentence, such as a minimum length. */
  readonly params?: Readonly<Record<string, string | number>> | undefined;
  /** A more exact key for the words than the code, when the server sent one. */
  readonly messageKey?: string | undefined;
  /** What happened, in English. For the log, never for the screen. */
  readonly message?: string | undefined;
  /** What was thrown. For the log, never for the screen. */
  readonly cause?: unknown;
}
