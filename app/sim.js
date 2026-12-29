// The galaxy itself: the COBOL that runs on the CPU, and the little that hands one program's
// records to the next. It has no canvas and no page, so tests run it in Node.
import { compile } from '../vendor/cob3d/vendor/cobgl/src/cobgl.js';

export const STARS = 240, SHIPS = 160, LANES = 6;
export const CPU_PROGRAMS = ['GALAXY', 'PEOPLES', 'ROUTE', 'WORLDS', 'ORBITS', 'FLIGHT'], GPU_PROGRAMS = ['BACKDROP', 'PLANET'];
export const BOOKS = ['STARS', 'PEOPLE', 'WORLDS'];
export const LOAD = { NONE: 0, PORT: 1, GOODS: 2, SETTLERS: 3 }, NEWS = { SETTLED: 1, FLARED: 2, FOUNDED: 3 };
export const CLASSES = ['Red dwarf', 'Orange star', 'Yellow star', 'White star', 'Blue giant'];
export const KINDS = { 11: 'Rock', 12: 'Gas', 13: 'Sea and land', 14: 'Ice' };
/** The four houses: their names, and their colours as the overlay and the glows have them. */
export const HOUSES = [null,
  { name: 'Meridian', ink: '#ffc24d', light: [1, 0.66, 0.2] }, { name: 'Tidewater', ink: '#5cc8ff', light: [0.2, 0.62, 1] },
  { name: 'Verdance', ink: '#7fe08a', light: [0.28, 0.95, 0.4] }, { name: 'Rosehall', ink: '#ff8fb8', light: [1, 0.32, 0.58] }];
const NUMERALS = ['', 'I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII'];

const TABLES = ['X', 'Y', 'Z', 'R', 'G', 'B', 'SIZE', 'CLASS', 'WORLDS', 'NEXT', 'YEARS', 'FAR'].map(f => `STAR_${f}`).concat('HOME_STAR');
const WORLD = ['KIND', 'ROUND', 'RING', 'SIZE', 'FAR', 'YEAR', 'DAY', 'START', 'R', 'G', 'B', 'X', 'Y', 'Z'].map(f => `WORLD_${f}`);

