/** What a thrown thing says about itself, for the log. */
export const messageOf = (cause: unknown): string => (cause instanceof Error ? cause.message : String(cause));
