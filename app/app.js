// The page: one canvas, one poll of the input and one step of the clock for all of it. COBOL makes the galaxy, keeps its
// history and finds the way (sim.js), cob3d draws it (scene.js), and cobgl's overlay draws over it (panels.js).
import { createEngine, loadSources, createInput, createLoop, createOverlay, createFont, createControls } from '../vendor/cob3d/src/cob3d.js';
import { createGalaxy, loadCobol } from './sim.js';
import { createScene } from './scene.js';
import { createPanels } from './panels.js';

const el = id => document.getElementById(id), canvas = el('view'), said = el('said'), q = new URLSearchParams(location.search);
const PACES = [0, 1, 8], BEGIN = 240;                       // years a second, and the year a visitor comes in

async function start() {
  if (!document.createElement('canvas').getContext('webgl2')) throw new Error('This browser has no WebGL 2, so there is no GPU here for the COBOL to run on.');
  const [sources, cobol] = await Promise.all([loadSources(), loadCobol(), document.fonts.load('700 16px Unbounded'), document.fonts.load('400 16px Plex')]);
  const seed = Math.abs(Math.trunc(Number(q.get('seed') ?? 88))) % 1_000_000 || 88, galaxy = createGalaxy(cobol, seed);
  const engine = await createEngine(canvas, { sources, ground: false, sky: false, film: true });
  const scene = createScene(sources, cobol, galaxy), input = createInput(canvas, { grab: ['Space', 'ArrowUp', 'ArrowDown', 'ArrowLeft', 'ArrowRight'] });
  const ink = createOverlay({ room: 4096, fonts: { BODY: createFont({ family: 'Plex, sans-serif' }), TITLE: createFont({ family: 'Unbounded, sans-serif', weight: 700 }) } });
  engine.stage.hold({ ...scene.held(), ...ink.held() });
  engine.build([...scene.passes(), ink.pass()]);
  const L = engine.L, panels = createPanels(ink, engine, galaxy), controls = createControls(engine, { near: 1.2, far: 230, speed: 9 });
  const state = { view: 'GALAXY', here: galaxy.homes[0], selected: 0, world: 0, sun: false, hot: null, route: null, travel: null, map: false, flying: false, pace: 1, news: [],
    owed: 0, look: [0, 0, 0], lag: [0, 0, 0], after: '', swap: null, engine, galaxy, scene, ink, controls, input };

  function live() { state.news = [...galaxy.live().reverse(), ...state.news].slice(0, 6); if (state.selected && !state.travel) findWay(); }
  function findWay() { state.route = state.selected && state.selected !== state.here ? galaxy.route(state.here, state.selected) : null; }
  while (galaxy.year < BEGIN) state.news = [...galaxy.live().reverse(), ...state.news].slice(0, 6);

  const narrow = () => { const [w, h] = engine.size; return Math.max(1, h / w * 0.8); };      // a tall screen has to stand further back
  const wide = () => Math.min(100, scene.reach(state.here) * 1.55 + 8);                    // to see all of a star's worlds
  function orbit(distance, more = {}) { state.flying = false; controls.become('orbit', { lookAt: state.look, distance: distance * narrow() }); engine.camera(more); }
  // The panel is drawn, so what it says is also written where a screen reader finds it.
  const say = (text, facts = null) => { said.textContent = text; el('more').textContent = facts ? facts.rows.map(r => r.join(': ')).join('. ') : ''; };

  function select(n) {
    if (state.travel) return;
    state.selected = n; findWay();
    if (!n) { say('Nothing is chosen.'); return; }
    const f = panels.facts(state), s = galaxy.star(n);
    say(`${s.name}: ${f.what}.`, f);
    if (!state.map) orbit(26);
  }
  function choose(id) {
    state.world = id?.startsWith('WORLD ') ? Number(id.slice(6)) : 0; state.sun = id === 'SUN';
    const f = panels.facts(state);
    say(f ? `${f.title}: ${f.what}.` : 'Nothing is chosen.', f);
    const it = id && scene.where.get(id);
    if (!it) { orbit(wide()); return; }
    orbit(it.size * (it.sun ? 5 : 6.5));
    if (it.world) {                                          // come round to the side the light is on, the short way
      const yaw = Math.atan2(-it.at[0], -it.at[2]) * 180 / Math.PI + 55;
      engine.camera({ yaw: L.WANT_YAW + ((yaw - L.WANT_YAW) % 360 + 540) % 360 - 180, pitch: 14 });
    }
  }
  /** Fade out, change what is drawn, and fade in. */
  function become(change) { if (!state.swap) state.swap = { change, gone: 0, done: false }; }
  function enter() {
    if (state.travel || state.view === 'SYSTEM') return;
    become(() => {
      state.view = 'SYSTEM'; state.world = 0; state.sun = false; state.map = false; state.selected = 0; state.route = null; state.lag = state.look = [0, 0, 0]; state.after = 'SYSTEM';
      controls.become('orbit', { lookAt: [0, 0, 0], distance: wide() * narrow() }); state.flying = false; engine.camera({ yaw: 28, pitch: 20, now: true });
      const s = galaxy.star(state.here); say(`At ${s.name}, with ${s.worlds} ${s.worlds === 1 ? 'world' : 'worlds'}. Click one.`);
    });
  }
  function leave() {
    if (state.view !== 'SYSTEM') return;
    become(() => {
      state.view = 'GALAXY'; state.world = 0; state.sun = false; state.selected = state.here; findWay();
      state.look = galaxy.at(state.here); state.lag = [0, 0, 0]; state.after = `STAR ${state.here}`;
      controls.become('orbit', { lookAt: state.look, distance: 34 * narrow() }); state.flying = false; engine.camera({ pitch: 30, now: true });
      say('Over the galaxy. Click a star.');
    });
  }
  function depart() {
    if (state.travel || !state.route) return;
    const { stops, far } = state.route, a = galaxy.at(stops[0]);
    state.travel = { stops, leg: 0, done: 0, at: a, way: [0, 0, 1], hurry: Math.max(1, (stops.length * 0.55 + far * 0.055) / 11) };
    state.map = false; orbit(15, { pitch: 22 }); say(`On the way to ${galaxy.names[stops.at(-1)]}.`);
  }
  function sail(step) {
    const v = state.travel, [a, b] = [v.stops[v.leg], v.stops[v.leg + 1]].map(galaxy.at), far = Math.hypot(...b.map((p, i) => p - a[i]));
    v.done += step * v.hurry / (0.55 + far * 0.055);
    if (v.done >= 1) {
      v.done = 0; v.leg++;
      if (v.leg + 1 >= v.stops.length) { state.here = v.stops.at(-1); state.travel = null; state.selected = state.here; state.route = null; enter(); return; }
    }
    const f = galaxy.fly(...[v.stops[v.leg], v.stops[v.leg + 1]].map(galaxy.at), 0.6, v.done);
    v.at = f.at; v.way = f.way;
  }
  function press(id) {
    if (id === 'GO') { const n = state.selected; if (n === state.here) enter(); else depart(); }
    else if (id === 'ENTER') enter();
    else if (id === 'LEAVE') leave();
    else if (id === 'FLY') { if (state.flying) back(); else if (!state.travel) { state.flying = true; controls.become('fly'); } }
    else if (id === 'PACE') { state.pace = PACES[(PACES.indexOf(state.pace) + 1) % PACES.length]; say(state.pace ? `${state.pace} ${state.pace === 1 ? 'year' : 'years'} a second.` : 'Time stands still.'); }
    else if (id === 'MAP' || id === 'MAP CLOSE') state.map = !state.map;
    else if (id === 'CLOSE') { if (state.view === 'GALAXY') select(0); else choose(null); }
    else if (id?.startsWith('AT ')) go(Number(id.slice(3)));
  }
  /** Back from flying, to circling what is chosen. */
  function back() { if (state.view === 'GALAXY') { orbit(state.selected ? 26 : 120); } else orbit(wide()); state.after = 'FLOWN'; }
  /** Choose a star from anywhere: near a star, the galaxy comes back first. */
  function go(n) {
    if (state.view === 'GALAXY') { select(n); return; }
    leave(); const swap = state.swap;
    if (swap) { const was = swap.change; swap.change = () => { was(); select(n); }; }
  }
  Object.assign(state, { select, choose, enter, leave, depart, press, go });

  function draw({ seconds, step }) {
    const t = seconds + 3, now = input.poll(), [w, h] = engine.size, over = now.inside || now.clicked ? ink.at(now.x, now.y) : null;
    if (state.pace) for (state.owed += step * state.pace; state.owed >= 1; state.owed--) live();
    if (now.hit('Escape')) { if (state.map) state.map = false; else if (state.flying) back(); else if (state.view === 'SYSTEM') { if (state.world || state.sun) choose(null); else leave(); } else select(0); }
    if (now.hit('Enter')) press(state.view === 'GALAXY' ? 'GO' : 'LEAVE');
    for (const [key, id] of [['KeyM', 'MAP'], ['KeyF', 'FLY'], ['KeyP', 'PACE']]) if (now.hit(key)) press(id);
    if (now.hit('KeyN') && state.view === 'GALAXY') { const list = galaxy.lanes(state.here).map(l => l.to); select(list[(list.indexOf(state.selected) + 1) % list.length]); }
    if (state.view === 'SYSTEM') for (let i = 1; i <= 7; i++) if (now.hit(`Digit${i}`) && i <= galaxy.star(state.here).worlds) choose(`WORLD ${i}`);
    if (state.travel && step) sail(step);
    let fade = 1;
    if (state.swap) {
      const s = state.swap; s.gone += step;
      if (!s.done && s.gone > 0.35) { s.done = true; s.change(); s.gone = 0.35; }
      fade = s.done ? Math.min(1, (s.gone - 0.35) / 0.5) : 1 - s.gone / 0.35;
      if (s.done && s.gone > 0.85) state.swap = null;
    }
    controls.step(now, step, { over: over !== null || state.map });

    const eye = [L.EYE_X, L.EYE_Y, L.EYE_Z], values = scene.frame(state.view, t, { eye, part: state.owed % 1, hot: state.hot, selected: state.selected, here: state.here, route: state.travel ? null : state.route, me: state.travel });
    // The camera circles what is chosen, and glides from one thing to the next.
    if (!state.flying) {
      const id = state.view === 'GALAXY' ? (state.travel ? 'ME' : state.selected ? `STAR ${state.selected}` : '') : state.world ? `WORLD ${state.world}` : state.view;
      const to = scene.where.get(id)?.at ?? [0, 0, 0], k = step ? 1 - Math.exp(-(state.travel ? 7 : 4) * step) : 0;
      if (state.after !== id) { state.lag = state.look.map((v, i) => v - to[i]); state.after = id; }
      state.lag = state.lag.map(v => v * (1 - k)); state.look = to.map((v, i) => v + state.lag[i]);
      [L.LOOK_X, L.LOOK_Y, L.LOOK_Z] = state.look;
    } else state.look = [L.LOOK_X, L.LOOK_Y, L.LOOK_Z];

    engine.begin(t);
    const free = over === null && !state.map && !state.travel && !now.dragging;
    const on = free && (now.inside || now.clicked) ? engine.pick(scene.cast, now.x, now.y, { slack: now.kind === 'touch' ? 24 : 10 })?.id ?? null : null;
    state.hot = on ?? (over?.startsWith('AT ') ? `STAR ${over.slice(3)}` : null);
    if (now.clicked && !state.swap) {
      if (over !== null) { if (state.map && over === 'MAP' && now.y < h) press('MAP'); else press(over); }
      else if (state.map) state.map = false;
      else if (on?.startsWith('STAR ')) { const n = Number(on.slice(5)); if (n === state.selected && n === state.here) enter(); else select(n); }
      else if (on === 'SUN' || on?.startsWith('WORLD ')) choose(on);
      else if (on) { const it = scene.where.get(on); say(`${it.name}: ${it.what}.`); }
    }
    canvas.style.cursor = on || (over !== null && !['PANEL', 'BIG MAP'].includes(over)) ? 'pointer' : '';
    const head = document.querySelector('.top'), foot = document.querySelector('.bottom');
    panels.paint(state, scene.where, { w, h, head: head.offsetHeight, headWide: head.offsetWidth, foot: h - foot.offsetHeight - 6 });
    engine.end({ ...values, ...ink.values(), FADE: fade });
  }
  state.draw = draw;

  el('stars').append(...galaxy.names.slice(1).toSorted().map(n => Object.assign(document.createElement('option'), { value: n })));
  el('find').addEventListener('submit', e => { e.preventDefault(); const n = galaxy.find(el('name').value); if (n) { go(n); el('name').blur(); } else say(`There is no star called ${el('name').value || 'that'} in this galaxy.`); });
  el('another').addEventListener('click', () => { location.search = `?seed=${1 + Math.floor(Math.random() * 999_998)}`; });
  el('seed').textContent = `Galaxy ${seed}`;

  engine.camera({ lookAt: [0, 0, 0], yaw: 24, pitch: 34, distance: 150 * narrow(), fov: 42, near: 0.1, far: 900, drift: 1.1, ease: 3, now: true });
  const named = galaxy.find(q.get('star') ?? '');
  if (named) { state.here = named; state.selected = named; }
  say(`Year ${galaxy.year}. Choose a star to travel to, or look round this one.`);
  if (q.has('still')) { state.pace = 0; draw({ seconds: Number(q.get('still')) || 0, step: 0 }); }
  else { state.loop = createLoop(draw); state.loop.start(); }
  window.galaxy = state; window.cob3d = engine;
}
start().catch(e => { console.error(e); said.textContent = e.message; said.classList.add('bad'); window.cob3dError = e.message; });
