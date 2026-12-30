#!/usr/bin/env node
// Writes the constants of both languages from spec/kernel.json.
//   node tool/generate.mjs           write
//   node tool/generate.mjs --check   fail when a generated file is not what the spec says
import { execFileSync } from 'node:child_process';
import { readFileSync, writeFileSync, existsSync, mkdirSync, mkdtempSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const spec = JSON.parse(readFileSync(join(root, 'spec/kernel.json'), 'utf8'));
const HEAD = '// GENERATED from spec/kernel.json by tool/generate.mjs. Do not edit: change the spec.\n';

const dartString = (text) => {
  const body = text.replace(/\\/g, '\\\\').replace(/\n/g, '\\n').replace(/\t/g, '\\t').replace(/\$/g, '\\$').replace(/\u00a0/g, '\\u00A0');
  return body.includes("'") ? `"${body.replace(/"/g, '\\"')}"` : `'${body}'`;
};
const tsString = (text) => {
  const body = text.replace(/\\/g, '\\\\').replace(/\n/g, '\\n').replace(/\t/g, '\\t').replace(/\u00a0/g, '\\u00A0');
  return body.includes("'") ? `"${body}"` : `'${body}'`;
};
const dartDouble = (n) => (Number.isInteger(n) ? `${n}` : String(n));
/** pub.dev counts undocumented members, and an editor shows this on hover. */
const doc = (text) => `  /// ${text}\n`;
const words = (name) => name.replace(/[A-Z]/g, (letter) => ` ${letter.toLowerCase()}`);
const shown = (text, name) => (text.trim() === '' ? `A ${words(name)}` : `\`${text}\``);
const lines = (entries, fn) => Object.entries(entries).map(([k, v]) => fn(k, v)).join('\n');

const dartClass = (name, doc, body) => `${doc.map((l) => `/// ${l}`.trimEnd()).join('\n')}\nabstract final class ${name} {\n${body}\n}\n`;
const tsObject = (name, doc, body) => `/**\n * ${doc.join('\n * ')}\n */\nexport const ${name} = {\n${body}\n} as const;\n`;

/** A pattern is its source, or `{ source, ignoreCase }`. */
const sourceOf = (pattern) => pattern.source ?? pattern;

const DOC = {
  Radix: ['The base a number is written in.'],
  UrlSchemes: ['What an address starts with.'],
  Chars: ['Characters and separators, named once.'],
  Numbers: ['Small numbers whose meaning is only their value.'],
  TimeUnits: ['How many of one unit of time fit in another.'],
  Spacing: ['Gaps and padding, named by their size so no two apps mean different numbers by "xs".'],
  Radii: ['Corner radii, named by their size.'],
  TextSizes: ['Text sizes, named by their size. Below 12 only for badges and chart axes.'],
  Opacities: ['Opacities by what they are for.'],
  Breakpoints: ['Window widths at which a layout may change (the Material 3 window size classes).'],
  NeutralColors: ['The colours every brand shares, as 0xAARRGGBB. An app adds its own brand colours.'],
};

const dart = {
  'constants/chars.dart': dartClass('Chars', DOC.Chars, lines(spec.chars, (k, v) => `${doc(`${v === '' ? 'No text at all' : shown(v, k)}.`)}  static const String ${k} = ${dartString(v)};\n`)),
  'constants/numbers.dart': dartClass('Numbers', DOC.Numbers, lines(spec.numbers, (k, v) => `${doc(`${v}.`)}  static const ${Number.isInteger(v) ? 'int' : 'double'} ${k} = ${v};\n`)),
  'constants/time_units.dart': dartClass('TimeUnits', DOC.TimeUnits, lines(spec.time, (k, v) => `${doc(`${v}.`)}  static const int ${k} = ${v};\n`)),
  'constants/radix.dart': dartClass('Radix', DOC.Radix, lines(spec.radix, (k, v) => `${doc(`${v}.`)}  static const int ${k} = ${v};\n`)),
  'constants/url_schemes.dart': dartClass('UrlSchemes', DOC.UrlSchemes, lines(spec.urlSchemes, (k, v) => `${doc(`\`${v}\``)}  static const String ${k} = '${v}';\n`)),
  'constants/patterns.dart': dartClass('Patterns', ['Regular expressions more than one app needs.'], lines(spec.patterns, (k, v) => `${doc(`\`${sourceOf(v)}\``)}  static final RegExp ${k} = RegExp(r'${sourceOf(v)}'${v.ignoreCase ? ', caseSensitive: false' : ''});\n`)),
  'failure/failure_kind.dart': `/// What went wrong, in the few ways a screen can answer it.\n///\n/// Switch over it: a new kind is then a compile error wherever words are chosen.\nenum FailureKind {\n${lines(spec.failureKinds, (k, v) => `  /// ${v}\n  ${k},\n`)}}\n`,
  'failure/failure_codes.dart': `import 'package:shared_kernel/src/failure/failure_code.dart';\nimport 'package:shared_kernel/src/failure/failure_kind.dart';\n\n${dartClass('FailureCodes', ['The failure codes every app and server shares.', '', 'An app adds only what is its own, as a [FailureCode], in one file.'], `${lines(spec.failureCodes, (k, v) => `${doc(`\`${v.value}\`${v.status ? `, HTTP ${v.status}` : ''}.`)}  static const FailureCode ${k} = FailureCode('${v.value}', FailureKind.${v.kind}${v.status ? `, httpStatus: ${v.status}` : ''});\n`)}\n\n  /// The shared code a server or a file calls [value]; null when it is none of them.\n  static FailureCode? named(String? value) => _byValue[value];\n\n  static final Map<String, FailureCode> _byValue = {for (final code in values) code.value: code};\n\n  /// Every shared code.\n  static const List<FailureCode> values = <FailureCode>[\n${Object.keys(spec.failureCodes).map((k) => `    ${k},`).join('\n')}\n  ];`)}`,
  'design/spacing.dart': dartClass('Spacing', DOC.Spacing, spec.spacing.map((n) => `${doc(`${n}.`)}  static const double s${n} = ${n};\n`).join('\n')),
  'design/radii.dart': dartClass('Radii', DOC.Radii, `${spec.radii.map((n) => `${doc(`${n}.`)}  static const double r${n} = ${n};\n`).join('\n')}\n\n  /// Fully round, whatever the height.\n  static const double round = 9999;`),
  'design/text_sizes.dart': dartClass('TextSizes', DOC.TextSizes, spec.textSizes.map((n) => `${doc(`${n}.`)}  static const double t${n} = ${n};\n`).join('\n')),
  'design/opacities.dart': dartClass('Opacities', DOC.Opacities, lines(spec.opacities, (k, v) => `${doc(`${v}.`)}  static const double ${k} = ${dartDouble(v)};\n`)),
  'design/motion.dart': dartClass('Motion', ['How long things move.'], lines(spec.motion, (k, v) => `${doc(`${v} ms.`)}  static const Duration ${k} = Duration(milliseconds: ${v});\n`)),
  'design/breakpoints.dart': dartClass('Breakpoints', DOC.Breakpoints, `${lines(spec.breakpoints, (k, v) => `${doc(`From ${v} wide.`)}  static const double ${k} = ${v};\n`)}\n\n  /// The smallest thing a finger should have to hit.\n  static const double touchTarget = ${spec.touchTarget};`),
  'design/neutral_colors.dart': dartClass('NeutralColors', DOC.NeutralColors, lines(spec.neutralColors, (k, v) => `${doc(`0x${v}.`)}  static const int ${k} = 0x${v};\n`)),
};

