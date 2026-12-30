import assert from 'node:assert/strict';
import { it } from 'node:test';
import { isInRange, PACKAGES } from './version.mjs';

it('a package is behind the kernel it needs only when that left its range', () => {
  const taken = [['0.1.1', '0.1.2'], ['0.1.1', '0.1.1'], ['1.2.0', '1.10.0'], ['1.2.3', '1.3.0']];
  const refused = [['0.1.1', '0.2.0'], ['0.1.2', '0.1.1'], ['1.0.0', '2.0.0'], ['1.2.3', '1.2.2']];
  for (const [lowest, version] of taken) assert.ok(isInRange(lowest, version), `^${lowest} takes ${version}`);
  for (const [lowest, version] of refused) assert.ok(!isInRange(lowest, version), `^${lowest} does not take ${version}`);
});

it('a package is listed after those it needs, so it is published after them', () => {
  const names = Object.keys(PACKAGES);
  for (const [name, { needs }] of Object.entries(PACKAGES)) {
    for (const needed of Object.keys(needs)) assert.ok(names.indexOf(needed) < names.indexOf(name), `${needed} before ${name}`);
  }
});
