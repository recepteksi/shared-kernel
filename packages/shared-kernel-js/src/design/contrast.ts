const BODY_MINIMUM = 4.5;
const LARGE_MINIMUM = 3;
const HEX = /^#(?:[0-9a-f]{3}|[0-9a-f]{6}|[0-9a-f]{8})$/i;

/** How far apart two opaque colours are, from 1 (the same) to 21 (black on white), by WCAG 2.2. Alpha is ignored. */
export const contrastRatio = (first: string, second: string): number => {
  const a = luminance(first);
  const b = luminance(second);
  return (Math.max(a, b) + 0.05) / (Math.min(a, b) + 0.05);
};

/** Whether text of `ink` on `background` can be read (WCAG AA): 4.5 to 1, or 3 to 1 for large text. */
export const hasReadableContrast = (ink: string, background: string, isLarge = false): boolean =>
  contrastRatio(ink, background) >= (isLarge ? LARGE_MINIMUM : BODY_MINIMUM);

const luminance = (color: string): number => {
  if (!HEX.test(color)) throw new RangeError(`Not a hex colour: ${color}`);
  const digits = color.length === 4 ? [...color.slice(1)].map((digit) => digit + digit).join('') : color.slice(1);
  const channel = (from: number): number => linear(Number.parseInt(digits.slice(from, from + 2), 16) / 255);
  return 0.2126 * channel(0) + 0.7152 * channel(2) + 0.0722 * channel(4);
};

const linear = (value: number): number => (value <= 0.04045 ? value / 12.92 : ((value + 0.055) / 1.055) ** 2.4);
