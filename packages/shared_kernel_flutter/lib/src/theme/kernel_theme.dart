import 'package:material_ui/material_ui.dart';
import 'package:shared_kernel/shared_kernel.dart';
import 'package:shared_kernel_flutter/src/theme/brand_palette.dart';

/// The Material theme of [palette], with the kernel's sizes. An app changes what it must with `copyWith`.
///
/// [fontFamily] is the brand's font. [textScale] enlarges every size, for a screen read from across the room.
ThemeData kernelTheme(BrandPalette palette, {String? fontFamily, double textScale = 1}) {
  final scheme = palette.colorScheme;
  TextStyle style(double size, FontWeight weight, [Color? color]) =>
      TextStyle(fontSize: size * textScale, fontWeight: weight, color: color ?? palette.ink, fontFamily: fontFamily);
  final controlShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.r14));
  return ThemeData(
    useMaterial3: true,
    brightness: palette.brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: palette.background,
    dividerColor: palette.line,
    fontFamily: fontFamily,
    extensions: [palette],
    textTheme: TextTheme(
      displaySmall: style(TextSizes.t32, FontWeight.w700),
      headlineSmall: style(TextSizes.t24, FontWeight.w700),
      titleLarge: style(TextSizes.t20, FontWeight.w600),
      titleMedium: style(TextSizes.t16, FontWeight.w600),
      bodyLarge: style(TextSizes.t16, FontWeight.w400),
      bodyMedium: style(TextSizes.t15, FontWeight.w400),
      bodySmall: style(TextSizes.t13, FontWeight.w400, palette.inkMuted),
      labelLarge: style(TextSizes.t15, FontWeight.w600),
      labelMedium: style(TextSizes.t13, FontWeight.w600),
      labelSmall: style(TextSizes.t12, FontWeight.w600),
    ),
    cardTheme: CardThemeData(
      color: palette.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.r16),
        side: BorderSide(color: palette.line),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(Breakpoints.touchTarget, Breakpoints.touchTarget),
        shape: controlShape,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: palette.surface,
      contentPadding: const EdgeInsets.all(Spacing.s14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Radii.r14),
        borderSide: BorderSide(color: palette.line),
      ),
    ),
  );
}
