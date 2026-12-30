import type { ESLint, Linter, Rule } from 'eslint';

declare const plugin: ESLint.Plugin & {
  readonly rules: Readonly<Record<'use-kernel-chars' | 'no-local-kernel-type' | 'failure-codes-in-one-place', Rule.RuleModule>>;
  readonly configs: { readonly recommended: Linter.Config };
};

export default plugin;
