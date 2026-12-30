# shared_kernel_lints

Analyzer rules that keep an app on [`shared_kernel`](https://pub.dev/packages/shared_kernel). They show in the editor and
fail `dart analyze --fatal-warnings`.

## Install

In the `analysis_options.yaml` at the root of the app (Dart 3.13 or later). It is a plugin, not a dependency:

```yaml
plugins:
  shared_kernel_lints: ^0.1.2
```

Restart the analysis server. These rules are on:

| Rule | Refuses | Instead |
|---|---|---|
| `use_kernel_chars` | `''`, `', '` and other characters the kernel names | `Chars.empty`, `Chars.commaSpace` |
| `no_local_kernel_type` | Declaring `Result`, `Failure`, `BaseEntity`, `CharConstants` and the like again | Import it, or improve it in the kernel |
| `failure_code_is_shared` | A `FailureCode('not_found', …)` the kernel already has | `FailureCodes.notFound` |
| `failure_codes_in_one_place` | A `FailureCode` outside the file ending in `failure_codes.dart` | Move it there |

These are about how the code is written, and off until you switch them on:

| Rule | Refuses |
|---|---|
| `one_type_per_file` | A second public type in a file. A sealed type and its cases may share one |
| `catch_only_in_guard` | `catch`, `on` and `catchError`: the kernel's `Guard` catches, logs and answers with a `Result` |
| `short_file` | A file of more than 300 lines of code; comments and empty lines do not count |

```yaml
plugins:
  shared_kernel_lints:
    version: ^0.1.2
    diagnostics:
      one_type_per_file: true
      catch_only_in_guard: true
      short_file: true
```

They look at `lib/` only. Turn one off where it is wrong:

```dart
// ignore: shared_kernel_lints/use_kernel_chars
```
