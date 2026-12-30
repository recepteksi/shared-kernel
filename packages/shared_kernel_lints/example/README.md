```yaml
# analysis_options.yaml
include: package:lints/recommended.yaml

plugins:
  shared_kernel_lints: ^0.1.0
```

```dart
final name = parts.join(', '); // use_kernel_chars: Chars.commaSpace
class BaseEntity {}            // no_local_kernel_type: Entity
```
