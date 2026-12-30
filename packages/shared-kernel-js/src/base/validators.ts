import { Patterns } from '../constants/patterns.js';
import { Failure } from '../failure/failure.js';
import type { FailureCode } from '../failure/failure-code.js';
import { FailureCodes } from '../failure/failure-codes.js';
import type { Validator } from './validator.js';

interface Blame {
  /** The failure reported instead of the usual one. */
  readonly code?: FailureCode;
  /** The input to blame. */
  readonly field?: string;
}

const refuse = (usual: FailureCode, blame: Blame, params?: Readonly<Record<string, number>>): Failure =>
  new Failure(blame.code ?? usual, {
    ...(blame.field === undefined ? {} : { field: blame.field }),
    ...(params === undefined ? {} : { params }),
  });

/** Something besides whitespace. */
export const notBlank =
  (blame: Blame = {}): Validator<string> =>
  (value) =>
    value.trim() === '' ? refuse(FailureCodes.required, blame) : null;

/** At least one item. */
export const notEmptyList =
  (blame: Blame = {}): Validator<readonly unknown[]> =>
  (value) =>
    value.length === 0 ? refuse(FailureCodes.required, blame) : null;

/** A length from `min` to `max`, counted in characters rather than UTF-16 halves. */
export const lengthBetween =
  (min: number, max: number = Number.POSITIVE_INFINITY, blame: Pick<Blame, 'field'> = {}): Validator<string> =>
  (value) => {
    const { length } = [...value];
    if (length < min) return refuse(FailureCodes.tooShort, blame, { min });
    return length > max ? refuse(FailureCodes.tooLong, blame, { max }) : null;
  };

/** A number from `min` to `max`. */
export const withinRange =
  (min: number, max: number, blame: Blame = {}): Validator<number> =>
  (value) =>
    value >= min && value <= max ? null : refuse(FailureCodes.outOfRange, blame, { min, max });

/** One of `allowed`. */
export const containedIn =
  <T>(allowed: readonly T[], blame: Blame = {}): Validator<T> =>
  (value) =>
    allowed.includes(value) ? null : refuse(FailureCodes.outOfRange, blame);

/** A text `pattern` is found in. A `g` or `y` flag is ignored, because either makes the answer change between calls. */
export const matchesPattern = (pattern: RegExp, blame: Blame = {}): Validator<string> => {
  const stateless = new RegExp(pattern.source, pattern.flags.replace(/[gy]/g, ''));
  return (value) => (stateless.test(value) ? null : refuse(FailureCodes.invalidFormat, blame));
};

/** Something shaped like an email address. Loose on purpose: only the server knows whether it exists. */
export const emailShape = (blame: Blame = {}): Validator<string> =>
  matchesPattern(Patterns.email, { ...blame, code: blame.code ?? FailureCodes.invalidEmail });
