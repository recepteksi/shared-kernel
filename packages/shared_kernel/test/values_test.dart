import 'package:shared_kernel/shared_kernel.dart';
import 'package:test/test.dart';

void main() {
  test('contrast agrees with the WCAG reference values', () {
    expect(contrastRatio(NeutralColors.black, NeutralColors.white), closeTo(21, 0.01));
    expect(contrastRatio(0xFF777777, NeutralColors.white), closeTo(4.48, 0.01));
    expect(contrastRatio(NeutralColors.white, NeutralColors.white), 1);
    expect(hasReadableContrast(0xFF777777, NeutralColors.white), isFalse);
    expect(hasReadableContrast(0xFF777777, NeutralColors.white, isLarge: true), isTrue);
  });

  test('JSON is read without trusting it', () {
    const json = JsonFields({'name': 'Soup', 'rating': 5, 'tags': <Object?>[], 'gone': null});
    expect(json.required<String>('name'), const Ok('Soup'));
    expect(json.required<double>('rating'), const Ok(5.0));
    expect(json.required<int>('name'), const Err<int>(Failure(FailureCodes.badResponse, field: 'name')));
    expect(json.required<String>('gone').failureOrNull?.field, 'gone');
    expect(json.optional<String>('gone'), isNull);
    expect(json.optional<List<Object?>>('tags'), isEmpty);
  });

  test('the shared patterns match what they are named after', () {
    expect(Patterns.uuid.hasMatch('c75eda90-1234-4abc-8def-0123456789ab'), isTrue);
    expect([Patterns.hexColor.hasMatch('#FFF'), Patterns.hexColor.hasMatch('#FFFF1')], [true, false]);
    expect([Patterns.httpUrl.hasMatch('https://a.co'), Patterns.httpUrl.hasMatch('ftp://a.co')], [true, false]);
    expect([Patterns.hasUppercase.hasMatch('aB'), Patterns.hasDigit.hasMatch('a')], [true, false]);
  });

  test('sizes are called by their number, so none can mean two things', () {
    expect([Spacing.s8, Radii.r14, TextSizes.t16, Breakpoints.touchTarget], [8, 14, 16, 48]);
    expect([Chars.empty, Chars.commaSpace, '${Numbers.one}', '${TimeUnits.daysPerWeek}'], ['', ', ', '1', '7']);
    expect([Motion.quick.inMilliseconds, Opacities.placeholder, Radii.round], [150, 0.5, 9999]);
  });
}
