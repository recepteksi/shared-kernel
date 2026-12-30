import 'package:material_ui/material_ui.dart';
import 'package:shared_kernel_flutter/src/theme/brand_palette.dart';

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
