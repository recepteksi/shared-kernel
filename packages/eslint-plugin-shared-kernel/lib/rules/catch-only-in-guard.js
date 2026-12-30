const DOCS = 'https://github.com/recepteksi/shared-kernel/tree/main/packages/eslint-plugin-shared-kernel#catch-only-in-guard';

export const catchOnlyInGuard = {
  meta: {
    type: 'problem',
    docs: { description: 'Refuse `catch`: Guard catches, logs, and answers with a Result.', url: DOCS },
    messages: { caught: 'An error caught here is one nobody logs or answers for. Use `guard` or `guardOr` of @shared-kernel/core.' },
    schema: [],
  },
  create: (context) => ({ CatchClause: (node) => context.report({ node, messageId: 'caught' }) }),
};
