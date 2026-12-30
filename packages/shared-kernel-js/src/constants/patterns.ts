// GENERATED from spec/kernel.json by tool/generate.mjs. Do not edit: change the spec.

/**
 * Regular expressions more than one app needs. None carries the `g` flag, so none keeps state.
 */
export const Patterns = {
  email: /^[^@\s]+@[^@\s]+\.[^@\s]+$/,
  digitsOnly: /^\d+$/,
  hasUppercase: /[A-Z]/,
  hasDigit: /[0-9]/,
  hexColor: /^#([0-9a-fA-F]{3}|[0-9a-fA-F]{6}|[0-9a-fA-F]{8})$/,
  httpUrl: /^https?:\/\//,
  uuid: /^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$/,
} as const;
