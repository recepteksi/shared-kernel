import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_kernel/shared_kernel.dart';
import 'package:shared_kernel_flutter/src/adapters/storage_failures.dart';

/// Secrets in the system's own safe: the Keychain, the Keystore, the Windows and Linux ones.
///
/// On the web there is no such safe. What is kept there is encrypted, but the page that reads it holds the key, so keep a
/// session in an `HttpOnly` cookie instead.
final class SystemSecureStore extends Repository implements SecureStore {
  /// Uses [_storage], for its own options, or the plugin as it comes.
  const SystemSecureStore({this._storage = const FlutterSecureStorage(), super.logger});

  final FlutterSecureStorage _storage;

  @override
  Future<Result<String?>> read(String key) => guard(() => _storage.read(key: key), toFailure: readFailed);

  @override
  Future<Result<void>> write(String key, String value) => guard(
    () => _storage.write(key: key, value: value),
    toFailure: writeFailed,
  );

  @override
  Future<Result<List<String>>> keys([String prefix = Chars.empty]) => guard(
    () async => [...(await _storage.readAll()).keys.where((key) => key.startsWith(prefix))],
    toFailure: readFailed,
  );

  @override
  Future<Result<void>> remove(String key) => guard(() => _storage.delete(key: key), toFailure: writeFailed);
}
