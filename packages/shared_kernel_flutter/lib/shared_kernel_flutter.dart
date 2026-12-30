/// The Flutter half of `shared_kernel`: [BrandPalette], [kernelTheme], [PreferencesStore],
/// [SystemSecureStore] and [DeveloperLogger].
///
/// It exports `shared_kernel` too, so an app needs one import.
library;

export 'package:shared_kernel/shared_kernel.dart';

export 'src/adapters/developer_logger.dart' show DeveloperLogger;
export 'src/adapters/preferences_store.dart' show PreferencesStore;
export 'src/adapters/system_secure_store.dart' show SystemSecureStore;
export 'src/theme/brand_palette.dart' show BrandPalette;
export 'src/theme/brand_palette_of.dart' show BrandPaletteOf;
export 'src/theme/kernel_theme.dart' show kernelTheme;