const ts = {
  'constants/chars.ts': tsObject('Chars', DOC.Chars, lines(spec.chars, (k, v) => `  ${k}: ${tsString(v)} as string,`)),
  'constants/numbers.ts': tsObject('Numbers', DOC.Numbers, lines(spec.numbers, (k, v) => `  ${k}: ${v} as number,`)),
  'constants/time-units.ts': tsObject('TimeUnits', DOC.TimeUnits, lines(spec.time, (k, v) => `  ${k}: ${v},`)),
  'constants/radix.ts': tsObject('Radix', DOC.Radix, lines(spec.radix, (k, v) => `  ${k}: ${v},`)),
  'constants/url-schemes.ts': tsObject('UrlSchemes', DOC.UrlSchemes, lines(spec.urlSchemes, (k, v) => `  ${k}: '${v}' as string,`)),
  'constants/patterns.ts': tsObject('Patterns', ['Regular expressions more than one app needs. None carries the `g` flag, so none keeps state.'], lines(spec.patterns, (k, v) => `  ${k}: /${sourceOf(v).replace(/\//g, '\\/')}/${v.ignoreCase ? 'i' : ''},`)),
  'failure/failure-kind.ts': `/**\n * What went wrong, in the few ways a screen can answer it.\n * Switch over it exhaustively: a new kind is then a type error wherever words are chosen.\n */\nexport const FailureKind = {\n${lines(spec.failureKinds, (k, v) => `  /** ${v} */\n  ${k}: '${k}',`)}\n} as const;\n\nexport type FailureKind = (typeof FailureKind)[keyof typeof FailureKind];\n`,
  'failure/failure-codes.ts': `import { failureCode } from './failure-code.js';\nimport { FailureKind } from './failure-kind.js';\n\n${tsObject('FailureCodes', ['The failure codes every app and server shares.', 'An app adds only what is its own, with `failureCode`, in one file.'], lines(spec.failureCodes, (k, v) => `  ${k}: failureCode('${v.value}', FailureKind.${v.kind}${v.status ? `, ${v.status}` : ''}),`))}`,
  'design/spacing.ts': tsObject('Spacing', DOC.Spacing, spec.spacing.map((n) => `  s${n}: ${n},`).join('\n')),
  'design/radii.ts': tsObject('Radii', DOC.Radii, `${spec.radii.map((n) => `  r${n}: ${n},`).join('\n')}\n  /** Fully round, whatever the height. */\n  round: 9999,`),
  'design/text-sizes.ts': tsObject('TextSizes', DOC.TextSizes, spec.textSizes.map((n) => `  t${n}: ${n},`).join('\n')),
  'design/opacities.ts': tsObject('Opacities', DOC.Opacities, lines(spec.opacities, (k, v) => `  ${k}: ${v},`)),
  'design/motion.ts': tsObject('Motion', ['How long things move, in milliseconds.'], lines(spec.motion, (k, v) => `  ${k}: ${v},`)),
  'design/breakpoints.ts': tsObject('Breakpoints', DOC.Breakpoints, `${lines(spec.breakpoints, (k, v) => `  ${k}: ${v},`)}\n  /** The smallest thing a finger should have to hit. */\n  touchTarget: ${spec.touchTarget},`),
  'design/neutral-colors.ts': tsObject('NeutralColors', ['The colours every brand shares, as CSS hex. An app adds its own brand colours.'], lines(spec.neutralColors, (k, v) => `  ${k}: '#${v.slice(2)}${v.slice(0, 2) === 'FF' ? '' : v.slice(0, 2)}',`)),
};

