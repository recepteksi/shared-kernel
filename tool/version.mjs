#!/usr/bin/env node
// One version per package: a package is released when it changed, or when one it needs moved out of its range.
//   node tool/version.mjs                        check that every version is written the same everywhere; print them
//   node tool/version.mjs --list                 the same as "registry package version", a package after those it needs
//   node tool/version.mjs shared_kernel          print one
//   node tool/version.mjs shared_kernel 0.2.0    set one
import { readFileSync, writeFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const SEMVER = /^\d+\.\d+\.\d+$/;
const PUBSPEC = /^version: (.+)$/m;
const PACKAGE_JSON = /^ {2}"version": "(.+)",$/m;

/**
 * A package after those it needs. `places` are where its version is written, as the file and the pattern whose first group
 * is the version. `needs` are packages of this repository it depends on, with the pattern that finds the lowest version.
 */
export const PACKAGES = {
  shared_kernel: { registry: 'dart', places: [['pubspec.yaml', PUBSPEC]], needs: {} },
  shared_kernel_flutter: { registry: 'dart', places: [['pubspec.yaml', PUBSPEC]], needs: { shared_kernel: ['pubspec.yaml', /^ {2}shared_kernel: \^(.+)$/m] } },
  shared_kernel_lints: { registry: 'dart', places: [['pubspec.yaml', PUBSPEC]], needs: {} },
  'shared-kernel-js': { registry: 'npm', places: [['package.json', PACKAGE_JSON]], needs: {} },
  'eslint-plugin-shared-kernel': { registry: 'npm', places: [['package.json', PACKAGE_JSON], ['index.js', /version: '(.+)' \}/]], needs: {} },
};

const pathOf = (name, file) => join(root, 'packages', name, file);
const read = (name, file) => readFileSync(pathOf(name, file), 'utf8');
const find = (name, [file, pattern]) => pattern.exec(read(name, file))?.[1];
export const versionOf = (name) => find(name, PACKAGES[name].places[0]);

const partsOf = (version) => version.split('.').map(Number);
/** Whether `^lowest` takes `version`: the same major (the same minor while it is 0), and not older. */
export const isInRange = (lowest, version) => {
  const [low, at] = [partsOf(lowest), partsOf(version)];
  const fixed = low[0] === 0 ? 2 : 1;
  if (low.slice(0, fixed).some((part, i) => part !== at[i])) return false;
  const first = low.findIndex((part, i) => part !== at[i]);
  return first === -1 || at[first] > low[first];
};

const problemsOf = (name) => {
  const { places, needs } = PACKAGES[name];
  const version = versionOf(name);
  return [
    ...places.filter((place) => find(name, place) !== version).map(([file]) => `packages/${name}/${file} does not say ${version}`),
    ...(read(name, 'CHANGELOG.md').includes(`\n## ${version}\n`) ? [] : [`packages/${name}/CHANGELOG.md has no "## ${version}"`]),
    ...Object.entries(needs)
      .filter(([needed, place]) => !isInRange(find(name, place), versionOf(needed)))
      .map(([needed, place]) => `${name} takes ${needed} ^${find(name, place)}, not ${versionOf(needed)}: raise that, and ${name}'s own version`),
  ];
};

const main = ([name, wanted]) => {
  if (name === '--list') {
    for (const [each, { registry }] of Object.entries(PACKAGES)) console.log(registry, each, versionOf(each));
    return;
  }
  if (name !== undefined && PACKAGES[name] === undefined) throw new Error(`One of ${Object.keys(PACKAGES).join(', ')}, not ${name}`);
  if (wanted !== undefined) {
    if (!SEMVER.test(wanted)) throw new Error(`Not a version: ${wanted}`);
    for (const [file, pattern] of PACKAGES[name].places) {
      writeFileSync(pathOf(name, file), read(name, file).replace(pattern, (whole, version) => whole.replace(version, wanted)));
    }
    console.log(`${name} is ${wanted}. Now add "## ${wanted}" to its changelog.`);
    return;
  }
  if (name !== undefined) {
    console.log(versionOf(name));
    return;
  }
  const names = Object.keys(PACKAGES);
  const problems = names.flatMap(problemsOf);
  if (problems.length > 0) {
    console.error(problems.join('\n'));
    process.exit(1);
  }
  console.log(names.map((each) => `${each} ${versionOf(each)}`).join('\n'));
};

if (process.argv[1] !== undefined && import.meta.url === pathToFileURL(process.argv[1]).href) main(process.argv.slice(2));
