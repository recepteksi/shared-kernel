import assert from 'node:assert/strict';
import { createRequire } from 'node:module';
import { describe, it } from 'node:test';
import * as kernel from '@shared-kernel/core';

const {
  Chars, EncryptedStore, Entity, Failure, FailureCodes, FailureKind, FixedClock, InMemoryKeyValueStore, Logger, LogLevel, NeutralColors,
  Patterns, ReadModel, Repository, Service, SilentLogger, Spacing, SystemClock, SystemSecureStore, ValueObject, WebStorageStore, containedIn, contrastRatio,
  emailShape, fail, failureCode, flatMapResult, foldResult, getOrElse, hasKey, hasReadableContrast, isBlank, isBoolean, isFail,
  isFiniteNumber, isList, isNonEmptyString, isOk, isRecord, isString, lengthBetween, mapFailure, mapResult, matchesPattern,
  notBlank, notEmptyList, ok, withinRange,
} = kernel;

const failure = new Failure(FailureCodes.notFound);
const codeOf = (result) => result?.code.value ?? null;

describe('a result', () => {
  const good = ok(2);
  const bad = fail(failure);

  it('gives its value or its failure', () => {
    assert.deepEqual([isOk(good), isFail(good), isOk(bad), isFail(bad)], [true, false, false, true]);
    assert.deepEqual(ok(), { ok: true, value: undefined });
    assert.equal(foldResult(good, () => 'no', (n) => `got ${n}`), 'got 2');
    assert.equal(foldResult(bad, (f) => f.code.value, () => 'yes'), 'not_found');
  });

  it('carries a failure through every step after it', () => {
    assert.deepEqual(mapResult(good, (n) => n * 2), ok(4));
    assert.deepEqual(flatMapResult(good, (n) => ok(`${n}`)), ok('2'));
    assert.equal(mapResult(bad, (n) => n * 2), bad);
    assert.equal(flatMapResult(bad, () => ok(1)), bad);
    assert.deepEqual([getOrElse(good, () => 9), getOrElse(bad, () => 9)], [2, 9]);
    assert.deepEqual([mapFailure(bad, () => 'x'), mapFailure(good, () => 'x')], [fail('x'), good]);
  });
});

describe('a failure', () => {
  it('has a word of its own for every shared code, and reaches every kind', () => {
    const codes = Object.values(FailureCodes);
    assert.equal(new Set(codes.map((code) => code.value)).size, codes.length);
    assert.deepEqual(new Set(codes.map((code) => code.kind)), new Set(Object.values(FailureKind)));
  });

  it('is what an HTTP status stands for', () => {
    const statuses = [200, 400, 401, 403, 404, 408, 409, 410, 418, 422, 429, 500, 502, 503, 504, 599];
    assert.deepEqual(statuses.map((status) => Failure.fromHttpStatus(status).code.value), [
      'unexpected', 'validation', 'unauthorized', 'forbidden', 'not_found', 'timeout', 'conflict', 'not_found',
      'unexpected', 'validation', 'too_many_requests', 'server', 'bad_response', 'unavailable', 'timeout', 'server',
    ]);
  });

  it('can be an app’s own, and never sends what was thrown', () => {
    const wrongPin = new Failure(failureCode('wrong_pin', FailureKind.validation, 400), { field: 'pin', messageKey: 'errors.pin', message: 'secret', params: { left: 2 }, cause: new Error('secret') });
    assert.equal(wrongPin.kind, 'validation');
    assert.equal(JSON.stringify(wrongPin), '{"code":"wrong_pin","field":"pin","messageKey":"errors.pin","params":{"left":2}}');
    assert.equal(JSON.stringify(failure), '{"code":"not_found"}');
    assert.deepEqual([wrongPin.message, failure.message, `${failure.code}`, JSON.stringify([failure.code])], ['secret', 'not_found', 'not_found', '["not_found"]']);
    assert.deepEqual([String(wrongPin), String(failure)], ['Failure(wrong_pin, field: pin)', 'Failure(not_found)']);
  });
});

