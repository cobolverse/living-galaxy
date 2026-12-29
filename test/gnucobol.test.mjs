// GnuCOBOL compiles every program here, and runs the six that work on the CPU. The page runs the same source through
// cobgl's JavaScript target, and both have to tell the same story: the stars, 1,200 years, the ways and the worlds.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { execFileSync, spawnSync } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { createGalaxy, CPU_PROGRAMS, GPU_PROGRAMS } from '../app/sim.js';
import { cobol, here } from './load.mjs';

const skip = spawnSync('cobc', ['--version']).error && !process.env.CI && 'no cobc here';
const cob = here('../cob'), engine = here('../vendor/cob3d/cobol');

test('GnuCOBOL accepts every program, and none runs past column 72', { skip }, () => {
  for (const n of [...CPU_PROGRAMS, ...GPU_PROGRAMS]) {
    // -Wall warns about names in LINKAGE that a page fills by name. Only errors count.
    const r = spawnSync('cobc', ['-fsyntax-only', '-I', cob, '-I', engine, path.join(cob, `${n}.cob`)], { encoding: 'utf8' });
    assert.equal(r.status, 0, `${n}: ${r.stderr}`);
  }
  for (const f of fs.readdirSync(cob)) fs.readFileSync(path.join(cob, f), 'utf8').split(/\r?\n/).forEach((l, i) => assert.ok(l.length <= 72, `${f}:${i + 1} runs past column 72`));
});

/** What DRIVER prints, from the page's own code. */
function ours(seed) {
  const g = createGalaxy(cobol, seed), out = [], say = (what, ...list) => { for (const v of list) out.push([what, v]); };
  for (let n = 1; n <= 240; n++) {
    const s = g.star(n);
    say('NAME', s.name); say('PLACE', ...s.at); say('STAR', s.class, s.worlds);
    for (const l of g.lanes(n)) say('LANE', l.to, l.years);
  }
  say('HOME', ...g.homes);
  for (let y = 1; y <= 1200; y++) {
    for (const n of g.live()) say('NEWS', n.kind, n.star);
    if (y % 100) continue;
    for (let n = 0; n < 240; n++) say('COLONY', g.P.HOUSE[n], g.P.PEOPLE[n], g.P.VISITS[n]);
    for (let s = 0; s < 160; s++) say('SHIP', g.P.SHIP_LOAD[s], g.P.SHIP_TO[s], g.P.SHIP_GONE[s]);
  }
  for (let n = 1; n <= 240; n += 7) { const r = g.route(n, 241 - n); say('FAR', r?.far ?? 0); say('STOPS', r?.stops.length ?? 0); }
  for (let n = 1; n <= 240; n += 9) {
    const list = g.worlds(n), at = g.places(n, 100);
    say('WORLDS', list.length, list.findIndex(w => w.home) + 1);
    list.forEach((w, i) => { say('WORLDS', w.kind); say('ORBIT', w.far, ...at[i]); });
  }
  for (let k = 0; k <= 10; k++) { const f = g.fly([1, 2, 3], [-7, 4, 9], 1.5, k / 10); say('FLIGHT', ...f.at, ...f.way); }
  return out;
}

test('GnuCOBOL and the page tell the same story', { skip }, () => {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'living-galaxy-')), exe = path.join(dir, 'driver');
  try {
    execFileSync('cobc', ['-x', '-I', cob, '-o', exe, here('DRIVER.cob'), ...CPU_PROGRAMS.map(n => path.join(cob, `${n}.cob`))], { stdio: 'pipe', cwd: dir });
    for (const seed of [88, 1, 524287, 999999]) {
      const theirs = execFileSync(exe, [String(seed)], { encoding: 'utf8', maxBuffer: 1 << 26 }).trimEnd().split('\n').map(l => { const k = l.indexOf(' '); return [l.slice(0, k), l.slice(k + 1).trim()]; }), mine = ours(seed);
      assert.equal(mine.length, theirs.length, `seed ${seed}: as many lines`);
      theirs.forEach(([what, v], i) => {
        assert.equal(mine[i][0], what);
        if (what === 'NAME') assert.equal(mine[i][1], v, `seed ${seed}, line ${i + 1}`);
        // Places are single precision in GnuCOBOL and double in JavaScript, and DRIVER cuts them at four decimals.
        else if (['PLACE', 'FAR', 'ORBIT', 'FLIGHT'].includes(what)) assert.ok(Math.abs(mine[i][1] - v) < 0.0012, `seed ${seed}, line ${i + 1}: ${what} ${v} in GnuCOBOL, ${mine[i][1]} here`);
        else assert.equal(mine[i][1], Number(v), `seed ${seed}, line ${i + 1}: ${what}`);
      });
    }
  } finally { fs.rmSync(dir, { recursive: true }); }
});
