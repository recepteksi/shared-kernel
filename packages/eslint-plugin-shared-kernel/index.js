import { failureCodesInOnePlace } from './lib/rules/failure-codes-in-one-place.js';
import { noLocalKernelType } from './lib/rules/no-local-kernel-type.js';
import { useKernelChars } from './lib/rules/use-kernel-chars.js';

const plugin = {
  meta: { name: '@shared-kernel/eslint-plugin', version: '0.1.3' },
  rules: {
    'use-kernel-chars': useKernelChars,
    'no-local-kernel-type': noLocalKernelType,
    'failure-codes-in-one-place': failureCodesInOnePlace,
  },
  configs: {},
};

plugin.configs.recommended = {
  name: 'shared-kernel/recommended',
  plugins: { 'shared-kernel': plugin },
  rules: {
    'shared-kernel/use-kernel-chars': 'error',
    'shared-kernel/no-local-kernel-type': 'error',
    'shared-kernel/failure-codes-in-one-place': 'error',
  },
};

/** `recommended`, and how the code itself is written. */
plugin.configs.strict = {
  name: 'shared-kernel/strict',
  plugins: { 'shared-kernel': plugin },
  rules: {
    ...plugin.configs.recommended.rules,
    // Small types beside the code that uses them are how TypeScript is written, so only classes are counted.
    'max-classes-per-file': ['error', 1],
    'max-lines': ['error', { max: 300, skipBlankLines: true, skipComments: true }],
  },
};

export default plugin;
