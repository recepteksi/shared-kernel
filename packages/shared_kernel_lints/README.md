# shared_kernel_lints

Analyzer rules that keep an app on [`shared_kernel`](https://pub.dev/packages/shared_kernel). They show in the editor and
fail `dart analyze --fatal-warnings`.

## Install

In the `analysis_options.yaml` at the root of the app (Dart 3.13 or later). It is a plugin, not a dependency:

```yaml
plugins:
  shared_kernel_lints: ^0.1.0
```

Restart the analysis server. All rules are on.

| Rule | Refuses | Instead |
|---|---|---|
| `use_kernel_chars` | `''`, `', '` and other characters the kernel names | `Chars.empty`, `Chars.commaSpace` |
| `no_local_kernel_type` | Declaring `Result`, `Failure`, `BaseEntity`, `CharConstants` and the like again | Import it, or improve it in the kernel |
| `failure_code_is_shared` | A `FailureCode('not_found', …)` the kernel already has | `FailureCodes.notFound` |
| `failure_codes_in_one_place` | A `FailureCode` outside the file ending in `failure_codes.dart` | Move it there |

They look at `lib/` only. Turn one off where it is wrong:

```dart
// ignore: shared_kernel_lints/use_kernel_chars
```
