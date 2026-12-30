#!/usr/bin/env node
// One version for every package.
//   node tool/version.mjs            check that all of them, and their changelogs, agree; print it
//   node tool/version.mjs 0.2.0      set it everywhere
import { readFileSync, writeFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const DART = ['shared_kernel', 'shared_kernel_flutter', 'shared_kernel_lints', 'shared_kernel_secure_storage'];
const JS = ['shared-kernel-js', 'eslint-plugin-shared-kernel'];
const SEMVER = /^\d+\.\d+\.\d+$/;

/** Every place the version is written: the file, and the pattern whose first group is the version. */
const places = [
  ...DART.map((name) => [`packages/${name}/pubspec.yaml`, /^version: (.+)$/m]),
  ['packages/shared_kernel_flutter/pubspec.yaml', /^ {2}shared_kernel: \^(.+)$/m],
  ['packages/shared_kernel_secure_storage/pubspec.yaml', /^ {2}shared_kernel: \^(.+)$/m],
  ...JS.map((name) => [`packages/${name}/package.json`, /^ {2}"version": "(.+)",$/m]),
  ['packages/eslint-plugin-shared-kernel/index.js', /version: '(.+)' \}/],
];
const read = (path) => readFileSync(join(root, path), 'utf8');

const wanted = process.argv[2];
if (wanted !== undefined) {
  if (!SEMVER.test(wanted)) throw new Error(`Not a version: ${wanted}`);
  for (const [path, pattern] of places) {
    writeFileSync(join(root, path), read(path).replace(pattern, (whole, version) => whole.replace(version, wanted)));
  }
  console.log(`${wanted} everywhere. Now add "## ${wanted}" to each CHANGELOG.md.`);
  process.exit(0);
}

const found = places.map(([path, pattern]) => [path, pattern.exec(read(path))?.[1]]);
const version = found[0][1];
const problems = found.filter(([, other]) => other !== version).map(([path, other]) => `${path} says ${other}, not ${version}`);
for (const name of [...DART, ...JS]) {
  if (!read(`packages/${name}/CHANGELOG.md`).includes(`\n## ${version}\n`)) problems.push(`packages/${name}/CHANGELOG.md has no "## ${version}"`);
}
if (problems.length > 0) {
  console.error(problems.join('\n'));
  process.exit(1);
}
console.log(version);
