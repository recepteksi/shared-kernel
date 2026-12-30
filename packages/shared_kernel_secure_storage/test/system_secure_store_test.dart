import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_kernel/shared_kernel.dart';
import 'package:shared_kernel_secure_storage/shared_kernel_secure_storage.dart';

final class _Locked extends Fake implements FlutterSecureStorage {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw PlatformException(code: 'locked');
}

void main() {
  test('keeps, reads and forgets a secret', () async {
    FlutterSecureStorage.setMockInitialValues({'old': '1'});
    const SecureStore store = SystemSecureStore();
    expect(await store.read('old'), const Ok<String?>('1'));
    await store.write('token', 'abc');
    expect(await store.read('token'), const Ok<String?>('abc'));
    expect((await store.keys('tok')).requireValue, ['token']);
    await store.remove('token');
    expect(await store.read('token'), const Ok<String?>(null));
  });

  test('answers a failure when the safe is locked', () async {
    final store = SystemSecureStore(storage: _Locked());
    expect((await store.read('a')).failureOrNull?.code, FailureCodes.storageRead);
    expect((await store.write('a', '1')).failureOrNull?.code, FailureCodes.storageWrite);
    expect((await store.remove('a')).failureOrNull?.code, FailureCodes.storageWrite);
    expect((await store.keys()).failureOrNull?.code, FailureCodes.storageRead);
  });
}
