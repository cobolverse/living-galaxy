// What cob3d draws: the galaxy from outside, or one star and its worlds, from what the COBOL in sim.js says.
// Each frame fills the cast's rows and the glows', and names everything that can be picked.
import { createCast, createGlows, turns, GLOW } from '../vendor/cob3d/src/fx.js';
import { HOUSES, LOAD, STARS, SHIPS } from './sim.js';
import { ball, ring, freighter } from './shapes.js';

const SHAPE = { STAR: 1, SUN: 2, ROCK: 3, GAS: 4, SEA: 5, ICE: 6, RING: 7, SHIP: 8 };
const BLOCK = { 11: 'ROCK', 12: 'GAS', 13: 'SEA', 14: 'ICE' };
const CAPS = { STAR: STARS, SUN: 1, ROCK: 16, GAS: 6, SEA: 4, ICE: 6, RING: 6, SHIP: SHIPS + 12 };
export const SUN_SIZE = 1.9, NEAR_YEARS = 4;         // a ship is in sight of a star for the last and first years of its way
const add = (a, b, k = 1) => a.map((v, i) => v + b[i] * k), less = (a, b) => a.map((v, i) => v - b[i]), long = a => Math.hypot(...a);
const luck = n => { const s = Math.sin(n * 12.9898 + 78.233) * 43758.5453; return s - Math.floor(s); };