describe('the building blocks', () => {
  class Task extends Entity { constructor(id, title) { super({ id, title }); } }
  class Person extends Task {}
  class Email extends ValueObject {
    static create(raw) { return ValueObject.check(raw, [notBlank({ field: 'email' }), emailShape()], () => new Email(raw)); }
  }
  class Tags extends ValueObject {}
  class Home extends ReadModel { constructor(data) { super(); this.data = data; } }

  it('knows an entity by its id', () => {
    assert.ok(new Task('1', 'a').equals(new Task('1', 'b')));
    assert.ok(!new Task('1').equals(new Task('2')) && !new Task('1').equals(new Person('1')) && !new Task('1').equals(null));
  });

  it('makes a value object only from a value that passes its rules', () => {
    assert.equal(Email.create('a@b.co').value.value, 'a@b.co');
    assert.equal(Email.create(' ').failure.field, 'email');
    assert.equal(codeOf(Email.create('a@b').failure), 'invalid_email');
    assert.equal(String(new Tags(['a', 'b'])), 'a,b');
  });

  it('compares by content, however deep', () => {
    const same = [
      [['a', { b: 1 }], ['a', { b: 1 }]], [new Date(5), new Date(5)], [new Map([['a', [1]]]), new Map([['a', [1]]])],
      [new Set([[1]]), new Set([[1]])], [Number.NaN, Number.NaN], [new Tags([1]), new Tags([1])],
    ];
    const different = [
      [[1], [1, 2]], [{ a: 1 }, { b: 1 }], [{ a: 1 }, { a: 1, b: 2 }], [new Date(5), new Date(6)], [new Map([['a', 1]]), new Map([['b', 1]])],
      [new Set([1]), new Set([2])], [[], {}], [null, {}], [1, '1'],
    ];
    for (const [a, b] of same) assert.ok(new Tags(a).equals(new Tags(b)));
    for (const [a, b] of different) assert.ok(!new Tags(a).equals(new Tags(b)));
    assert.ok(new Home({ a: [1] }).equals(new Home({ a: [1] })) && !new Home(1).equals(new Home(2)) && !new Home(1).equals({}));
    assert.ok(!new Tags(1).equals(1));
    assert.ok(!new Tags(/a/).equals(new Tags(/b/)) && !new Tags(new URL('https://a.b')).equals(new Tags(new URL('https://c.d'))));
  });

  it('turns a throw into a failure, and logs it', async () => {
    const lines = [];
    class Lines extends Logger { log(level, message, details) { lines.push([level, message, details?.error?.message]); } }
    class Notes extends Repository {
      load(body, name) { return this.guard(body, name); }
      loadOr(body) { return this.guardOr(body, 0); }
    }
    class Mail extends Service {}
    const notes = new Notes(new Lines());
    const broken = async () => { throw new Error('disk'); };
    assert.deepEqual(await notes.load(async () => 3), ok(3));
    assert.equal(codeOf((await notes.load(broken)).failure), 'unexpected');
    assert.equal(codeOf((await notes.load(broken, () => failure)).failure), 'not_found');
    assert.equal(codeOf((await notes.load(broken, () => null)).failure), 'unexpected');
    const twice = await notes.load(broken, () => { throw new Error('second'); });
    assert.equal(twice.failure.code, FailureCodes.unexpected);
    assert.equal(twice.failure.message, 'disk');
    assert.deepEqual([await notes.loadOr(broken), await notes.loadOr(async () => 5)], [0, 5]);
    assert.deepEqual(lines[0], ['error', 'Notes: Error: disk', 'disk']);
    assert.equal(lines.length, 6);
    assert.equal(await new Notes().loadOr(broken), 0);
    assert.ok(new Mail());
  });
});

describe('the validators', () => {
  const table = [
    [notBlank(), ' \n', 'required'], [notBlank(), 'a', null],
    [notEmptyList(), [], 'required'], [notEmptyList(), [1], null],
    [lengthBetween(2, 3), 'a', 'too_short'], [lengthBetween(2, 3), 'abcd', 'too_long'], [lengthBetween(2, 3), '👍👍👍', null],
    [lengthBetween(1), 'a'.repeat(9999), null],
    [withinRange(1, 5), 0, 'out_of_range'], [withinRange(1, 5), 5, null], [withinRange(1, 5), Number.NaN, 'out_of_range'],
    [containedIn([7, 8]), 9, 'out_of_range'], [containedIn([7, 8]), 8, null],
    [matchesPattern(Patterns.digitsOnly), '12a', 'invalid_format'], [matchesPattern(Patterns.digitsOnly), '12', null],
    [emailShape(), 'a@b', 'invalid_email'], [emailShape({ code: FailureCodes.required }), 'x', 'required'],
  ];
  for (const [validate, value, code] of table) it(`${JSON.stringify(value)?.slice(0, 20)} → ${code}`, () => assert.equal(codeOf(validate(value)), code));

  it('says the limit it was given, and answers the same twice for a pattern with the g flag', () => {
    assert.deepEqual(lengthBetween(8, 20, { field: 'password' })('a').toJSON(), { code: 'too_short', field: 'password', params: { min: 8 } });
    const digits = matchesPattern(/\d/g);
    assert.deepEqual([digits('1'), digits('1')], [null, null]);
  });
});

describe('the ports', () => {
  it('keeps, reads and forgets in memory', async () => {
    const store = new InMemoryKeyValueStore({ a: '1' });
    await store.write('b', '2');
    assert.deepEqual([await store.read('a'), await store.remove('a'), await store.read('a')], [ok('1'), ok(), ok(null)]);
    store.values.set('c', '3');
    assert.deepEqual([[...store.values], store.isSecure], [[['b', '2']], true]);
  });

  it('needs one method for every log level, and can be silent', () => {
    const levels = [];
    class Levels extends Logger { log(level) { levels.push(level); } }
    const log = new Levels();
    for (const level of Object.values(LogLevel)) log[level]('x');
    assert.deepEqual(levels, Object.values(LogLevel));
    new SilentLogger().error('nobody hears');
  });

  it('has a clock that moves only when told', () => {
    const clock = new FixedClock(new Date(1000));
    clock.now().setFullYear(1999);
    clock.advance(500);
    assert.equal(clock.now().getTime(), 1500);
    assert.ok(Math.abs(new SystemClock().now().getTime() - Date.now()) < 1000);
  });
});

