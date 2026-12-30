import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_kernel_flutter/shared_kernel_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

const _light = BrandPalette(
  background: Color(0xFFEBEFF1),
  surface: Color(0xFFFFFFFF),
  ink: Color(0xFF12181D),
  inkMuted: Color(0xFF52606A),
  line: Color(0xFFDCE2E6),
  accent: Color(0xFFFF7A1A),
  onAccent: Color(0xFF12181D),
  danger: Color(0xFFB91C1C),
  onDanger: Color(0xFFFFFFFF),
  warning: Color(0xFF8A5200),
  onWarning: Color(0xFFFFFFFF),
  success: Color(0xFF1F6F54),
  onSuccess: Color(0xFFFFFFFF),
);

final class _Broken extends Fake implements SharedPreferencesAsync {
  @override
  Future<String?> getString(String key) => throw StateError('disk');
  @override
  Future<void> setString(String key, String value) => throw StateError('disk');
  @override
  Future<void> remove(String key) => throw StateError('disk');
  @override
  Future<Set<String>> getKeys({Set<String>? allowList}) => throw StateError('disk');
}

void main() {
  group('BrandPalette', () {
    test('names the pairs nobody could read', () {
      expect(_light.unreadablePairs, isEmpty);
      expect(_light.copyWith(onAccent: _light.accent, inkMuted: _light.line).unreadablePairs, [
        'inkMuted on background',
        'inkMuted on surface',
        'onAccent on accent',
      ]);
    });

    test('copies, and blends into another', () {
      final dark = _light.copyWith(background: const Color(0xFF000000), brightness: Brightness.dark);
      expect(
        (dark.background, dark.accent, dark.brightness),
        (const Color(0xFF000000), _light.accent, Brightness.dark),
      );
      expect(_light.lerp(dark, 0).background, _light.background);
      expect((_light.lerp(dark, 1).background, _light.lerp(dark, 1).brightness), (dark.background, Brightness.dark));
      expect(_light.lerp(null, 1), same(_light));
    });
  });

  testWidgets('a widget reads the palette and the kernel sizes from the theme', (tester) async {
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        theme: kernelTheme(_light, textScale: 2),
        home: Builder(
          builder: (inner) {
            context = inner;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(context.palette.accent, _light.accent);
    expect(Theme.of(context).colorScheme.primary, _light.accent);
    expect(Theme.of(context).textTheme.bodyMedium?.fontSize, TextSizes.t15 * 2);
  });

  testWidgets('a theme without a palette says what is missing', (tester) async {
    late BuildContext context;
    await tester.pumpWidget(
      Builder(
        builder: (inner) {
          context = inner;
          return const SizedBox();
        },
      ),
    );
    expect(() => context.palette, throwsA(isA<FlutterError>()));
  });

  group('PreferencesStore', () {
    setUp(() => SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty());

    test('keeps, reads and forgets', () async {
      final store = PreferencesStore();
      expect(await store.read('a'), const Ok<String?>(null));
      await store.write('a', '1');
      expect(await store.read('a'), const Ok<String?>('1'));
      await store.write('b', '2');
      expect((await store.keys('a')).requireValue, ['a']);
      await store.remove('a');
      expect(await store.read('a'), const Ok<String?>(null));
    });

    test('answers a storage failure instead of throwing', () async {
      final store = PreferencesStore(preferences: _Broken());
      expect((await store.read('a')).failureOrNull?.code, FailureCodes.storageRead);
      expect((await store.write('a', '1')).failureOrNull?.code, FailureCodes.storageWrite);
      expect((await store.remove('a')).failureOrNull?.code, FailureCodes.storageWrite);
      expect((await store.keys()).failureOrNull?.code, FailureCodes.storageRead);
    });
  });

  test('DeveloperLogger writes every level', () {
    const log = DeveloperLogger('test');
    for (final level in LogLevel.values) {
      expect(() => log.log(level, 'line'), returnsNormally);
    }
  });
}
