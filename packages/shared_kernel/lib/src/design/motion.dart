// GENERATED from spec/kernel.json by tool/generate.mjs. Do not edit: change the spec.

/// How long things move.
abstract final class Motion {
  /// 100 ms.
  static const Duration instant = Duration(milliseconds: 100);

  /// 150 ms.
  static const Duration quick = Duration(milliseconds: 150);

  /// 250 ms.
  static const Duration standard = Duration(milliseconds: 250);

  /// 400 ms.
  static const Duration slow = Duration(milliseconds: 400);

  /// 4000 ms.
  static const Duration toast = Duration(milliseconds: 4000);
}
