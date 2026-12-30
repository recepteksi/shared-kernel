# @shared-kernel/core

The small core every app shares, so no app writes it again. No dependencies. ESM and CommonJS, for Node, the web and React
Native.

- **`Result`**: a value, or the failure that stopped it. Plain data, so it survives JSON and a store.
- **`Failure` and `FailureCodes`**: one list of codes for every app and its server. An app adds only its own.
- **`Entity`, `ValueObject`, `ReadModel`, `UseCase`, `Repository`, `Service`**: equality, rules and error handling, done once.
- **`KeyValueStore`, `Logger`, `Clock`**: ports you plug an adapter into, with one ready for tests.
- **`SystemSecureStore`, `EncryptedStore`, `WebStorageStore`**: secrets in the system's safe (`expo-secure-store` fits as it is),
  AES-256-GCM over any store for Node and the web, and the browser's storage.
- **`Chars`, `Numbers`, `TimeUnits`, `Patterns`** and type guards such as `isRecord`.
- **`Spacing`, `Radii`, `TextSizes`, `Motion`, `Breakpoints`, `contrastRatio`**: design tokens as plain numbers.

## Install

```sh
npm install @shared-kernel/core
```

## Use

```ts
import { Failure, FailureCodes, Repository, type Result } from '@shared-kernel/core';

class NoteRepository extends Repository {
  // Write the happy path. A throw becomes a failure, and is logged.
  load(id: string): Promise<Result<Note>> {
    return this.guard(() => api.note(id), (error) => (error instanceof Offline ? new Failure(FailureCodes.network) : null));
  }
}

const loaded = await notes.load(id);
if (!loaded.ok) return explain(loaded.failure.kind);
show(loaded.value);
```

On a server, `failure.code.httpStatus` is the status to answer with, and `JSON.stringify(failure)` leaves out what was
thrown.

An app's own codes go in one file:

```ts
export const AppFailureCodes = {
  wrongPin: failureCode('wrong_pin', FailureKind.validation, 400),
} as const;
```

[`@shared-kernel/eslint-plugin`](https://www.npmjs.com/package/@shared-kernel/eslint-plugin) refuses a second copy.
[`shared_kernel`](https://pub.dev/packages/shared_kernel) is the same library in Dart, generated from the same list.
