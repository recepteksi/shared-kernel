import 'package:shared_kernel/src/result/result.dart';

/// Small things an app remembers: a setting, a choice, a cached answer.
abstract interface class KeyValueStore {
  /// What is kept under [key], or `null`.
  Future<Result<String?>> read(String key);

  /// Keeps [value] under [key].
  Future<Result<void>> write(String key, String value);

  /// The keys that start with [prefix], in no order; every key without one.
  Future<Result<List<String>>> keys([String prefix]);

  /// Forgets [key]. Forgetting what was never kept is fine.
  Future<Result<void>> remove(String key);
}
