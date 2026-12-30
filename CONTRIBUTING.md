# Contributing

## What belongs here

| Question | Answer |
|---|---|
| Does the kernel have it already? | Import it. The lint rules refuse a second copy. |
| Do two apps need it, or would the next one? | Add it here, then use it from here. |
| Does it name one app's business (a recipe, a warehouse, a prayer time)? | It stays in that app. |
| Does it need a new dependency? | Not in `shared_kernel` or `@shared-kernel/core`: they have none worth naming. Make an adapter package. |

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

How code is written follows its language, and the library's own lint rules check it here too:

| | Dart | TypeScript |
|---|---|---|
| Per file | One public type, named after it; a sealed type may keep its cases | One class; small types stay beside the code that uses them |
| Errors | Caught only by `Guard` | `Guard` for work that can fail; `catch` where the language needs it |
| Length | 300 lines of code | 300 lines of code |

Public members are documented. A bug fix comes with the test that would have caught it.

```sh
flutter pub get && npm ci
npm run verify
```

## Versions

Each package has its own version. [Semantic versioning](https://semver.org) decides it. While it starts with 0, a breaking
change raises the middle number.

| You change | Raise |
|---|---|
| One package | That package |
| `spec/kernel.json` | Every package whose generated files change: git shows them |
| `shared_kernel`, within the range `shared_kernel_flutter` takes (0.1.1 → 0.1.2) | Only `shared_kernel`: apps get it with the Flutter package they have |
| `shared_kernel`, out of that range (0.1.2 → 0.2.0), or the Flutter package uses something new in it | Both |

| Change | Example | Version |
|---|---|---|
| Removes or renames something, or changes a value | `Chars.dash` is another character | 0.1.0 → 0.2.0 |
| Adds something | a new failure code | 0.1.0 → 0.1.1 |
| Fixes something | a validator that was too strict | 0.1.0 → 0.1.1 |

```sh
node tool/version.mjs shared_kernel 0.1.2   # then write its changelog
```

## Releasing

Merging to `main` releases. The workflow checks everything, then tags and publishes each package whose version is not out
yet, and leaves the others alone. A pull request that changes what a package ships without raising its version fails its
check, and so does one that leaves a package behind the kernel it needs.
