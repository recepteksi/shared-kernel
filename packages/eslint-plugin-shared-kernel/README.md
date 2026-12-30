# @shared-kernel/eslint-plugin

ESLint rules that keep an app on [`@shared-kernel/core`](https://www.npmjs.com/package/@shared-kernel/core). ESLint 9 or later, flat
config.

```sh
npm install --save-dev @shared-kernel/eslint-plugin
```

```js
// eslint.config.js
import sharedKernel from '@shared-kernel/eslint-plugin';

export default [sharedKernel.configs.recommended];
```

`configs.strict` adds two of ESLint's own: one class per file (`max-classes-per-file`; types and interfaces do not count) and
at most 300 lines of code (`max-lines`; comments and empty lines do not count).

## use-kernel-chars

Refuses `''`, `', '` and the other characters `Chars` names. Where the language itself wants a literal (an import, a key,
a type, a JSX attribute) it says nothing. `{ "ignore": ["empty"] }` leaves some out.

## no-local-kernel-type

Refuses a module that declares `Result`, `Failure`, `BaseEntity`, `CharConstants` and the like again. Import it. If it
lacks something, improve it in the kernel.

## failure-codes-in-one-place

Refuses a `failureCode('not_found', …)` the kernel already has, and any `failureCode(…)` outside the file whose name ends
in `failure-codes`. `{ "file": "errors" }` names another file.
