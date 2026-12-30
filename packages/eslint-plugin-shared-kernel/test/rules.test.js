import { readFileSync } from 'node:fs';
import { describe, it } from 'node:test';
import assert from 'node:assert/strict';
import tsParser from '@typescript-eslint/parser';
import { RuleTester } from 'eslint';
import plugin from '../index.js';

RuleTester.describe = describe;
RuleTester.it = it;
const tester = new RuleTester({ languageOptions: { parser: tsParser, parserOptions: { ecmaFeatures: { jsx: true } } } });

tester.run('use-kernel-chars', plugin.rules['use-kernel-chars'], {
  valid: [
    "import x from '.'; import { Chars } from '@shared-kernel/core'; const a = Chars.empty;",
    "'use strict'; const name = 'Recipe';",
    "const offset = '0';",
    "type Sign = '+' | '-';",
    "const signs = { '+': 1, '-': 2 };",
    'const view = <Text label="" />;',
    'const line = `${a}, ${b}`;',
    { code: "const a = '';", options: [{ ignore: ['empty'] }] },
  ],
  invalid: [
    { code: "let a = '';", errors: [{ messageId: 'useChars', data: { name: 'empty' } }] },
    { code: "names.join(', ');", errors: [{ messageId: 'useChars', data: { name: 'commaSpace' } }] },
    { code: "if (a === ' ') b();", errors: [{ messageId: 'useChars', data: { name: 'space' } }] },
    { code: 'const a = ``;', errors: [{ messageId: 'useChars', data: { name: 'empty' } }] },
    { code: "const byKey = { ['@']: 1 };", errors: [{ messageId: 'useChars', data: { name: 'at' } }] },
  ],
});

tester.run('no-local-kernel-type', plugin.rules['no-local-kernel-type'], {
  valid: [
    "import { Result } from '@shared-kernel/core'; export type RecipeResult = Result<Recipe>;",
    'class RecipeEntity extends Entity {}',
    'function load() { const Result = 1; return Result; }',
    "export { Failure } from '@shared-kernel/core';",
  ],
  invalid: [
    { code: 'export type Result<T> = { ok: true; value: T };', errors: [{ messageId: 'alreadyThere' }] },
    { code: 'export abstract class BaseEntity {}', errors: [{ messageId: 'alreadyThere', data: { found: 'BaseEntity', name: 'Entity' } }] },
    { code: 'interface KeyValueStoreInterface {}', errors: [{ messageId: 'alreadyThere' }] },
    { code: 'export const CharConstants = {};', errors: [{ messageId: 'alreadyThere', data: { found: 'CharConstants', name: 'Chars' } }] },
    { code: 'enum FailureCode { A }', errors: [{ messageId: 'alreadyThere' }] },
  ],
});

tester.run('failure-codes-in-one-place', plugin.rules['failure-codes-in-one-place'], {
  valid: [
    { code: "const a = failureCode('wrong_pin', kind);", filename: 'src/core/app-failure-codes.ts' },
    { code: "const a = failureCode('wrong_pin', kind);", filename: 'src/errors.ts', options: [{ file: 'errors' }] },
    { code: "other('not_found');", filename: 'src/a.ts' },
  ],
  invalid: [
    { code: "failureCode('wrong_pin', kind);", filename: 'src/a.ts', errors: [{ messageId: 'elsewhere' }] },
    { code: "failureCode('not_found', kind);", filename: 'src/core/app-failure-codes.ts', errors: [{ messageId: 'shared', data: { value: 'not_found', name: 'notFound' } }] },
  ],
});

describe('the plugin', () => {
  it('turns every rule on in its recommended config', () => {
    const { rules } = plugin.configs.recommended;
    assert.deepEqual(Object.keys(rules), Object.keys(plugin.rules).map((name) => `shared-kernel/${name}`));
  });

  it('says the version of its package', () => {
    const { version } = JSON.parse(readFileSync(new URL('../package.json', import.meta.url), 'utf8'));
    assert.equal(plugin.meta.version, version);
  });
});
