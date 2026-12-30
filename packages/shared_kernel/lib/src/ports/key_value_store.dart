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

/// A [KeyValueStore] the system encrypts. A type of its own, so a token cannot be handed to a plain one.
abstract interface class SecureStore implements KeyValueStore {}

/// Keeps everything in memory. For tests, and for a platform with nothing better.
final class InMemoryKeyValueStore implements SecureStore {
  /// Starts with [initial].
  InMemoryKeyValueStore([Map<String, String> initial = const {}]) : _values = {...initial};

  final Map<String, String> _values;

  /// Everything kept, for a test to look at.
  Map<String, String> get values => Map.unmodifiable(_values);

  @override
  Future<Result<String?>> read(String key) async => Ok(_values[key]);

  @override
  Future<Result<void>> write(String key, String value) async {
    _values[key] = value;
    return const Ok(null);
  }

  @override
  Future<Result<List<String>>> keys([String prefix = '']) async =>
      Ok([..._values.keys.where((key) => key.startsWith(prefix))]);

  @override
  Future<Result<void>> remove(String key) async {
    _values.remove(key);
    return const Ok(null);
  }
}
