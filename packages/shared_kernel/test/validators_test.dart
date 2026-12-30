import 'package:shared_kernel/shared_kernel.dart';
import 'package:test/test.dart';

void main() {
  String? codeOf<T>(Validator<T> validator, T value) => validator.check(value)?.code.value;

  test('NotBlank refuses whitespace', () {
    expect([codeOf(const NotBlank(), ' \n'), codeOf(const NotBlank(), 'a')], ['required', null]);
  });

  test('NotEmptyList wants one item', () {
    expect(
      [
        codeOf(const NotEmptyList<int>(), <int>[]),
        codeOf(const NotEmptyList<int>(), [1]),
      ],
      ['required', null],
    );
  });

  test('LengthBetween says how long, and counts an emoji once', () {
    const rule = LengthBetween(min: 2, max: 3, field: 'name');
    expect(rule.check('a'), const Failure(FailureCodes.tooShort, field: 'name', params: {'min': 2}));
    expect(rule.check('abcd'), const Failure(FailureCodes.tooLong, field: 'name', params: {'max': 3}));
    expect(rule.check('👍👍👍'), isNull);
    expect(const LengthBetween(min: 1).check('a' * 9999), isNull);
  });

  test('WithinRange includes both ends and refuses what is no number', () {
    const rule = WithinRange(min: 1, max: 5);
    expect(
      [
        for (final n in [0, 1, 5, 6, double.nan]) codeOf<num>(rule, n),
      ],
      ['out_of_range', null, null, 'out_of_range', 'out_of_range'],
    );
  });

  test('ContainedIn and MatchesPattern answer with the code they were given', () {
    const wrong = FailureCode('wrong_grade', FailureKind.validation);
    expect(
      [
        codeOf(const ContainedIn([7, 8], code: wrong), 9),
        codeOf(const ContainedIn([7, 8]), 8),
      ],
      ['wrong_grade', null],
    );
    expect(
      [codeOf(MatchesPattern(Patterns.digitsOnly), '12a'), codeOf(MatchesPattern(Patterns.digitsOnly), '12')],
      ['invalid_format', null],
    );
  });

  test('EmailShape catches a typo and nothing more', () {
    expect(
      [
        for (final e in ['a@b.co', 'a@b', 'a b@c.co', '@b.co']) codeOf(const EmailShape(), e),
      ],
      [null, 'invalid_email', 'invalid_email', 'invalid_email'],
    );
  });
}
