// The documentation keeps up with the code: README.md has every COBOL program, AGENTS.md every module of the page, and
// neither names a file that is gone. The two numbers that have to agree do.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';

const at = path => new URL(`../${path}`, import.meta.url), read = path => fs.readFileSync(at(path), 'utf8');
const agents = read('AGENTS.md'), readme = read('README.md');

test('every program is in README.md, and every module in AGENTS.md', () => {
  for (const f of fs.readdirSync(at('cob')).filter(f => f.endsWith('.cob'))) assert.ok(readme.includes(`\`cob/${f}\``), `README.md has no row for cob/${f}`);
  for (const f of fs.readdirSync(at('app'))) assert.ok(agents.includes(`\`app/${f}\``), `AGENTS.md has no row for app/${f}`);
});

test('every path they name is there', () => {
  for (const [name, text] of [['README.md', readme], ['AGENTS.md', agents]]) {
    for (const [, path] of text.matchAll(/[`(]((?:cob|app|site|test|vendor)\/[^`)\s]*)[`)]/g)) assert.ok(fs.existsSync(at(path)), `${name} names ${path}, which isn't there`);
  }
});

test('the stars and the dust have the same arms', () => {
  const wind = f => /78 WIND\s+VALUE ([\d.]+)\./.exec(read(f))[1];
  assert.equal(wind('cob/GALAXY.cob'), wind('cob/BACKDROP.cob'));
});