/** A galaxy from `seed`. `sources` is { programs, books }, as loadCobol or a test has them. Stars are numbered from 1, as in COBOL. */
export function createGalaxy(sources, seed = 88) {
  const run = name => new Function(compile(sources.programs[name], { target: 'js', books: sources.books, file: `${name}.cob` }).code)();
  const [make, live, way, worldsOf, orbits, flight] = CPU_PROGRAMS.map(run);
  // The JavaScript target keeps an array for each field, so two programs share a record by sharing its arrays.
  const share = (from, to, names) => { for (const n of names) if (n in to.L) to.L[n] = from.L[n]; };
  make.L.SEED = seed; make.RUN();
  share(make, live, TABLES); share(make, way, TABLES);
  live.L.YEAR_NO = 0; live.L.LIFE_SEED = (seed * 17 + 4) % 714025;
  const S = make.L, P = live.L, letters = new TextDecoder('latin1');
  const names = [null, ...Array.from({ length: STARS }, (_, i) => letters.decode(S.STAR_NAMES.slice(i * 10, i * 10 + 10)).trim())];
  const systems = new Map();

  const galaxy = {
    seed, S, P, names,
    get year() { return P.YEAR_NO; },
    homes: Array.from(S.HOME_STAR),
    find(name) { const n = names.findIndex(x => x && x.toLowerCase() === String(name).trim().toLowerCase()); return n > 0 ? n : 0; },
    at: n => [S.STAR_X[n - 1], S.STAR_Y[n - 1], S.STAR_Z[n - 1]],
    star(n) {
      const i = n - 1;
      return { no: n, name: names[n], at: galaxy.at(n), light: [S.STAR_R[i], S.STAR_G[i], S.STAR_B[i]], size: S.STAR_SIZE[i], class: S.STAR_CLASS[i], worlds: S.STAR_WORLDS[i],
        house: P.HOUSE[i], people: P.PEOPLE[i], since: P.SINCE[i], visits: P.VISITS[i], home: galaxy.homes.includes(n) };
    },
    /** The six lanes out of a star: [{ to, far, years }]. */
    lanes: n => Array.from({ length: LANES }, (_, k) => { const i = (n - 1) * LANES + k; return { to: S.STAR_NEXT[i], far: S.STAR_FAR[i], years: S.STAR_YEARS[i] }; }),
    /** One year. Returns its news: [{ kind, star, house, year }]. */
    live() {
      const year = P.YEAR_NO;
      live.RUN();
      return Array.from({ length: P.NEWS_TOTAL }, (_, i) => ({ kind: P.NEWS_KIND[i], star: P.NEWS_STAR[i], house: P.NEWS_HOUSE[i], year }));
    },
    /** The ship in berth `s`, from 0, or null. */
    ship(s) {
      const load = P.SHIP_LOAD[s];
      return load === LOAD.NONE ? null : { no: s + 1, load, house: P.SHIP_HOUSE[s], from: P.SHIP_FROM[s], to: P.SHIP_TO[s], gone: P.SHIP_GONE[s], needs: P.SHIP_NEEDS[s] };
    },
    /** The shortest way along the lanes: { stops, far }, or null if there is none. */
    route(from, to) {
      way.L.FROM_STAR = from; way.L.TO_STAR = to; way.RUN();
      return way.L.STOP_TOTAL ? { stops: Array.from(way.L.STOP_STAR.slice(0, way.L.STOP_TOTAL)), far: way.L.ROUTE_FAR } : null;
    },
    /** The worlds of a star, planets first: [{ no, name, kind, round, ring, size, far, year, day, tint, home }]. */
    worlds(n) {
      if (!systems.has(n)) {
        const L = worldsOf.L;
        L.SEED = seed; L.STAR_NO = n; L.PLANET_TOTAL = S.STAR_WORLDS[n - 1]; worldsOf.RUN();
        systems.set(n, { tables: Object.fromEntries(WORLD.map(f => [f, L[f].slice()])), total: L.WORLD_TOTAL,
          list: Array.from({ length: L.WORLD_TOTAL }, (_, i) => ({ no: i + 1, name: L.WORLD_ROUND[i] ? `${names[n]} ${NUMERALS[L.WORLD_ROUND[i]]} moon` : `${names[n]} ${NUMERALS[i + 1]}`,
            kind: L.WORLD_KIND[i], round: L.WORLD_ROUND[i], ring: !!L.WORLD_RING[i], size: L.WORLD_SIZE[i], far: L.WORLD_FAR[i], year: L.WORLD_YEAR[i], day: L.WORLD_DAY[i],
            tint: [L.WORLD_R[i], L.WORLD_G[i], L.WORLD_B[i]], home: i + 1 === L.HOME_WORLD })) });
      }
      return systems.get(n).list;
    },
    /** Where they are at `seconds`: a place for each. */
    places(n, seconds) {
      galaxy.worlds(n);
      const { tables, total } = systems.get(n), L = orbits.L;
      Object.assign(L, tables); L.WORLD_TOTAL = total; L.ORBIT_CLOCK = seconds; orbits.RUN();
      return Array.from({ length: total }, (_, i) => [L.WORLD_X[i], L.WORLD_Y[i], L.WORLD_Z[i]]);
    },
  };
  galaxy.fly = (a, b, rise, done) => {
    const L = flight.L;
    [L.LEFT_X, L.LEFT_Y, L.LEFT_Z] = a; [L.GOAL_X, L.GOAL_Y, L.GOAL_Z] = b; L.FLIGHT_RISE = rise; L.FLIGHT_DONE = done;
    flight.RUN();
    return { at: [L.FLY_X, L.FLY_Y, L.FLY_Z], way: [L.HEAD_X, L.HEAD_Y, L.HEAD_Z] };
  };
  return galaxy;
}

/** This repository's COBOL, as text, for a page. */
export async function loadCobol(base = new URL('../cob/', import.meta.url)) {
  const get = async f => { const r = await fetch(new URL(f, base)); if (!r.ok) throw new Error(`${f}: ${r.status}`); return (await r.text()).replace(/\r\n?/g, '\n'); };
  const names = [...CPU_PROGRAMS, ...GPU_PROGRAMS];
  const [p, b] = await Promise.all([Promise.all(names.map(n => get(`${n}.cob`))), Promise.all(BOOKS.map(n => get(`${n}.cpy`)))]);
  return { programs: Object.fromEntries(names.map((n, i) => [n, p[i]])), books: Object.fromEntries(BOOKS.map((n, i) => [n, b[i]])) };
}
