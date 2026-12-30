import 'package:shared_kernel/shared_kernel.dart';
import 'package:test/test.dart';

void main() {
  test('every shared code has a word of its own', () {
    expect({for (final code in FailureCodes.values) code.value}, hasLength(FailureCodes.values.length));
  });

  test('every kind is reachable through a shared code', () {
    expect({for (final code in FailureCodes.values) code.kind}, FailureKind.values.toSet());
  });

  test('an HTTP status becomes the failure it stands for', () {
    const statuses = [200, 400, 401, 403, 404, 408, 409, 410, 418, 429, 500, 502, 503, 504, 599];
    expect(
      [for (final status in statuses) Failure.fromHttpStatus(status).code.value],
      [
        'unexpected',
        'validation',
        'unauthorized',
        'forbidden',
        'not_found',
        'timeout',
        'conflict',
        'not_found',
        'validation',
        'too_many_requests',
        'server',
        'bad_response',
        'unavailable',
        'timeout',
        'server',
      ],
    );
  });

  test('an app adds a code of its own and a screen still answers it by kind', () {
    const wrongPin = FailureCode('wrong_pin', FailureKind.validation);
    const failure = Failure(wrongPin, field: 'pin');
    expect(
      (failure.kind, failure.field, '$failure'),
      (FailureKind.validation, 'pin', 'Failure(wrong_pin, field: pin)'),
    );
  });

  test('is equal by what it says, not by what was thrown', () {
    Failure tooShort(int min, [Object? cause]) => Failure(FailureCodes.tooShort, params: {'min': min}, cause: cause);
    expect(tooShort(8, 'a'), tooShort(8, 'b'));
    expect(tooShort(8).hashCode, tooShort(8).hashCode);
    expect(tooShort(8), isNot(tooShort(9)));
    expect(tooShort(8), isNot(const Failure(FailureCodes.tooShort)));
    expect(
      const Failure(FailureCodes.conflict, messageKey: 'a'),
      isNot(const Failure(FailureCodes.conflict, messageKey: 'b')),
    );
    expect('${const Failure(FailureCodes.server, message: 'boom')}', 'Failure(server, boom)');
    expect('${tooShort(8, 'why')}', 'Failure(too_short, cause: why)');
  });
}
