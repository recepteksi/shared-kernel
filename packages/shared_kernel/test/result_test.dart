import 'package:shared_kernel/shared_kernel.dart';
import 'package:test/test.dart';

void main() {
  const failure = Failure(FailureCodes.notFound);
  const Result<int> good = Result.ok(2);
  const Result<int> bad = Result.err(failure);

  test('gives its value or its failure, never both', () {
    expect((good.isOk, good.isErr, good.valueOrNull, good.failureOrNull), (true, false, 2, null));
    expect((bad.isOk, bad.isErr, bad.valueOrNull, bad.failureOrNull), (false, true, null, failure));
  });

  test('is read with a switch that has to handle both', () {
    String say(Result<int> result) => switch (result) {
      Ok(:final value) => 'got $value',
      Err(:final failure) => 'no: ${failure.code}',
    };
    expect([say(good), say(bad)], ['got 2', 'no: not_found']);
  });

  test('carries a failure through every step after it', () async {
    expect(good.map((n) => n * 2), const Ok(4));
    expect(good.flatMap((n) => Ok('$n')), const Ok('2'));
    expect(await good.flatMapAsync((n) async => Ok(n + 1)), const Ok(3));
    expect(bad.map((n) => n * 2), const Err<int>(failure));
    expect(bad.flatMap((n) => Ok('$n')), const Err<String>(failure));
    expect(await bad.flatMapAsync((n) async => Ok(n + 1)), const Err<int>(failure));
  });

  test('changes its failure and leaves a value alone', () {
    const other = Failure(FailureCodes.network);
    expect(bad.mapFailure((_) => other), const Err<int>(other));
    expect(good.mapFailure((_) => other), good);
  });

  test('hands over what was already checked, and says so when it was not', () {
    expect((good.requireValue, bad.requireFailure), (2, failure));
    expect(() => bad.requireValue, throwsStateError);
    expect(() => good.requireFailure, throwsStateError);
  });

  test('falls back only when it failed', () {
    expect((good.getOrElse((_) => 9), bad.getOrElse((_) => 9)), (2, 9));
  });

  test('is equal by content and says what it holds', () {
    final results = [const Ok(1), const Ok(1), const Err<int>(failure), const Err<int>(failure)];
    expect(results.toSet(), hasLength(2));
    expect(('$good', '$bad'), ('Ok(2)', 'Err(Failure(not_found))'));
  });
}
