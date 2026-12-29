// What cobgl's overlay draws over the scene: names, the star map, the panel, the news and the buttons. Each says which
// boxes are its own (ink.region), and app.js asks the overlay what a click was for.
import { HOUSES, CLASSES, KINDS, NEWS, STARS } from './sim.js';

const INK = '#eef2ff', DIM = '#a9b2cc', MARK = '#fff0c2', GLASS = '#090d1ce0', LINE = '#ffffff2e', DARK = '#0b1020';
export const people = k => (k <= 0 ? 'Nobody' : k >= 1000 ? `${(k / 1000).toFixed(k < 10000 ? 1 : 0)} million` : `${k} thousand`);

export function createPanels(ink, engine, galaxy) {
  const eyeOf = () => { const L = engine.L; return [L.EYE_X, L.EYE_Y, L.EYE_Z]; }, gap = (a, b) => Math.hypot(...a.map((v, i) => v - b[i]));

  function button(id, words, x, y, w, on = false, h = 40) {
    ink.box(x, y, w, h, on ? MARK : GLASS, { round: h / 2 }).box(x, y, w, h, on ? MARK : LINE, { round: h / 2, line: 1 })
      .text(words, x + w / 2, y + h / 2, on ? DARK : INK, { size: 16, align: 'center', base: 'middle' }).region(id, x, y, w, h);
  }

  // A name beside what it names, unless something is there already.
  function label(it, h, taken, { big, ink: colour = INK }) {
    const p = engine.pin(it.at);
    if (!p.inside) return;
    const r = Math.min(h, it.size / p.deep / Math.tan(engine.L.CAMERA_FOV * Math.PI / 360) * h / 2);
    if (r > h * 0.45 || (it.moon && r < 4 && !big)) return;
    if (big && it.world) ink.circle(p.x, p.y, r * 1.12 + 6, MARK, { line: 1.5 });
    const off = Math.max(9, r * 1.12 + 6) * Math.SQRT1_2, x = p.x + off, y = p.y - off, wide = ink.measure(it.name, { size: 15 }), box = [x + 6, y - 25, x + 34 + wide, y - 3];
    if (taken.some(t => box[0] < t[2] && box[2] > t[0] && box[1] < t[3] && box[3] > t[1])) return;
    taken.push(box);
    ink.box(x + 22, y - 25, wide + 12, 22, '#090d1ca8', { round: 6 }).line(x, y, x + 13, y - 14, big ? MARK : colour, 1).line(x + 13, y - 14, x + 22, y - 14, big ? MARK : colour, 1)
      .text(it.name, x + 28, y - 14, big ? MARK : colour, { size: 15, base: 'middle' });
  }
  function labels(state, where, h, taken) {
    const eye = eyeOf(), all = [];
    for (const it of where.values()) {
      const big = it.id === state.hot || (state.view === 'GALAXY' ? it.star && it.star === state.selected : it.world && it.world === state.world);
      if (it.ship) { if (big || it.id === 'ME') all.push([0, it, { big }]); continue; }
      if (!it.star) { all.push([big ? 1 : it.sun ? 2 : 3, it, { big }]); continue; }
      const home = galaxy.homes.indexOf(it.star) + 1, far = gap(it.at, eye);
      if (big || it.star === state.here) all.push([1, it, { big }]);
      else if (home) all.push([2, it, { ink: HOUSES[home].ink }]);
      else if (far < 34) all.push([3 + far, it, {}]);
    }
    all.sort((a, b) => a[0] - b[0]).slice(0, 26).forEach(([, it, o]) => label(it, h, taken, o));
  }

  // The galaxy from above, in a square `size` across: the lanes in use, every star in its house's colour, and you.
  function map(state, x, y, size, big) {
    const cx = x + size / 2, cy = y + size / 2, k = (size / 2 - (big ? 26 : 8)) / 104, place = ([mx, , mz]) => [cx + mx * k, cy + mz * k], { P } = galaxy;
    if (big) ink.box(x, y, size, size, '#070a16f2', { round: 14 }).box(x, y, size, size, LINE, { round: 14, line: 1 });
    else ink.circle(cx, cy, size / 2, GLASS).circle(cx, cy, size / 2, LINE, { line: 1 });
    ink.region(big ? 'BIG MAP' : 'MAP', x, y, size, size);
    if (big) {
      for (const r of [26, 52, 78, 104]) ink.circle(cx, cy, r * k, '#ffffff12', { line: 1 });
      for (let n = 1; n <= STARS; n++) if (P.HOUSE[n - 1]) for (const { to } of galaxy.lanes(n)) if (P.HOUSE[to - 1] && (to > n || !galaxy.lanes(to).some(l => l.to === n))) ink.line(...place(galaxy.at(n)), ...place(galaxy.at(to)), `${HOUSES[P.HOUSE[n - 1]].ink}66`, 1);
    }
    if (state.route) ink.path(state.route.stops.map(n => place(galaxy.at(n))), MARK, big ? 2.5 : 1.5);
    for (let n = 1; n <= STARS; n++) {
      const [mx, my] = place(galaxy.at(n)), house = P.HOUSE[n - 1], full = Math.sqrt(P.PEOPLE[n - 1] / 300000), on = n === state.selected || state.hot === `STAR ${n}`;
      ink.circle(mx, my, (house ? 1.6 + full * 1.6 : 1) * (big ? 1.7 : 1) + (on ? 1.5 : 0), on ? MARK : house ? HOUSES[house].ink : '#8d97b5');
      if (big) ink.region(`AT ${n}`, mx - 8, my - 8, 16, 16);
    }
    if (state.here || state.travel) {
      const [mx, my] = place(state.travel ? state.travel.at : galaxy.at(state.here));
      ink.circle(mx, my, big ? 11 : 7, MARK, { line: big ? 2 : 1.5 });
    }
    if (big) {
      const near = [...new Set([state.hot?.startsWith('STAR ') ? Number(state.hot.slice(5)) : 0, state.selected, state.here, ...galaxy.homes])].filter(Boolean), taken = [];
      for (const n of near) {
        const [mx, my] = place(galaxy.at(n)), wide = ink.measure(galaxy.names[n], { size: 15 }), left = Math.min(mx + 9, x + size - wide - 10), box = [left, my - 19, left + wide, my - 3];
        if (taken.some(t => box[0] < t[2] && box[2] > t[0] && box[1] < t[3] && box[3] > t[1])) continue;
        taken.push(box);
        ink.box(left - 4, my - 21, wide + 8, 20, '#070a16c0', { round: 5 }).text(galaxy.names[n], left, my - 6, n === state.selected || state.hot === `STAR ${n}` ? MARK : INK, { size: 15 });
      }
      close(x + size - 26, y + 26, 'MAP CLOSE');
    }
  }
  function close(x, y, id) {
    ink.line(x - 6, y - 6, x + 6, y + 6, DIM, 2, { round: true }).line(x - 6, y + 6, x + 6, y - 6, DIM, 2, { round: true }).region(id, x - 20, y - 20, 40, 40);
  }

  /** What the panel says: { title, what, rows, go }, for a star or a world. */
  function facts(state) {
    if (state.view === 'SYSTEM' && state.world) {
      const w = galaxy.worlds(state.here)[state.world - 1], s = galaxy.star(state.here);
      if (!w) return null;
      return { title: w.name, what: `${KINDS[w.kind]}${w.ring ? ', with a ring' : ''}`, dot: null, rows: [
        [w.round ? 'From its planet' : 'From its star', w.far.toFixed(1)], ['Goes round in', `${Math.round(w.year)} s`], ['A day is', `${Math.round(w.day)} s`],
        ['People', s.house ? (w.home ? 'Most of them' : w.kind === 12 ? 'Nobody' : 'A few towns') : 'Nobody']], go: null };
    }
    const n = state.view === 'SYSTEM' ? (state.sun ? state.here : 0) : state.selected;
    if (!n) return null;
    const s = galaxy.star(n), r = state.route;
    return { title: s.name, what: `${CLASSES[s.class - 1]}, ${s.worlds} ${s.worlds === 1 ? 'world' : 'worlds'}`, dot: s.house || null, rows: [
      ['House', s.house ? HOUSES[s.house].name : s.since ? 'Left empty' : 'Not settled'], ['People', people(s.people)],
      [s.house ? 'Settled' : s.since ? 'Emptied' : 'Settled', s.home ? 'From the start' : s.since ? `Year ${s.since}` : 'Never'], ['Ships that called', String(s.visits)],
      ...(state.view === 'GALAXY' && !state.travel ? [n === state.here ? ['Way there', 'You are here'] : ['Way there', r ? `${r.stops.length - 1} ${r.stops.length === 2 ? 'lane' : 'lanes'}, ${Math.round(r.far)} ly` : 'No lanes go there']] : [])],
      go: state.view !== 'GALAXY' || state.travel ? null : n === state.here ? 'See its worlds' : r ? 'Travel there' : null };
  }
  function panel(f, x, y, w) {
    const h = 86 + f.rows.length * 24 + (f.go ? 54 : 0);
    ink.box(x, y, w, h, GLASS, { round: 12 }).box(x, y, w, h, LINE, { round: 12, line: 1 }).region('PANEL', x, y, w, h);
    if (f.dot) ink.circle(x + 24, y + 31, 6, HOUSES[f.dot].ink);
    ink.text(f.title, x + (f.dot ? 40 : 18), y + 38, INK, { size: Math.min(21, 21 * (w - 90) / ink.measure(f.title, { size: 21, font: 'TITLE' })), font: 'TITLE' }).text(f.what, x + 18, y + 61, DIM, { size: 15 });
    close(x + w - 24, y + 26, 'CLOSE');
    f.rows.forEach(([name, value], i) => ink.text(name, x + 18, y + 89 + i * 24, DIM, { size: 15 }).text(value, x + w - 18, y + 89 + i * 24, INK, { size: 15, align: 'right' }));
    if (f.go) button('GO', f.go, x + 18, y + h - 52, w - 36, true, 38);
    return h;
  }

  function told(n) {
    const name = galaxy.names[n.star], house = HOUSES[n.house].name;
    return n.kind === NEWS.SETTLED ? `${house} settled ${name}` : n.kind === NEWS.FLARED ? `${name} flared, and its people left` : `House ${house} began at ${name}`;
  }
  function news(state, x, y, lines) {
    ink.text(`Year ${galaxy.year}`, x, y + 20, INK, { size: 18, font: 'TITLE' });
    if (state.pace === 0) ink.text('Paused', x + 18 + ink.measure(`Year ${galaxy.year}`, { size: 18, font: 'TITLE' }), y + 20, DIM, { size: 15 });
    state.news.slice(0, lines).forEach((n, i) => {
      const line = y + 45 + i * 22;
      ink.push().fade(1 - i * 0.22).circle(x + 5, line - 5, 4, HOUSES[n.house].ink).text(`${n.year}  ${told(n)}`, x + 16, line, INK, { size: 15 }).pop();
    });
    return 34 + Math.min(lines, state.news.length) * 22;
  }

  /** Draw it all. `head` and `foot` are where the page's own words end and begin. */
  function paint(state, where, { w, h, head, headWide, foot }) {
    const small = w < 700, edge = small ? 12 : 28, f = facts(state), pw = small ? w - 2 * edge : 310, m = small ? 104 : 190;
    ink.clear(w, h);
    const taken = [[w - 4, 0, Infinity, h], [0, 0, headWide, head], [0, foot, w, h]], row = foot - 44;
    const lines = small ? 1 : 4, tall = 34 + Math.min(lines, state.news.length) * 22;
    taken.push([edge, head, edge + 340, head + tall]);
    const top = small ? head + tall + 6 : 28, ph = f ? 86 + f.rows.length * 24 + (f.go ? 54 : 0) : 0;
    if (f) taken.push([w - edge - pw, top, w, top + ph]);
    const my = small ? row - m - 10 : foot - m;
    taken.push([edge, my, edge + m, my + m], [small ? 0 : w - edge - 4 * 96, row, w, foot]);
    labels(state, where, h, taken);
    if (!(state.map && (small || w < 1100))) news(state, edge, head, lines);
    if (!state.map) map(state, edge, my, m, false);
    // The buttons, along the bottom right.
    const bw = small ? (w - 2 * edge - 18) / 4 : 90, bx = small ? edge : w - edge - 4 * bw - 18;
    const list = [state.view === 'SYSTEM' ? ['LEAVE', 'Galaxy', false] : ['ENTER', 'Worlds', false], ['FLY', 'Fly', state.flying], ['PACE', state.pace === 0 ? 'Go on' : state.pace === 1 ? 'Faster' : 'Pause', state.pace > 1], ['MAP', 'Map', state.map]];
    list.forEach(([id, words, on], i) => button(id, words, bx + i * (bw + 6), row, bw, on));
    // The big map goes between the page's words and the panel. Where there is no room for that, it goes under the words
    // instead of the panel, and what the panel would offer is a button over it.
    const between = w - edge - pw - headWide - 32, tight = small || between < 380;
    if (state.map && !tight) { const size = Math.min(between, row - 40, 760); map(state, headWide + 16 + (between - size) / 2, Math.max(28, (row - size) / 2), size, true); }
    if (state.map && tight) {
      const size = Math.min(w - 2 * edge, row - head - 60, 760), y = row - 10 - size;
      if (f?.go) button('GO', f.go === 'Travel there' ? `Travel to ${f.title}` : f.go, edge, y - 46, Math.min(w - 2 * edge, 420), true, 40);
      map(state, small ? (w - size) / 2 : edge, y, size, true);
    } else if (f) panel(f, w - edge - pw, top, pw);
  }
  return { paint, facts, told };
}
