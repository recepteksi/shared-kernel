import 'package:shared_kernel/shared_kernel.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A [KeyValueStore] in the system's settings (`shared_preferences`). Not for secrets: nothing encrypts it.
final class PreferencesStore extends Repository implements KeyValueStore {
  /// Uses [_preferences], or the platform's own.
  PreferencesStore({SharedPreferencesAsync? preferences, super.logger})
    : _preferences = preferences ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _preferences;

  @override
  Future<Result<String?>> read(String key) => guard(() => _preferences.getString(key), toFailure: _readFailed);

  @override
  Future<Result<void>> write(String key, String value) =>
      guard(() => _preferences.setString(key, value), toFailure: _writeFailed);

  @override
  Future<Result<void>> remove(String key) => guard(() => _preferences.remove(key), toFailure: _writeFailed);

  static Failure _readFailed(Object error) => Failure(FailureCodes.storageRead, cause: error);

  static Failure _writeFailed(Object error) => Failure(FailureCodes.storageWrite, cause: error);
}