// The lint rules read the same lists, so they never disagree with the library.
// '0' is data (a count, an offset, a stored flag) far more often than a character to pad with, so it is not refused.
const charsForLint = Object.fromEntries(Object.entries(spec.chars).filter(([k]) => k !== 'zeroDigit').map(([k, v]) => [v, k]));
const codesForLint = Object.fromEntries(Object.entries(spec.failureCodes).map(([k, v]) => [v.value, k]));
const kernelTypes = ['Chars', 'Numbers', 'TimeUnits', 'Patterns', 'Radix', 'UrlSchemes', 'Result', 'Failure', 'FailureKind', 'FailureCode', 'FailureCodes', 'Entity', 'ValueObject', 'Validator', 'ReadModel', 'UseCase', 'Guard', 'Repository', 'Service', 'Mapper', 'RequestMapper', 'KeyValueStore', 'SecureStore', 'Logger', 'Clock', 'Spacing', 'Radii', 'TextSizes', 'Opacities', 'Motion', 'Breakpoints', 'NeutralColors', 'PropsEquality', 'ServerMessage', 'JsonFields', 'LogLevel', 'InMemoryKeyValueStore'];
// The names the same things had before the kernel: a second copy under an old name is still a second copy.
const oldNames = { BaseEntity: 'Entity', BaseValueObject: 'ValueObject', BaseValueValidator: 'Validator', BaseReadModel: 'ReadModel', BaseRepository: 'Repository', BaseService: 'Service', BaseGuard: 'Guard', BaseUseCase: 'UseCase', BaseMapper: 'Mapper', BaseStorage: 'KeyValueStore', KeyValueStoreInterface: 'KeyValueStore', CharConstants: 'Chars', ValueConstants: 'Numbers', TimeConstants: 'TimeUnits', RegexConstants: 'Patterns', RadixConstants: 'Radix', UrlConstants: 'UrlSchemes', SecureKeyValueStoreInterface: 'SecureStore', FailureMessageKey: 'FailureCodes', AppSpacing: 'Spacing' };
const known = { ...Object.fromEntries(kernelTypes.map((n) => [n, n])), ...oldNames };

