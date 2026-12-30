import { catchOnlyInGuard } from './lib/rules/catch-only-in-guard.js';
import { failureCodesInOnePlace } from './lib/rules/failure-codes-in-one-place.js';
import { noLocalKernelType } from './lib/rules/no-local-kernel-type.js';
import { oneTypePerFile } from './lib/rules/one-type-per-file.js';
import { useKernelChars } from './lib/rules/use-kernel-chars.js';

const plugin = {
  meta: { name: '@shared-kernel/eslint-plugin', version: '0.1.2' },
  rules: {
    'use-kernel-chars': useKernelChars,
    'no-local-kernel-type': noLocalKernelType,
    'failure-codes-in-one-place': failureCodesInOnePlace,
    'one-type-per-file': oneTypePerFile,
    'catch-only-in-guard': catchOnlyInGuard,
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
    'shared-kernel/one-type-per-file': 'error',
    'shared-kernel/catch-only-in-guard': 'error',
    'max-lines': ['error', { max: 300 }],
  },
};

export default plugin;
