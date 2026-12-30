#!/usr/bin/env node
// Builds the npm library twice, for `import` and for `require`. Run from its package folder.
import { execFileSync } from 'node:child_process';
import { rmSync, writeFileSync } from 'node:fs';

const tsc = (...args) => execFileSync('npx', ['--no-install', 'tsc', '-p', 'tsconfig.json', ...args], { stdio: 'inherit' });

rmSync('dist', { recursive: true, force: true });
tsc('--outDir', 'dist/esm');
tsc('--outDir', 'dist/cjs', '--module', 'CommonJS', '--moduleResolution', 'Node10');
writeFileSync('dist/cjs/package.json', '{ "type": "commonjs" }\n');