const files = [
  ...Object.entries(dart).map(([p, t]) => [`packages/shared_kernel/lib/src/${p}`, HEAD + '\n' + t]),
  ...Object.entries(ts).map(([p, t]) => [`packages/shared-kernel-js/src/${p}`, HEAD + '\n' + t]),
  ['packages/shared_kernel_lints/lib/src/kernel_names.dart', `${HEAD}\n/// What each reserved character is called in \`Chars\`.\nconst Map<String, String> charNames = <String, String>{\n${lines(charsForLint, (k, v) => `  ${dartString(k)}: '${v}',`)}\n};\n\n/// What each shared failure code is called in \`FailureCodes\`.\nconst Map<String, String> failureCodeNames = <String, String>{\n${lines(codesForLint, (k, v) => `  '${k}': '${v}',`)}\n};\n\n/// Names an app may not declare again, and what the kernel calls each.\nconst Map<String, String> kernelTypeNames = <String, String>{\n${lines(known, (k, v) => `  '${k}': '${v}',`)}\n};\n`],
  ['packages/eslint-plugin-shared-kernel/lib/kernel-names.js', `${HEAD}\n/** What each reserved character is called in \`Chars\`. */\nexport const charNames = new Map([\n${lines(charsForLint, (k, v) => `  [${tsString(k)}, '${v}'],`)}\n]);\n\n/** What each shared failure code is called in \`FailureCodes\`. */\nexport const failureCodeNames = new Map([\n${lines(codesForLint, (k, v) => `  ['${k}', '${v}'],`)}\n]);\n\n/** Names an app may not declare again, and what the kernel calls each. */\nexport const kernelTypeNames = new Map([\n${lines(known, (k, v) => `  ['${k}', '${v}'],`)}\n]);\n`],
];

// Dart files are compared and written the way `dart format` leaves them, or the two gates would disagree.
const scratch = mkdtempSync(join(tmpdir(), 'shared-kernel-'));
files.forEach(([path, text], i) => path.endsWith('.dart') && writeFileSync(join(scratch, `${i}.dart`), text));
execFileSync('dart', ['format', '--language-version=3.8', '--line-length=120', scratch], { stdio: 'ignore' });
files.forEach((file, i) => {
  if (file[0].endsWith('.dart')) file[1] = readFileSync(join(scratch, `${i}.dart`), 'utf8');
});
rmSync(scratch, { recursive: true });

const isCheck = process.argv.includes('--check');
const stale = [];
for (const [path, text] of files) {
  const full = join(root, path);
  if (isCheck) {
    if (!existsSync(full) || readFileSync(full, 'utf8') !== text) stale.push(path);
    continue;
  }
  mkdirSync(dirname(full), { recursive: true });
  writeFileSync(full, text);
}
if (stale.length > 0) {
  console.error(`Not what spec/kernel.json says. Run: node tool/generate.mjs\n  ${stale.join('\n  ')}`);
  process.exit(1);
}
console.log(isCheck ? `generated files match the spec (${files.length})` : `wrote ${files.length} files`);
