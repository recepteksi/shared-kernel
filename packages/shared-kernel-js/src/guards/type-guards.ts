/** An object with string keys: not `null`, not a list. */
export const isRecord = (value: unknown): value is Record<string, unknown> =>
  typeof value === 'object' && value !== null && !Array.isArray(value);

export const isString = (value: unknown): value is string => typeof value === 'string';

export const isBoolean = (value: unknown): value is boolean => typeof value === 'boolean';

/** A number that is neither `NaN` nor infinite. */
export const isFiniteNumber = (value: unknown): value is number => Number.isFinite(value);

/** A list; of what, only when the caller knew already. */
export function isList<T>(value: readonly T[] | null | undefined): value is readonly T[];
export function isList(value: unknown): value is readonly unknown[];
export function isList(value: unknown): value is readonly unknown[] {
  return Array.isArray(value);
}

export const isNonEmptyString = (value: unknown): value is string => isString(value) && value.length > 0;

/** Nothing but whitespace. */
export const isBlank = (value: string): boolean => value.trim() === '';

export const hasKey = <K extends string>(value: unknown, key: K): value is Record<K, unknown> =>
  // `Object.hasOwn` is missing before Safari 15.4 and Chrome 93.
  isRecord(value) && Object.prototype.hasOwnProperty.call(value, key);
