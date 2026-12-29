// What is drawn, without a GPU: the tables, what can be picked, the panels, and the shaders' GLSL.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import { spawnSync } from 'node:child_process';
import os from 'node:os';
import path from 'node:path';
import { createCore, createOverlay, PROGRAMS, BOOKS as ENGINE_BOOKS, FX_PROGRAMS, FX_BOOKS } from '../vendor/cob3d/src/cob3d.js';
import { dotFont } from '../vendor/cob3d/vendor/cobgl/src/overlay.js';
import { compile } from '../vendor/cob3d/vendor/cobgl/src/cobgl.js';
import { createGalaxy, STARS } from '../app/sim.js';
import { createScene } from '../app/scene.js';
import { createPanels } from '../app/panels.js';
import { freighter } from '../app/shapes.js';
import { cobol, read } from './load.mjs';

const engine = f => read(`../vendor/cob3d/cobol/${f}`);
const sources = { programs: Object.fromEntries([...PROGRAMS, ...FX_PROGRAMS].map(n => [n, engine(`${n}.cob`)])), books: Object.fromEntries([...ENGINE_BOOKS, ...FX_BOOKS].map(n => [n, engine(`${n}.cpy`)])) };
const W = 1280, H = 800;
function stand({ years = 300, seed = 88 } = {}) {
  const galaxy = createGalaxy(cobol, seed); for (let y = 0; y < years; y++) galaxy.live();
  const core = createCore(sources, { aspect: () => W / H, ground: false, sky: false, film: true }), scene = createScene(sources, cobol, galaxy);
  const page = { L: core.L, pin: p => core.pin(p, [W, H]) }, ink = createOverlay({ room: 4096, fonts: { BODY: dotFont(), TITLE: dotFont() } });
  return { galaxy, core, scene, ink, page, panels: createPanels(ink, page, galaxy) };
}

test('both views fit their tables after 1,500 years, and every star and world can be picked', () => {
  const { galaxy, core, scene } = stand({ years: 1500 });
  core.camera({ lookAt: [0, 0, 0], yaw: 0, pitch: 89, distance: 170, fov: 60, far: 900, drift: 0, now: true }); core.values(0);
  scene.frame('GALAXY', 1, { eye: [0, 170, 0], here: 1 });
  assert.ok(scene.glows.count < scene.glows.room, `${scene.glows.count} glows`); assert.equal(scene.cast.grow(), false, 'a block was too small');
  let right = 0;
  for (let n = 1; n <= STARS; n += 4) { const p = core.pin(galaxy.at(n), [W, H]); if (core.pick(scene.cast, p.x, p.y, [W, H], { slack: 4 })?.id === `STAR ${n}`) right++; }
  assert.ok(right >= 58, `only ${right} of 60 stars were what was picked at their place`);           // a ship may be in front of one
  for (let n = 1; n <= STARS; n++) {
    scene.frame('SYSTEM', 5, { here: n });
    assert.ok(scene.glows.count < scene.glows.room); assert.equal(scene.cast.grow(), false, `${galaxy.names[n]} has more than there is room for`);
    assert.equal([...scene.where.values()].filter(w => w.world).length, galaxy.worlds(n).length);
  }
});

test('a freighter is closed, and its faces look outward', () => {
  // Every side of every triangle is another's, the other way round.
  const sides = new Map(), key = p => p.map(v => v.toFixed(5).replace('-0.00000', '0.00000')).join();
  for (const [a, b, c] of freighter()) for (const [p, q] of [[a, b], [b, c], [c, a]]) sides.set(`${key(p)}>${key(q)}`, (sides.get(`${key(p)}>${key(q)}`) ?? 0) + 1);
  for (const [s, n] of sides) { const [p, q] = s.split('>'); assert.equal(sides.get(`${q}>${p}`), n, 'an open side'); }
  const volume = freighter().reduce((sum, [a, b, c]) => sum + (a[0] * (b[1] * c[2] - b[2] * c[1]) - a[1] * (b[0] * c[2] - b[2] * c[0]) + a[2] * (b[0] * c[1] - b[1] * c[0])) / 6, 0);
  assert.ok(volume > 0.3, `inside out: ${volume}`);
});

for (const [name, w, h, head, headWide, foot] of [['desktop', 1280, 800, 170, 420, 740], ['narrow', 900, 700, 170, 420, 640], ['phone', 390, 844, 90, 390, 750]]) {
  test(`the panels fit a ${name}, in both views, with the map and without`, () => {
    const { galaxy, core, scene, ink, page, panels } = stand({ years: 1200 });
    core.camera({ lookAt: [0, 0, 0], distance: 150, far: 900, drift: 0, now: true }); core.values(0);
    page.pin = p => core.pin(p, [w, h]);
    const route = galaxy.route(1, 200), news = [{ kind: 1, star: 3, house: 2, year: 9 }, { kind: 2, star: 4, house: 1, year: 8 }, { kind: 3, star: 5, house: 4, year: 0 }];
    for (const view of ['GALAXY', 'SYSTEM']) for (const map of [false, true]) {
      const state = { view, map, here: 1, selected: view === 'GALAXY' ? 200 : 0, route: view === 'GALAXY' ? route : null, world: 1, sun: false, hot: null, travel: null, pace: 1, news };
      scene.frame(view, 1, { eye: [0, 80, 130], here: 1, selected: state.selected, route: state.route });
      panels.paint(state, scene.where, { w, h, head, headWide, foot });
      assert.equal(ink.left, 0, 'the overlay is full');
      const got = new Map();
      for (let y = 2; y < h; y += 4) for (let x = 2; x < w; x += 4) { const id = ink.at(x, y); if (id) got.set(id, (got.get(id) ?? 0) + 16); }
      for (const id of [view === 'GALAXY' ? 'ENTER' : 'LEAVE', 'FLY', 'PACE', 'MAP']) assert.ok(got.get(id) > 2000, `${view} ${map}: ${id} is hidden`);
      if (view === 'GALAXY') assert.ok(got.get('GO') > 5000, `${map}: no way to travel`);
      if (map) { assert.ok(got.get('MAP CLOSE') > 1000, 'the map cannot be closed'); assert.ok([...got.keys()].filter(k => k.startsWith('AT ')).length > 200, 'stars are hidden on the map'); }
    }
  });
}

test('Khronos\'s validator takes the GLSL of every pass', { skip: spawnSync('glslangValidator', ['-v']).error && !process.env.CI && 'no glslangValidator here' }, () => {
  const { core, scene, ink } = stand({ years: 1 }), dir = fs.mkdtempSync(path.join(os.tmpdir(), 'glsl-'));
  try {
    for (const p of core.list([...scene.passes(), ink.pass()])) {
      const books = { ...sources.books, ...core.books, ...p.books }, vertex = p.vertex && compile(p.vertex, { books, file: p.vertexFile }), pixel = compile(p.pixel, { books, file: p.file, dials: true, ...(vertex ? { from: vertex } : {}) });
      for (const [kind, made] of [['vert', vertex], ['frag', pixel]]) {
        if (!made) continue;
        const f = path.join(dir, `a.${kind}`); fs.writeFileSync(f, made.code);
        const r = spawnSync('glslangValidator', [f], { encoding: 'utf8' });
        assert.equal(r.status, 0, `${p.name} ${kind}: ${r.stdout}`);
      }
    }
  } finally { fs.rmSync(dir, { recursive: true }); }
});