/** `sources` is cob3d's COBOL and `cobol` this repository's. */
export function createScene(sources, cobol, galaxy) {
  const shapes = { [SHAPE.STAR]: ball(20, 10, 6), [SHAPE.SUN]: ball(10, 48, 28), [SHAPE.ROCK]: ball(11), [SHAPE.GAS]: ball(12, 40, 24), [SHAPE.SEA]: ball(13, 40, 24), [SHAPE.ICE]: ball(14), [SHAPE.RING]: ring(1.45, 2.3, 15), [SHAPE.SHIP]: freighter() };
  const cast = createCast(shapes, Object.entries(SHAPE).map(([name, shape]) => ({ name, shape, cap: CAPS[name] })));
  const glows = createGlows({ room: 2048 }), where = new Map();
  // Stars too small and far to have a name: they only make the arms look full.
  const small = Array.from({ length: 480 }, (_, i) => {
    const r = 8 + 92 * Math.sqrt(luck(i)), a = r * 0.045 + (luck(i + 1000) - 0.5) * 1.3 + (i % 2) * Math.PI, warm = luck(i + 3000);
    return { at: [r * Math.sin(a), (luck(i + 2000) - 0.5) * 7, r * Math.cos(a)], ink: warm < 0.4 ? [1, 0.7, 0.45] : [0.6, 0.76, 1], power: 0.25 + luck(i + 4000) * 0.5 };
  });

  const heading = way => turns.of(Math.atan2(way[0], way[2]), -Math.asin(Math.max(-1, Math.min(1, way[1]))));
  function putShip(id, at, way, size, house, t, { glow = 0, name, what, done, fire = true } = {}) {
    const light = HOUSES[house]?.light ?? [1, 1, 1], tint = light.map(v => 0.45 + v * 0.45);
    where.set(id, { id, name, what, house, at, size, done, ship: true });
    cast.put('SHIP', at, { size, tint, turn: heading(way), id, glow: 0.12 + glow });
    if (fire) for (const s of [-1, 1]) {                                          // both engines
      const side = [way[2], 0, -way[0]], l = long(side) || 1, from = add(add(at, way, -1.55 * size), side, s * 0.56 * size / l);
      glows.add(GLOW.FLAME, add(from, way, -0.5 * size), 0.17 * size, [0.45, 0.8, 1], 3.2, { way: way.map(v => -v), long: (0.62 + 0.08 * Math.sin(t * 31 + from[0] * 9 + s)) * size });
    }
  }
  const errand = s => (s.load === LOAD.SETTLERS ? 'Settlers' : s.load === LOAD.GOODS ? 'Goods' : 'In port');

  /** The galaxy: `eye` is the camera's place, `part` how much of the year has gone, `me` the visitor's own ship on its way. */
  function drawGalaxy(t, { eye, part = 0, hot = null, selected = 0, here = 0, route = null, me = null }) {
    const { P } = galaxy;
    for (const s of small) glows.add(GLOW.SPARK, s.at, Math.max(0.12, long(less(s.at, eye)) * 0.0024), s.ink, s.power);
    for (let n = 1; n <= STARS; n++) {
      const st = galaxy.star(n), far = long(less(st.at, eye)), id = `STAR ${n}`, on = hot === id || n === selected;
      where.set(id, { id, star: n, name: st.name, at: st.at, size: 0.26 * st.size });
      cast.put('STAR', st.at, { size: 0.26 * st.size, tint: st.light, id, glow: on ? 1.2 : 0 });
      glows.add(GLOW.STAR, st.at, st.size * Math.max(1.5, far * 0.02) * (on ? 1.3 : 1), st.light, 1.1);
      if (st.house) {
        const full = Math.sqrt(Math.min(1, st.people / 200000)), light = HOUSES[st.house].light;
        glows.add(GLOW.CLOUD, st.at, 3.2 + full * 3.4, light, (0.08 + full * 0.13) * Math.min(1, 0.12 + far / 90));
        // Lanes that people use. Each is in the tables of both its ends, or of one: draw it once.
        galaxy.lanes(n).forEach(({ to }) => {
          if (!P.HOUSE[to - 1] || (to < n && galaxy.lanes(to).some(l => l.to === n))) return;
          const b = galaxy.at(to), way = less(b, st.at), l = long(way), mix = light.map((v, i) => (v + HOUSES[P.HOUSE[to - 1]].light[i]) / 2);
          glows.add(GLOW.LANE, add(st.at, way, 0.5), Math.max(0.05, far * 0.0012), mix, 0.22, { way, long: l / 2 - 0.5 });
        });
      }
    }
    for (let s = 0; s < SHIPS; s++) {
      const ship = galaxy.ship(s);
      if (!ship || ship.load === LOAD.PORT) continue;
      const id = `SHIP ${ship.no}`, done = Math.min(1, (ship.gone + part) / ship.needs), f = galaxy.fly(galaxy.at(ship.from), galaxy.at(ship.to), 0.7, done);
      putShip(id, f.at, f.way, 0.2, ship.house, t, { glow: hot === id ? 1 : 0.5, done, fire: long(less(f.at, eye)) < 20, name: `Freighter ${ship.no}`, what: `${errand(ship)}, ${galaxy.names[ship.from]} to ${galaxy.names[ship.to]}` });
      glows.add(GLOW.SPARK, f.at, Math.max(0.3, long(less(f.at, eye)) * 0.006), HOUSES[ship.house]?.light ?? [1, 1, 1], 1.4);
    }
    if (route) for (let i = 0; i + 1 < route.stops.length; i++) {
      const a = galaxy.at(route.stops[i]), b = galaxy.at(route.stops[i + 1]), way = less(b, a), mid = add(a, way, 0.5);
      glows.add(GLOW.LANE, mid, Math.max(0.13, long(less(mid, eye)) * 0.0035), [1, 0.95, 0.8], 1.3, { way, long: long(way) / 2, life: t * 0.9, own: 1 });
    }
    const mark = selected || here;
    if (mark) glows.add(GLOW.HALO, galaxy.at(mark), Math.max(1.3, long(less(galaxy.at(mark), eye)) * 0.03), [1, 0.95, 0.8], 0.9, { life: t * 0.4 });
    if (me) {
      putShip('ME', me.at, me.way, 0.34, 0, t, { glow: 0.5, name: 'You', what: 'On your way' });
      glows.add(GLOW.SHOT, add(me.at, me.way, -2.2), 0.28, [0.6, 0.85, 1], 2.4, { way: me.way, long: 2 });
    }
  }

  /** How far out a star's last world is. */
  const reach = n => Math.max(...galaxy.worlds(n).filter(w => !w.round).map(w => w.far + w.size));

  /** One star: its worlds, the ships that come and go, and ferries between the worlds if people live there. */
  function drawSystem(n, t, { part = 0, hot = null }) {
    const star = galaxy.star(n), worlds = galaxy.worlds(n), places = galaxy.places(n, t), home = worlds.findIndex(w => w.home), full = Math.min(1, star.people / 240000);
    const sun = SUN_SIZE * star.size;
    where.set('SUN', { id: 'SUN', name: star.name, at: [0, 0, 0], size: sun, sun: true });
    cast.put('SUN', [0, 0, 0], { size: sun, tint: star.light, age: t * 0.05, own: n % 50, id: 'SUN' });
    glows.add(GLOW.CLOUD, [0, 0, 0], sun * 2.9, star.light, 0.9);
    worlds.forEach((w, i) => {
      const id = `WORLD ${w.no}`, towns = star.house ? (w.home ? 0.35 + full * 0.65 : w.kind === 12 ? 0 : full * 0.4) : 0;
      where.set(id, { id, world: w.no, name: w.name, at: places[i], size: w.size, far: w.far, moon: w.round > 0 });
      cast.put(BLOCK[w.kind], places[i], { size: w.size, tint: w.tint, age: t / w.day * Math.PI * 2, own: (n * 5 + w.no) % 50, id, flash: towns, glow: hot === id ? 0.12 : 0 });
      if (w.ring) cast.put('RING', places[i], { size: w.size, tint: w.tint.map(v => 0.35 + v * 0.55), turn: turns.about([1, 0, 0.35], 0.42), id });
    });
    const port = add(places[home], [0, worlds[home].size * 1.35, 0]), mine = galaxy.at(n), rim = reach(n) + 14;
    for (let s = 0, berth = 0; s < SHIPS; s++) {
      const ship = galaxy.ship(s);
      if (!ship) continue;
      const id = `SHIP ${ship.no}`, look = { glow: hot === id ? 0.8 : 0, name: `Freighter ${ship.no}` };
      if (ship.load === LOAD.PORT) {
        if (ship.from !== n) continue;
        const a = t * 0.35 + berth++ * 0.8, r = worlds[home].size * 1.6, at = add(places[home], [Math.sin(a) * r, 0.12, Math.cos(a) * r]);
        putShip(id, at, [Math.cos(a), 0, -Math.sin(a)], 0.075, ship.house, t, { ...look, what: `In port at ${worlds[home].name}` });
        continue;
      }
      const gone = ship.gone + part, left = ship.needs - gone, coming = ship.to === n && left < NEAR_YEARS, going = ship.from === n && gone < NEAR_YEARS;
      if (!coming && !going) continue;
      const other = less(galaxy.at(coming ? ship.from : ship.to), mine), l = long(other) || 1, gate = [other[0] / l * rim, 4 + other[1] / l * 20, other[2] / l * rim];
      const done = coming ? 1 - left / NEAR_YEARS : gone / NEAR_YEARS, f = coming ? galaxy.fly(gate, port, 3, done) : galaxy.fly(port, gate, 3, done);
      putShip(id, f.at, f.way, 0.13, ship.house, t, { ...look, done: gone / ship.needs, what: `${errand(ship)}, ${coming ? 'from' : 'to'} ${galaxy.names[coming ? ship.from : ship.to]}` });
      if (coming && done < 0.12 || going && done > 0.88) glows.add(GLOW.RING, gate, 5, [0.6, 0.85, 1], 1.6, { life: coming ? done / 0.12 : (done - 0.88) / 0.12 });
    }
    // Ferries: the more people, the more of them.
    const others = worlds.filter(w => !w.home && w.kind !== 12);
    for (let i = 0; others.length && i < Math.min(8, Math.floor(star.people / 22000)); i++) {
      const trip = t / 16 + i * 0.37, k = Math.floor(trip), to = others[(i + k) % others.length], ends = [places[home], places[to.no - 1]];
      if (k % 2) ends.reverse();
      const f = galaxy.fly(ends[0], ends[1], 1.2, trip - k), id = `FERRY ${i + 1}`;
      putShip(id, f.at, f.way, 0.055, star.house, t, { glow: hot === id ? 0.8 : 0, done: trip - k, name: `Ferry ${i + 1}`, what: `${worlds[home].name} and ${to.name}` });
    }
  }

  return {
    cast, glows, where, reach,
    /** Fill the tables for `view`, 'GALAXY' or 'SYSTEM', and give the frame's values. */
    frame(view, t, options) {
      cast.clear(); glows.clear(); where.clear();
      if (view === 'GALAXY') drawGalaxy(t, options); else drawSystem(options.here, t, options);
      const light = view === 'GALAXY' ? [1, 1, 1] : galaxy.star(options.here).light.map(v => 0.45 + v * 0.55);
      return { ...cast.values(), ...glows.values(), 'GALAXY-VIEW': view === 'GALAXY' ? 1 : 0, 'SUN-R': light[0], 'SUN-G': light[1], 'SUN-B': light[2] };
    },
    held: () => cast.held(),
    passes: () => [{ name: 'BACKDROP', pixel: cobol.programs.BACKDROP, file: 'BACKDROP.cob' }, ...cast.passes(sources, { pixel: cobol.programs.PLANET, file: 'PLANET.cob' }), glows.pass(sources)],
  };
}
