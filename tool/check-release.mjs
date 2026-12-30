#!/usr/bin/env node
// A pull request that changes what a language ships has to raise that language's version, or merging it releases nothing.
//   node tool/check-release.mjs origin/main
import { execFileSync } from 'node:child_process';
import { LANGUAGES, versionOf } from './version.mjs';

const git = (...args) => execFileSync('git', args, { encoding: 'utf8' }).trim();
const base = process.argv[2] ?? 'origin/main';
const changed = git('diff', '--name-only', `${base}...HEAD`).split('\n');
const SHIPPED = /^packages\/([^/]+)\/(lib|src|index\.|pubspec\.yaml|package\.json)/;

let isStale = false;
for (const [language, { packages }] of Object.entries(LANGUAGES)) {
  const shipped = changed.filter((path) => packages.includes(SHIPPED.exec(path)?.[1]));
  const version = versionOf(language);
  if (shipped.length === 0) {
    console.log(`${language}: nothing to release`);
  } else if (git('tag', '--list', `${language}-v${version}`) === '') {
    console.log(`${language}: merging releases ${version}`);
  } else {
    isStale = true;
    console.error(`${language}: ${version} is released already, and this changes:\n  ${shipped.join('\n  ')}\nRun node tool/version.mjs ${language} <next version>.`);
  }
}
if (isStale) process.exit(1);
