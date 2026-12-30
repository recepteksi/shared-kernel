# shared_kernel_secure_storage

The encrypted store of [`shared_kernel`](https://pub.dev/packages/shared_kernel): secrets in the Keychain and the Keystore,
through [`flutter_secure_storage`](https://pub.dev/packages/flutter_secure_storage).

```sh
flutter pub add shared_kernel_secure_storage
```

```dart
const SecureStore secrets = SystemSecureStore();

await secrets.write('session', token);
switch (await secrets.read('session')) {
  case Ok(:final value): resume(value); // null when nothing is kept
  case Err(): signInAgain();            // the safe is locked or broken
}
```

`SecureStore` is a type of its own, so a token cannot be handed to a plain `KeyValueStore`.

It is a package of its own because it brings native code: an app with no secrets should not have to build it.
