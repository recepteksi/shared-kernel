import 'package:shared_kernel/src/result/result.dart';
import 'package:shared_kernel/src/storage/secure_store.dart';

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
