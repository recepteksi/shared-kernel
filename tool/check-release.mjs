#!/usr/bin/env node
// A package that ships something else than its released version has to have a new one, or merging it releases nothing.
// Needs the tags: git fetch --tags
import { execFileSync } from 'node:child_process';
import { PACKAGES, versionOf } from './version.mjs';

const git = (...args) => execFileSync('git', args, { encoding: 'utf8' }).trim();
/** What a package ships. A readme, a test or an example can wait for the next release. */
const SHIPPED = ['lib', 'src', 'index.js', 'index.d.ts', 'pubspec.yaml', 'package.json'];

let isStale = false;
for (const name of Object.keys(PACKAGES)) {
  const version = versionOf(name);
  const tag = `${name}-v${version}`;
  if (git('tag', '--list', tag) === '') {
    console.log(`${name}: merging releases ${version}`);
    continue;
  }
  const changed = git('diff', '--name-only', tag, 'HEAD', '--', ...SHIPPED.map((path) => `packages/${name}/${path}`));
  if (changed === '') {
    console.log(`${name}: nothing to release`);
    continue;
  }
  isStale = true;
  console.error(`${name}: ${version} is released already, and since then this changed:\n${changed.replace(/^/gm, '  ')}\nRun node tool/version.mjs ${name} <next version>.`);
}
if (isStale) process.exit(1);
