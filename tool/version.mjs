#!/usr/bin/env node
// One version per language: a change to Dart releases only the Dart packages, and the other way round.
//   node tool/version.mjs                check that each language agrees with itself; print both
//   node tool/version.mjs dart           print one
//   node tool/version.mjs dart 0.2.0     set it in every Dart package
import { readFileSync, writeFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const SEMVER = /^\d+\.\d+\.\d+$/;
const kernelIn = (name) => [`packages/${name}/pubspec.yaml`, /^ {2}shared_kernel: \^(.+)$/m];

export const LANGUAGES = {
  dart: {
    packages: ['shared_kernel', 'shared_kernel_flutter', 'shared_kernel_lints', 'shared_kernel_secure_storage'],
    manifest: (name) => [`packages/${name}/pubspec.yaml`, /^version: (.+)$/m],
    also: [kernelIn('shared_kernel_flutter'), kernelIn('shared_kernel_secure_storage')],
  },
  js: {
    packages: ['shared-kernel-js', 'eslint-plugin-shared-kernel'],
    manifest: (name) => [`packages/${name}/package.json`, /^ {2}"version": "(.+)",$/m],
    also: [['packages/eslint-plugin-shared-kernel/index.js', /version: '(.+)' \}/]],
  },
};

const read = (path) => readFileSync(join(root, path), 'utf8');
/** Every place a language's version is written: the file, and the pattern whose first group is the version. */
const placesOf = ({ packages, manifest, also }) => [...packages.map(manifest), ...also];
export const versionOf = (language) => {
  const [path, pattern] = placesOf(LANGUAGES[language])[0];
  return pattern.exec(read(path))[1];
};

const problemsOf = (language) => {
  const version = versionOf(language);
  const elsewhere = placesOf(LANGUAGES[language])
    .map(([path, pattern]) => [path, pattern.exec(read(path))?.[1]])
    .filter(([, other]) => other !== version)
    .map(([path, other]) => `${path} says ${other}, not ${version}`);
  const unwritten = LANGUAGES[language].packages
    .map((name) => `packages/${name}/CHANGELOG.md`)
    .filter((path) => !read(path).includes(`\n## ${version}\n`))
    .map((path) => `${path} has no "## ${version}"`);
  return [...elsewhere, ...unwritten];
};

const main = ([language, wanted]) => {
  if (language !== undefined && LANGUAGES[language] === undefined) throw new Error(`dart or js, not ${language}`);
  if (wanted !== undefined) {
    if (!SEMVER.test(wanted)) throw new Error(`Not a version: ${wanted}`);
    for (const [path, pattern] of placesOf(LANGUAGES[language])) {
      writeFileSync(join(root, path), read(path).replace(pattern, (whole, version) => whole.replace(version, wanted)));
    }
    console.log(`${language} is ${wanted}. Now add "## ${wanted}" to the changelog of each of its packages.`);
    return;
  }
  const asked = language === undefined ? Object.keys(LANGUAGES) : [language];
  const problems = asked.flatMap(problemsOf);
  if (problems.length > 0) {
    console.error(problems.join('\n'));
    process.exit(1);
  }
  console.log(language === undefined ? asked.map((name) => `${name} ${versionOf(name)}`).join('\n') : versionOf(language));
};

if (import.meta.url === pathToFileURL(process.argv[1]).href) main(process.argv.slice(2));
