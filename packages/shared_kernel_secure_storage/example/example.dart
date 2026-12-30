import 'package:shared_kernel/shared_kernel.dart';
import 'package:shared_kernel_secure_storage/shared_kernel_secure_storage.dart';

Future<String?> restoreSession() async {
  const SecureStore secrets = SystemSecureStore();
  return (await secrets.read('session')).valueOrNull;
}
