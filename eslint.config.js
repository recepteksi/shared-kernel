import js from '@eslint/js';
import tseslint from 'typescript-eslint';
import sharedKernel from './packages/eslint-plugin-shared-kernel/index.js';

export default tseslint.config(
  { ignores: ['**/dist/', '**/build/', '**/coverage/', '**/.dart_tool/'] },
  js.configs.recommended,
  ...tseslint.configs.strict,
  { files: ['**/*.{js,mjs}'], languageOptions: { globals: { Buffer: 'readonly', console: 'readonly', process: 'readonly', URL: 'readonly' } } },
  // The rules this library ships, on itself. The two about second copies are off: this is the first copy.
  {
    ...sharedKernel.configs.strict,
    files: ['packages/shared-kernel-js/src/**/*.ts'],
    rules: {
      ...sharedKernel.configs.strict.rules,
      'shared-kernel/use-kernel-chars': 'off',
      'shared-kernel/no-local-kernel-type': 'off',
      'shared-kernel/failure-codes-in-one-place': 'off',
    },
  },
  { files: ['packages/shared-kernel-js/src/base/guard.ts'], rules: { 'shared-kernel/catch-only-in-guard': 'off' } },
  // Building blocks are meant to be extended, so an empty subclass says what it is.
  { rules: { '@typescript-eslint/no-extraneous-class': 'off', '@typescript-eslint/no-invalid-void-type': 'off', eqeqeq: 'error' } },
);
