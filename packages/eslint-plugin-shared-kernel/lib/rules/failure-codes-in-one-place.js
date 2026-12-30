import { failureCodeNames } from '../kernel-names.js';

const DOCS = 'https://github.com/recepteksi/shared-kernel/tree/main/packages/eslint-plugin-shared-kernel#failure-codes-in-one-place';
const DEFAULT_FILE = 'failure-codes';

export const failureCodesInOnePlace = {
  meta: {
    type: 'problem',
    docs: { description: "Keep an app's own failure codes in one file, and refuse one shared-kernel already has.", url: DOCS },
    messages: {
      shared: "'{{value}}' is `FailureCodes.{{name}}` in @shared-kernel/core.",
      elsewhere: 'Declare failure codes in {{file}} only. If another app could use this one, add it to shared-kernel.',
    },
    schema: [{ type: 'object', properties: { file: { type: 'string' } }, additionalProperties: false }],
    defaultOptions: [{ file: DEFAULT_FILE }],
  },
  create(context) {
    const file = context.options[0]?.file ?? DEFAULT_FILE;
    const base = context.filename.split(/[\\/]/).at(-1) ?? '';
    const isTheFile = base.replace(/\.[cm]?[jt]sx?$/, '').endsWith(file);
    return {
      CallExpression(node) {
        if (node.callee.type !== 'Identifier' || node.callee.name !== 'failureCode') return;
        const [first] = node.arguments;
        const value = first?.type === 'Literal' ? first.value : undefined;
        const name = failureCodeNames.get(value);
        if (name !== undefined) context.report({ node: first, messageId: 'shared', data: { value, name } });
        else if (!isTheFile) context.report({ node, messageId: 'elsewhere', data: { file } });
      },
    };
  },
};
