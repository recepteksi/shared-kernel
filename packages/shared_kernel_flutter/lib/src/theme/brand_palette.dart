import 'package:material_ui/material_ui.dart';
import 'package:shared_kernel/shared_kernel.dart';

/// An app's colours, by what they are for. Every app fills the same roles with its own brand, so a widget
/// written for one looks right in the next.
///
/// Read it with `context.palette` once `kernelTheme` is the app's theme.
@immutable
final class BrandPalette extends ThemeExtension<BrandPalette> {
  /// Fills every role.
  const BrandPalette({
    required this.background,
    required this.surface,
    required this.ink,
    required this.inkMuted,
    required this.line,
    required this.accent,
    required this.onAccent,
    required this.danger,
    required this.onDanger,
    required this.warning,
    required this.onWarning,
    required this.success,
    required this.onSuccess,
    this.brightness = Brightness.light,
  });

  /// Whether this is the light or the dark set.
  final Brightness brightness;

  /// Behind everything.
  final Color background;

  /// Cards, sheets and fields.
  final Color surface;

  /// Text and icons.
  final Color ink;

  /// Text that matters less.
  final Color inkMuted;

  /// Borders and dividers.
  final Color line;

  /// The brand: the main button, the selected tab.
  final Color accent;

  /// Text on [accent].
  final Color onAccent;

  /// Deleting, and what went wrong.
  final Color danger;

  /// Text on [danger].
  final Color onDanger;

  /// Worth a second look.
  final Color warning;

  /// Text on [warning].
  final Color onWarning;

  /// Done, and fine.
  final Color success;

  /// Text on [success].
  final Color onSuccess;

  /// The pairs that cannot be read by everyone (WCAG AA), by name. Assert it is empty in a test.
  List<String> get unreadablePairs => [
    for (final (name, ink, behind) in [
      ('ink on background', ink, background),
      ('ink on surface', ink, surface),
      ('inkMuted on background', inkMuted, background),
      ('inkMuted on surface', inkMuted, surface),
      ('onAccent on accent', onAccent, accent),
      ('onDanger on danger', onDanger, danger),
      ('onWarning on warning', onWarning, warning),
      ('onSuccess on success', onSuccess, success),
    ])
      if (!hasReadableContrast(ink.toARGB32(), behind.toARGB32())) name,
  ];

  /// The same colours as Material names them.
  ColorScheme get colorScheme => ColorScheme(
    brightness: brightness,
    primary: accent,
    onPrimary: onAccent,
    secondary: accent,
    onSecondary: onAccent,
    error: danger,
    onError: onDanger,
    surface: surface,
    onSurface: ink,
    onSurfaceVariant: inkMuted,
    outline: line,
    outlineVariant: line,
  );

  @override
  BrandPalette copyWith({
    Color? background,
    Color? surface,
    Color? ink,
    Color? inkMuted,
    Color? line,
    Color? accent,
    Color? onAccent,
    Color? danger,
    Color? onDanger,
    Color? warning,
    Color? onWarning,
    Color? success,
    Color? onSuccess,
    Brightness? brightness,
  }) => BrandPalette(
    background: background ?? this.background,
    surface: surface ?? this.surface,
    ink: ink ?? this.ink,
    inkMuted: inkMuted ?? this.inkMuted,
    line: line ?? this.line,
    accent: accent ?? this.accent,
    onAccent: onAccent ?? this.onAccent,
    danger: danger ?? this.danger,
    onDanger: onDanger ?? this.onDanger,
    warning: warning ?? this.warning,
    onWarning: onWarning ?? this.onWarning,
    success: success ?? this.success,
    onSuccess: onSuccess ?? this.onSuccess,
    brightness: brightness ?? this.brightness,
  );

  @override
  BrandPalette lerp(BrandPalette? other, double t) => other == null
      ? this
      : BrandPalette(
          background: Color.lerp(background, other.background, t)!,
          surface: Color.lerp(surface, other.surface, t)!,
          ink: Color.lerp(ink, other.ink, t)!,
          inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
          line: Color.lerp(line, other.line, t)!,
          accent: Color.lerp(accent, other.accent, t)!,
          onAccent: Color.lerp(onAccent, other.onAccent, t)!,
          danger: Color.lerp(danger, other.danger, t)!,
          onDanger: Color.lerp(onDanger, other.onDanger, t)!,
          warning: Color.lerp(warning, other.warning, t)!,
          onWarning: Color.lerp(onWarning, other.onWarning, t)!,
          success: Color.lerp(success, other.success, t)!,
          onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
          brightness: t < Numbers.half ? brightness : other.brightness,
        );
}

/// The palette of the theme around a widget.
extension BrandPaletteOf on BuildContext {
  /// The app's colours. Throws when the theme was not made by `kernelTheme`.
  BrandPalette get palette {
    final palette = Theme.of(this).extension<BrandPalette>();
    if (palette == null) {
      throw FlutterError('No BrandPalette in this theme. Build the app theme with kernelTheme(palette).');
    }
    return palette;
  }
}
