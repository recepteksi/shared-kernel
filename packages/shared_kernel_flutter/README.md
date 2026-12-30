# shared_kernel_flutter

The Flutter half of [`shared_kernel`](https://pub.dev/packages/shared_kernel), which it exports: one import is enough.

## Install

```sh
flutter pub add shared_kernel_flutter
```

It uses [`material_ui`](https://pub.dev/packages/material_ui), where Flutter's Material widgets live now.

## A palette with the same roles in every app

Each app fills the roles with its own brand, so a widget written for one looks right in the next.

```dart
const palette = BrandPalette(
  background: Color(0xFFEBEFF1),
  surface: Color(0xFFFFFFFF),
  ink: Color(0xFF12181D),
  inkMuted: Color(0xFF52606A),
  line: Color(0xFFDCE2E6),
  accent: Color(0xFFFF7A1A),
  onAccent: Color(0xFF12181D),
  danger: Color(0xFFB91C1C),
  onDanger: Color(0xFFFFFFFF),
  warning: Color(0xFF8A5200),
  onWarning: Color(0xFFFFFFFF),
  success: Color(0xFF1F6F54),
  onSuccess: Color(0xFFFFFFFF),
);

MaterialApp(theme: kernelTheme(palette));

ColoredBox(color: context.palette.accent);
```

One line in a test keeps it readable for everyone (WCAG AA):

```dart
expect(palette.unreadablePairs, isEmpty);
```

## Adapters

| Class | Is a | Uses |
|---|---|---|
| `PreferencesStore` | `KeyValueStore` | `shared_preferences`. Not for secrets |
| `SystemSecureStore` | `SecureStore` | `flutter_secure_storage`: the Keychain and the Keystore |
| `DeveloperLogger` | `Logger` | `dart:developer`, so lines show in DevTools |

A token goes to the encrypted one. `SecureStore` is a type of its own, so a token cannot be handed to a plain store:

```dart
const SecureStore secrets = SystemSecureStore();

await secrets.write('session', token);
switch (await secrets.read('session')) {
  case Ok(:final value): resume(value); // null when nothing is kept
  case Err(): signInAgain();            // the safe is locked or broken
}
```
