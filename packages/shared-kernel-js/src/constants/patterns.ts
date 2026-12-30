// GENERATED from spec/kernel.json by tool/generate.mjs. Do not edit: change the spec.

/**
 * Regular expressions more than one app needs. None carries the `g` flag, so none keeps state.
 */
export const Patterns = {
  email: /^[^@\s]+@[^@\s]+\.[^@\s]+$/,
  digitsOnly: /^\d+$/,
  hasUppercase: /[A-Z]/,
  hasDigit: /[0-9]/,
  hasSymbol: /[^A-Za-z0-9]/,
  hexColor: /^#([0-9a-fA-F]{3}|[0-9a-fA-F]{6}|[0-9a-fA-F]{8})$/,
  opaqueHexColor: /^#[0-9a-fA-F]{6}$/,
  sha256Hex: /^[0-9a-fA-F]{64}$/,
  httpUrl: /^https?:\/\//i,
  uuid: /^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$/,
} as const;
