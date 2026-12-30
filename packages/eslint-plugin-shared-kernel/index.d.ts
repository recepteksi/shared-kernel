import type { ESLint, Linter, Rule } from 'eslint';

type RuleName = 'use-kernel-chars' | 'no-local-kernel-type' | 'failure-codes-in-one-place' | 'one-type-per-file' | 'catch-only-in-guard';

declare const plugin: ESLint.Plugin & {
  readonly rules: Readonly<Record<RuleName, Rule.RuleModule>>;
  readonly configs: { readonly recommended: Linter.Config; readonly strict: Linter.Config };
};

export default plugin;
