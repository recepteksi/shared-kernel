# shared-kernel

The small core every app shares, in Dart and TypeScript.

In domain-driven design a *shared kernel* is the part several applications agree to have in common: small, explicit, and
changed only on purpose. This one holds what each new app would otherwise write again.

| Package | For | Has |
|---|---|---|
| [`shared_kernel`](packages/shared_kernel) | Dart, Flutter | Constants, results, failures, building blocks, ports, design tokens |
| [`shared_kernel_flutter`](packages/shared_kernel_flutter) | Flutter | Brand palette, Material theme, `shared_preferences` store, logger |
| [`shared_kernel_secure_storage`](packages/shared_kernel_secure_storage) | Flutter | The encrypted store: Keychain and Keystore |
| [`shared_kernel_lints`](packages/shared_kernel_lints) | Dart, Flutter | Analyzer rules that refuse a second copy |
| [`@shared-kernel/core`](packages/shared-kernel-js) | Node, web, React Native | The TypeScript twin of `shared_kernel` |
| [`@shared-kernel/eslint-plugin`](packages/eslint-plugin-shared-kernel) | ESLint 9 and later | The same rules for TypeScript |

## One spec, two languages

Characters, numbers, patterns, failure codes and sizes are written once, in [`spec/kernel.json`](spec/kernel.json), and
generated into both languages and both sets of lint rules. An app and its server therefore cannot disagree about what
`not_found` is called.

## The rules

They are in [CONTRIBUTING.md](CONTRIBUTING.md). The short version:

1. What the kernel has, an app imports. It does not write its own.
2. What a second app needs, moves here.
3. What only one app needs, stays there.

## License

MIT
