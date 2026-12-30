import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_kernel/shared_kernel.dart';

/// Secrets in the system's own safe: the Keychain, the Keystore, the Windows and Linux ones.
///
/// On the web there is no such safe. What is kept there is encrypted, but the page that reads it holds the key, so keep a
/// session in an `HttpOnly` cookie instead.
final class SystemSecureStore extends Repository implements SecureStore {
  /// Uses [storage], for its own options, or the plugin as it comes.
  const SystemSecureStore({FlutterSecureStorage storage = const FlutterSecureStorage(), super.logger})
    : _storage = storage;

  final FlutterSecureStorage _storage;

  @override
  Future<Result<String?>> read(String key) => guard(() => _storage.read(key: key), toFailure: _readFailed);

  @override
  Future<Result<void>> write(String key, String value) => guard(
    () => _storage.write(key: key, value: value),
    toFailure: _writeFailed,
  );

  @override
  Future<Result<List<String>>> keys([String prefix = Chars.empty]) => guard(
    () async => [...(await _storage.readAll()).keys.where((key) => key.startsWith(prefix))],
    toFailure: _readFailed,
  );

  @override
  Future<Result<void>> remove(String key) => guard(() => _storage.delete(key: key), toFailure: _writeFailed);

  static Failure _readFailed(Object error) => Failure(FailureCodes.storageRead, cause: error);

  static Failure _writeFailed(Object error) => Failure(FailureCodes.storageWrite, cause: error);
}
