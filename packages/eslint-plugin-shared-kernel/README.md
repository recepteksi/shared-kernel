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

`configs.strict` has these rules, the two below about how code is written, and `max-lines` at 300.

## use-kernel-chars

Refuses `''`, `', '` and the other characters `Chars` names. Where the language itself wants a literal (an import, a key,
a type, a JSX attribute) it says nothing. `{ "ignore": ["empty"] }` leaves some out.

## no-local-kernel-type

Refuses a module that declares `Result`, `Failure`, `BaseEntity`, `CharConstants` and the like again. Import it. If it
lacks something, improve it in the kernel.

## failure-codes-in-one-place

Refuses a `failureCode('not_found', …)` the kernel already has, and any `failureCode(…)` outside the file whose name ends
in `failure-codes`. `{ "file": "errors" }` names another file.

## one-type-per-file

In `strict`. Refuses a second exported class, interface, type or enum in a file. A constant and its type under one name are
one thing, and what a file does not export does not count. `{ "ignore": "Props$" }` leaves names out, such as the props
beside a component.

## catch-only-in-guard

In `strict`. Refuses `catch`. `guard` and `guardOr` of `@shared-kernel/core` catch, log, and answer with a `Result`.
