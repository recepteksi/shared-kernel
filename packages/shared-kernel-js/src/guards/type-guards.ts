/** An object with string keys: not `null`, not a list. */
export const isRecord = (value: unknown): value is Record<string, unknown> =>
  typeof value === 'object' && value !== null && !Array.isArray(value);

export const isString = (value: unknown): value is string => typeof value === 'string';

export const isBoolean = (value: unknown): value is boolean => typeof value === 'boolean';

/** A number that is neither `NaN` nor infinite. */
export const isFiniteNumber = (value: unknown): value is number => Number.isFinite(value);

export const isList = (value: unknown): value is readonly unknown[] => Array.isArray(value);

export const isNonEmptyString = (value: unknown): value is string => isString(value) && value.length > 0;

/** Nothing but whitespace. */
export const isBlank = (value: string): boolean => value.trim() === '';

export const hasKey = <K extends string>(value: unknown, key: K): value is Record<K, unknown> =>
  isRecord(value) && Object.hasOwn(value, key);
