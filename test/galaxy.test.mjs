// What the galaxy promises, whatever the seed, held to plain JavaScript.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { createGalaxy, STARS, NEWS, LOAD } from '../app/sim.js';
import { cobol } from './load.mjs';

const seeds = [88, 2, 3000, 714024, 999999], far = (a, b) => Math.hypot(...a.map((v, i) => v - b[i])), all = Array.from({ length: STARS }, (_, i) => i + 1);

test('stars have names of their own, keep apart, and know their six nearest', () => {
  for (const seed of seeds) {
    const g = createGalaxy(cobol, seed);
    assert.equal(new Set(g.names.slice(1)).size, STARS, `seed ${seed}: a name is used twice`);
    for (const n of g.names.slice(1)) assert.match(n, /^[A-Z][a-z]{2,9}$/);
    assert.equal(new Set(g.homes).size, 4, `seed ${seed}: two houses share a home`);
    for (const n of all) {
      const near = all.filter(m => m !== n).map(m => far(g.at(n), g.at(m))).sort((a, b) => a - b).slice(0, 6);
      g.lanes(n).forEach((l, k) => { assert.ok(Math.abs(l.far - near[k]) < 1e-6); assert.ok(Math.abs(far(g.at(n), g.at(l.to)) - l.far) < 1e-6); assert.ok(l.years >= 3); });
      assert.ok(near[0] > 1.5, `seed ${seed}: ${g.names[n]} has a neighbour ${near[0]} away`);
    }
  }
});

test('ROUTE finds the shortest way, along lanes', () => {
  for (const seed of seeds.slice(0, 3)) {
    const g = createGalaxy(cobol, seed), next = new Map(all.map(n => [n, new Map()]));
    for (const n of all) for (const l of g.lanes(n)) { next.get(n).set(l.to, l.far); next.get(l.to).set(n, l.far); }
    for (const from of [1, 77, 200]) {
      const best = new Map(all.map(n => [n, Infinity])), todo = new Set(all); best.set(from, 0);      // Dijkstra's
      while (todo.size) { const n = [...todo].reduce((a, b) => (best.get(b) < best.get(a) ? b : a)); todo.delete(n); for (const [m, d] of next.get(n)) best.set(m, Math.min(best.get(m), best.get(n) + d)); }
      for (let to = 1; to <= STARS; to += 13) {
        const r = g.route(from, to);
        if (best.get(to) === Infinity) { assert.equal(r, null); continue; }
        assert.ok(Math.abs(r.far - best.get(to)) < 0.05, `${r.far} is not ${best.get(to)}`);
        assert.equal(r.stops[0], from); assert.equal(r.stops.at(-1), to);
        for (let i = 0; i + 1 < r.stops.length; i++) assert.ok(next.get(r.stops[i]).has(r.stops[i + 1]), 'a stop is not on a lane from the one before');
      }
    }
  }
});

test('a thousand years: houses grow, stars flare, and nothing is lost or made up', () => {
  for (const seed of seeds) {
    const g = createGalaxy(cobol, seed), house = new Map(), seen = { 1: 0, 2: 0, 3: 0 };
    for (let y = 0; y < 1000; y++) {
      for (const n of g.live()) {
        seen[n.kind]++; assert.equal(n.year, y);
        if (n.kind === NEWS.FLARED) { assert.ok(!g.homes.includes(n.star), 'a first star flared'); assert.equal(house.get(n.star), n.house); house.delete(n.star); }
        else { assert.ok(!house.has(n.star), 'settled twice'); house.set(n.star, n.house); }
      }
      // The news is all that changes who holds what.
      for (const n of all) assert.equal(g.P.HOUSE[n - 1], house.get(n) ?? 0, `year ${y}, ${g.names[n]}`);
      for (const n of all) { const s = g.star(n); assert.ok(s.people >= 0 && s.people <= 70000 + 60000 * s.worlds + 2000 * 160); assert.ok(s.house || s.people === 0); }
      for (let s = 0; s < 160; s++) { const v = g.ship(s); if (v && v.load !== LOAD.PORT) { assert.ok(v.gone < v.needs); assert.ok(g.lanes(v.from).some(l => l.to === v.to), 'a ship left its lane'); } }
    }
    assert.equal(seen[NEWS.FOUNDED], 4); assert.ok(seen[NEWS.SETTLED] > 60, `seed ${seed}: only ${seen[1]} settled`); assert.ok(seen[NEWS.FLARED] > 10);
  }
});

test('worlds are the same on every visit, keep out of each other\'s way, and one is home', () => {
  for (const seed of seeds.slice(0, 2)) {
    const g = createGalaxy(cobol, seed), again = createGalaxy(cobol, seed);
    for (const n of all) {
      const list = g.worlds(n), planets = list.filter(w => !w.round);
      assert.deepEqual(again.worlds(n), list);
      assert.equal(planets.length, g.star(n).worlds); assert.equal(list.filter(w => w.home).length, 1);
      const reach = w => Math.max(w.size * (w.ring ? 2.3 : 1), ...list.filter(m => m.round === w.no).map(m => m.far + m.size));
      planets.forEach((w, i) => i && assert.ok(w.far - planets[i - 1].far > reach(w) + reach(planets[i - 1]) , `${w.name} is in the way of ${planets[i - 1].name}`));
      const at = g.places(n, 1234.5);
      list.forEach((w, i) => { const c = w.round ? at[w.round - 1] : [0, 0, 0]; assert.ok(Math.abs(Math.hypot(at[i][0] - c[0], at[i][2] - c[2]) - w.far) < 1e-6); });
    }
  }
});

test('a flight leaves from one end, arrives at the other, and points where it goes', () => {
  const g = createGalaxy(cobol), a = [1, 2, 3], b = [9, -2, 14], near = (p, q, tol) => p.forEach((v, i) => assert.ok(Math.abs(v - q[i]) < tol, `${p} is not ${q}`));
  near(g.fly(a, b, 2, 0).at, a, 1e-9); near(g.fly(a, b, 2, 1).at, b, 1e-9); near(g.fly(a, b, 2, 7).at, b, 1e-9);
  for (let d = 0.05; d < 1; d += 0.05) { const p = g.fly(a, b, 2, d), q = g.fly(a, b, 2, d + 1e-4), v = q.at.map((x, i) => x - p.at[i]), l = Math.hypot(...v); near(p.way, v.map(x => x / l), 1e-3); }
});
