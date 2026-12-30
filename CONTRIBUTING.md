# Contributing

## What belongs here

| Question | Answer |
|---|---|
| Does the kernel have it already? | Import it. The lint rules refuse a second copy. |
| Do two apps need it, or would the next one? | Add it here, then use it from here. |
| Does it name one app's business (a recipe, a warehouse, a prayer time)? | It stays in that app. |
| Does it need a new dependency? | Not in `shared_kernel` or `shared-kernel`: they have none worth naming. Make an adapter package. |

An app's own failure codes are built with the kernel's `FailureCode`, in one file whose name ends in `failure_codes`
(`failure-codes` in TypeScript). An app's own storage, logger or clock implements the kernel's port.

## Changing a value

Constants, codes and sizes live in `spec/kernel.json`. Edit it, then:

```sh
node tool/generate.mjs
```

Never edit a file that starts with `GENERATED`. CI compares them with the spec.

## Changing code

Dart and TypeScript keep the same names and the same behaviour. A change to one comes with the change to the other, or
with a sentence in the pull request saying why the other has no use for it.

Public members are documented. A bug fix comes with the test that would have caught it.

```sh
flutter pub get && npm ci
npm run verify
```

## Versions

All five packages share one version, and [semantic versioning](https://semver.org) decides it. While it starts with 0, a
breaking change raises the middle number.

| Change | Example | Version |
|---|---|---|
| Removes or renames something, or changes a value | `Chars.dash` is another character | 0.1.0 → 0.2.0 |
| Adds something | a new failure code | 0.1.0 → 0.1.1 |
| Fixes something | a validator that was too strict | 0.1.0 → 0.1.1 |

```sh
node tool/version.mjs 0.1.1   # sets it everywhere; then write the changelogs
```

## Releasing

Merging to `main` releases. The workflow checks everything, tags the commit, and publishes each package that is not
already at that version. A pull request that changes a package without raising the version fails its check.
