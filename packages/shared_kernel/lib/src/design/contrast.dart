import 'dart:math' as math;

const double _bodyMinimum = 4.5;
const double _largeMinimum = 3;

/// How far apart two opaque colours are, from 1 (the same) to 21 (black on white), by WCAG 2.2.
///
/// Colours are 0xAARRGGBB; the alpha is ignored.
double contrastRatio(int first, int second) {
  final a = _luminance(first);
  final b = _luminance(second);
  return (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05);
}

/// Whether text of [ink] on [background] can be read (WCAG AA): 4.5 to 1, or 3 to 1 when [isLarge].
bool hasReadableContrast(int ink, int background, {bool isLarge = false}) =>
    contrastRatio(ink, background) >= (isLarge ? _largeMinimum : _bodyMinimum);

double _luminance(int color) => 0.2126 * _linear(color >> 16) + 0.7152 * _linear(color >> 8) + 0.0722 * _linear(color);

double _linear(int channel) {
  final value = (channel & 0xFF) / 255;
  return value <= 0.04045 ? value / 12.92 : math.pow((value + 0.055) / 1.055, 2.4).toDouble();
}
