/// The Flutter half of `shared_kernel`: [BrandPalette], [kernelTheme], [PreferencesStore] and [DeveloperLogger].
///
/// It exports `shared_kernel` too, so an app needs one import.
library;

export 'package:shared_kernel/shared_kernel.dart';

export 'src/adapters/developer_logger.dart' show DeveloperLogger;
export 'src/adapters/preferences_store.dart' show PreferencesStore;
export 'src/theme/brand_palette.dart' show BrandPalette, BrandPaletteOf;
export 'src/theme/kernel_theme.dart' show kernelTheme;
