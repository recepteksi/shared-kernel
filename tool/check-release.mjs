#!/usr/bin/env node
// A pull request that changes what a package ships has to raise the version, or merging it would release nothing.
//   node tool/check-release.mjs origin/main
import { execFileSync } from 'node:child_process';

const git = (...args) => execFileSync('git', args, { encoding: 'utf8' }).trim();
const base = process.argv[2] ?? 'origin/main';
const version = execFileSync('node', ['tool/version.mjs'], { encoding: 'utf8' }).trim();

const shipped = git('diff', '--name-only', `${base}...HEAD`)
  .split('\n')
  .filter((path) => /^packages\/[^/]+\/(lib|src|index\.|pubspec\.yaml|package\.json)/.test(path));
const isReleased = git('tag', '--list', `v${version}`) !== '';

if (shipped.length > 0 && isReleased) {
  console.error(`${version} is released already, and this changes:\n  ${shipped.join('\n  ')}\nRun node tool/version.mjs <next version>.`);
  process.exit(1);
}
console.log(shipped.length > 0 ? `merging releases ${version}` : 'nothing to release');
