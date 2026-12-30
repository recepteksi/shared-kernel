// GENERATED from spec/kernel.json by tool/generate.mjs. Do not edit: change the spec.

/// Regular expressions more than one app needs.
abstract final class Patterns {
  /// `^[^@\s]+@[^@\s]+\.[^@\s]+$`
  static final RegExp email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  /// `^\d+$`
  static final RegExp digitsOnly = RegExp(r'^\d+$');

  /// `[A-Z]`
  static final RegExp hasUppercase = RegExp(r'[A-Z]');

  /// `[0-9]`
  static final RegExp hasDigit = RegExp(r'[0-9]');

  /// `[^A-Za-z0-9]`
  static final RegExp hasSymbol = RegExp(r'[^A-Za-z0-9]');

  /// `^#([0-9a-fA-F]{3}|[0-9a-fA-F]{6}|[0-9a-fA-F]{8})$`
  static final RegExp hexColor = RegExp(r'^#([0-9a-fA-F]{3}|[0-9a-fA-F]{6}|[0-9a-fA-F]{8})$');

  /// `^#[0-9a-fA-F]{6}$`
  static final RegExp opaqueHexColor = RegExp(r'^#[0-9a-fA-F]{6}$');

  /// `^[0-9a-fA-F]{64}$`
  static final RegExp sha256Hex = RegExp(r'^[0-9a-fA-F]{64}$');

  /// `^https?://`
  static final RegExp httpUrl = RegExp(r'^https?://', caseSensitive: false);

  /// `^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$`
  static final RegExp uuid = RegExp(r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$');
}
