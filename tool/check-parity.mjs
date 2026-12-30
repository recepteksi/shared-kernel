#!/usr/bin/env node
// Dart and TypeScript offer the same things. A name on one side only has to be listed here, with why.
import { readFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const namesIn = (path, pattern) =>
  new Set([...readFileSync(join(root, path), 'utf8').matchAll(pattern)].flatMap((match) => match[1].split(',').map((name) => name.trim()).filter(Boolean)));

const dart = namesIn('packages/shared_kernel/lib/shared_kernel.dart', /show ([^;]+);/g);
const js = namesIn('packages/shared-kernel-js/src/index.ts', /export (?:type )?\{ ([^}]+) \}/g);

/** TypeScript writes a validator as a function, so only the first letter differs. */
const sameName = (name) => name[0].toUpperCase() + name.slice(1);
const ONLY_DART = new Map([['PropsEquality', 'JavaScript compares with equals(), never by itself'], ['ServerMessage', 'TypeScript follows with its next version'], ['Err', '`Fail` in TypeScript, beside the `fail` that makes one'], ['JsonFields', 'TypeScript narrows unknown JSON with the type guards']]);
const ONLY_JS = new Map([
  ...['fail', 'ok', 'isOk', 'isFail', 'foldResult', 'getOrElse', 'mapResult', 'flatMapResult', 'mapFailure'].map((name) => [name, 'a method of Result in Dart']),
  ...['hasKey', 'isBlank', 'isBoolean', 'isFiniteNumber', 'isList', 'isNonEmptyString', 'isRecord', 'isString'].map((name) => [name, 'Dart has types at run time']),
  ['failureCode', 'the FailureCode constructor in Dart'],
  ['Fail', '`Err` in Dart'],
  ['EncryptedStore', 'Dart has no cipher without a dependency'],
  ...['SystemSecureStore', 'SecretBackend'].map((name) => [name, 'in shared_kernel_secure_storage, which brings native code']),
  ...['readFailed', 'writeFailed'].map((name) => [name, 'an adapter writes the one line itself in Dart']),
  ...['WebStorageStore', 'WebStorageLike'].map((name) => [name, 'PreferencesStore covers the web in shared_kernel_flutter']),
  ['FailureDetails', 'named parameters in Dart'],
  ['LogDetails', 'named parameters in Dart'],
]);

const has = (names, name) => names.has(name) || [...names].some((other) => sameName(other) === sameName(name));
const problems = [
  ...[...dart].filter((name) => !ONLY_DART.has(name) && !has(js, name)).map((name) => `${name} is in Dart only`),
  ...[...js].filter((name) => !ONLY_JS.has(name) && !has(dart, name)).map((name) => `${name} is in TypeScript only`),
];
if (problems.length > 0) {
  console.error(`${problems.join('\n')}\nAdd it to the other language, or say why not in tool/check-parity.mjs.`);
  process.exit(1);
}
console.log(`the two languages offer the same ${dart.size - ONLY_DART.size} things`);