describe('the encrypted store', () => {
  const secret = Uint8Array.from({ length: 32 }, (_, i) => i);

  it('gives back what it was given, and keeps nothing readable', async () => {
    const under = new InMemoryKeyValueStore();
    const store = new EncryptedStore(under, secret);
    for (const value of ['token-123', '', 'şifre 👍'.repeat(500)]) {
      assert.deepEqual(await store.write('session', value), ok());
      assert.deepEqual(await store.read('session'), ok(value));
      assert.ok(value === '' || !under.values.get('session').includes(value));
    }
    assert.deepEqual([await store.remove('session'), await store.read('session'), store.isSecure], [ok(), ok(null), true]);
  });

  it('writes the same value differently every time', async () => {
    const under = new InMemoryKeyValueStore();
    const store = new EncryptedStore(under, secret);
    await store.write('a', 'same');
    const first = under.values.get('a');
    await store.write('a', 'same');
    assert.notEqual(under.values.get('a'), first);
  });

  it('refuses a value that was changed, moved to another name, or sealed with another key', async () => {
    const under = new InMemoryKeyValueStore();
    const store = new EncryptedStore(under, secret);
    await store.write('a', 'mine');
    const sealed = under.values.get('a');
    const last = Buffer.from(sealed, 'base64');
    last[last.length - 1] ^= 1;
    await under.write('changed', last.toString('base64'));
    await under.write('moved', sealed);
    await under.write('plain', 'not encrypted');
    for (const name of ['changed', 'moved', 'plain']) assert.equal(codeOf((await store.read(name)).failure), 'storage_read');
    assert.equal(codeOf((await new EncryptedStore(under, new Uint8Array(32)).read('a')).failure), 'storage_read');
  });

  it('wants a real key, and passes on what the store under it answers', async () => {
    assert.throws(() => new EncryptedStore(new InMemoryKeyValueStore(), new Uint8Array(16)), RangeError);
    const refuse = async () => fail(failure);
    const broken = new EncryptedStore({ read: refuse, write: refuse, remove: refuse }, secret);
    for (const answer of [await broken.read('a'), await broken.write('a', 'b'), await broken.remove('a')]) assert.equal(answer.failure, failure);
  });
});

describe('the other stores', () => {
  const kept = new Map();
  const shelf = { getItem: (k) => kept.get(k) ?? null, setItem: (k, v) => void kept.set(k, v), removeItem: (k) => void kept.delete(k) };
  const safe = { getItemAsync: async (k) => shelf.getItem(k), setItemAsync: async (k, v) => shelf.setItem(k, v), deleteItemAsync: async (k) => shelf.removeItem(k) };
  const throwing = () => { throw new Error('full'); };

  for (const [name, works, broken] of [
    ['the browser', new WebStorageStore(() => shelf), new WebStorageStore(throwing)],
    ['the system safe', new SystemSecureStore(safe), new SystemSecureStore({ getItemAsync: throwing, setItemAsync: throwing, deleteItemAsync: throwing })],
  ]) {
    it(`${name} keeps, reads and forgets, and answers a failure when it cannot`, async () => {
      assert.deepEqual([await works.write('a', '1'), await works.read('a')], [ok(undefined), ok('1')]);
      assert.deepEqual([await works.remove('a'), await works.read('a')], [ok(undefined), ok(null)]);
      const codes = [await broken.read('a'), await broken.write('a', '1'), await broken.remove('a')].map((answer) => codeOf(answer.failure));
      assert.deepEqual(codes, ['storage_read', 'storage_write', 'storage_write']);
    });
  }
});

describe('guards, colours and values', () => {
  it('narrows what it was not told the type of', () => {
    assert.deepEqual([{}, [], null, 1].map(isRecord), [true, false, false, false]);
    assert.deepEqual([isString('a'), isBoolean(false), isFiniteNumber(Number.NaN), isFiniteNumber(1), isList([])], [true, true, false, true, true]);
    assert.deepEqual([isNonEmptyString(''), isNonEmptyString('a'), isBlank(' '), hasKey({ a: 1 }, 'a'), hasKey({}, 'toString')], [false, true, true, true, false]);
  });

  it('agrees with the WCAG reference values', () => {
    assert.equal(Math.round(contrastRatio(NeutralColors.black, '#fff')), 21);
    assert.equal(contrastRatio('#777777', '#FFFFFF').toFixed(2), '4.48');
    assert.deepEqual([hasReadableContrast('#777', '#fff'), hasReadableContrast('#777', '#fff', true)], [false, true]);
    assert.throws(() => contrastRatio('red', '#fff'), RangeError);
  });

  it('names sizes by their number', () => assert.deepEqual([Spacing.s8, Chars.empty], [8, '']));

  it('is the same library through require', () => {
    const required = createRequire(import.meta.url)('@shared-kernel/core');
    assert.deepEqual(Object.keys(required).sort(), Object.keys(kernel).sort());
  });
});
