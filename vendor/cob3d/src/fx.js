// cob3d's effects: the parts that Star Cob 3D, Column 72 and Ferrite each wrote for
// themselves, kept here so the next page starts where they ended. Each is COBOL on the
// GPU (in cobol/) and a little JavaScript that fills its tables and lays out its passes:
//
//   the film     BRIGHT, BLUR and FINISH: glow round what is brighter than white, the
//                light rolled off as film does, a lens's fringes, the corners darker, grain.
//                createEngine(canvas, { film: true }) puts it after everything else.
//   glows        GLOWS and FLARE: every light that is only light (sparks, shots, engine
//                fire, rings, lamps, steam), thousands in one draw. createGlows().
//   particles    a pool of sparks that fly, fall and fade, drawn as glows. createParticles().
//   the cast     CRAFT: many of each shape in one draw, each turned, sized and painted by a
//                row of a table, and SOLID, a material for them. createCast().
//   shadows      DEPTH and SHADOW: the cast drawn again from the sun, and a material held
//                to it. createShadows(), with createCast's passes({ shadows }).
//
// A page that wants more writes its own pixel program, and COPYs the paragraphs: FILM for
// a FINISH of its own, FLARES for a FLARE with more kinds, SHADOW for any material.

export const FX_PROGRAMS = ['BRIGHT', 'BLUR', 'FINISH', 'GLOWS', 'FLARE', 'CRAFT', 'SOLID', 'DEPTH'];
export const FX_BOOKS = ['FILM', 'FILMWS', 'LOOK', 'SPARKLE', 'FLARES', 'FLARESWS', 'HANDED', 'SUNLIGHT', 'SHADOW', 'SHADOWWS'];

/** How big a picture is declared: the most it can be. The GPU reads only what was drawn. */
export const PICTURE = 4096;
export const ROW = 1024;                         // actors and corners to a row of a table

export const card = lines => lines.map(l => (l.startsWith('*') ? '      ' : '       ') + l).join('\n') + '\n';

/** A picture, as a program reads it: `record`, with PREFIX-R, -G and -B for each pixel. */
export function pictureBook(record, prefix, size = PICTURE, note = `${record}: a picture cob3d draws.`) {
  return card([`* ${note}`, `01 ${record}.`, `   05 ${prefix}-ROW OCCURS ${size} TIMES.`, `      10 ${prefix}-DOT OCCURS ${size} TIMES.`,
    ...['R', 'G', 'B'].map(c => `         15 ${`${prefix}-${c}`.padEnd(16)} COMP-1.`)]);
}

/* ------------------------------------------------------------------ the film */

/** FILMED: whether a material's light goes on to FINISH (1), or is the picture (0). */
export const filmedBook = on => card([`* FILMED: written by cob3d. 1 when FINISH develops the picture.`, `78 FILM-AFTER VALUE ${on ? 1 : 0}.`]);

/** The pictures FINISH reads: the plate, and its glow near (a quarter) and far (a sixteenth). */
export const platesBook = (size = PICTURE) => pictureBook('PLATE', 'PLATE', size, 'PLATES: the picture, and its glow near and far.')
  + pictureBook('GLOW-C', 'GLOW', Math.ceil(size / 4), 'GLOW-C: the glow near.') + pictureBook('GLOW-F', 'WIDE', Math.ceil(size / 16), 'GLOW-F: the glow far.');

/** What the film feels, when the page says nothing. */
export const FEELING = { HURT: 0, FLASH: 0, FADE: 1 };

/** The passes of the film, after everything drawn to PLATE: BRIGHT, a blur across and down at a quarter
 *  and at a sixteenth, then FINISH, onto the screen. `finish` is a FINISH of the page's own. */
export function filmPasses(sources, { size = PICTURE, finish = sources.programs.FINISH, finishFile = 'FINISH.cob' } = {}) {
  const from = (picture, s) => pictureBook(picture, 'FROM', s, 'FROM: the picture this run reads.');
  const way = (picture, s, x, y) => from(picture, s) + card([`78 WAY-X VALUE ${x}.`, `78 WAY-Y VALUE ${y}.`]);
  const q = Math.ceil(size / 4), s16 = Math.ceil(size / 16);
  const bright = sources.programs.BRIGHT, blur = sources.programs.BLUR;
  return [
    { name: 'BRIGHT', pixel: bright, file: 'BRIGHT.cob', to: 'GLOW-A', scale: 0.25, books: { FROM: from('PLATE', size), SHRINK: card(['78 KEEP-ALL VALUE 0.']) } },
    { name: 'ACROSS', pixel: blur, file: 'BLUR.cob', to: 'GLOW-B', scale: 0.25, books: { WAY: way('GLOW-A', q, 1, 0) } },
    { name: 'DOWN', pixel: blur, file: 'BLUR.cob', to: 'GLOW-C', scale: 0.25, books: { WAY: way('GLOW-B', q, 0, 1) } },
    { name: 'SHRINK', pixel: bright, file: 'BRIGHT.cob', to: 'GLOW-D', scale: 0.0625, books: { FROM: from('GLOW-C', q), SHRINK: card(['78 KEEP-ALL VALUE 1.']) } },
    { name: 'WIDE ACROSS', pixel: blur, file: 'BLUR.cob', to: 'GLOW-E', scale: 0.0625, books: { WAY: way('GLOW-D', s16, 1, 0) } },
    { name: 'WIDE DOWN', pixel: blur, file: 'BLUR.cob', to: 'GLOW-F', scale: 0.0625, books: { WAY: way('GLOW-E', s16, 0, 1) } },
    { name: 'FINISH', pixel: finish, file: finishFile, books: { PLATES: platesBook(size) } },
  ];
}

/* ------------------------------------------------------------------ glows */

/** Each kind of glow, as FLARE draws it (a paragraph of FLARES for each). */
export const GLOW = { SPARK: 1, SHOT: 2, RING: 3, TWINKLE: 4, BALL: 5, FLAME: 6, HALO: 7, LANE: 8, BEAM: 9, CLOUD: 10, STAR: 11, PUFF: 12 };

/** GLOWTABLE: room for `room` glows. */
export function glowTableBook(room) {
  const table = (record, row, fields) => [`01 ${record}.`, `   05 ${row} OCCURS ${room} TIMES.`, ...fields.map(f => `      10 ${f.padEnd(18)} COMP-1.`)];
  return card([
    '* GLOWTABLE: written by cob3d. One row for each glow.',
    ...table('GLOW-PLACES', 'GLOW-PLACE', ['GP-X', 'GP-Y', 'GP-Z', 'GP-SIZE']),
    ...table('GLOW-WAYS', 'GLOW-WAY', ['GW-X', 'GW-Y', 'GW-Z', 'GW-LONG']),
    ...table('GLOW-INKS', 'GLOW-INK', ['GI-R', 'GI-G', 'GI-B', 'GI-POWER']),
    ...table('GLOW-KINDS', 'GLOW-KIND', ['GK-KIND', 'GK-LIFE', 'GK-OWN', 'GK-SPARE']),
  ]);
}

/** Glows: fill one row for each light, each frame, and draw them all in one pass, added to the picture.
 *  `pixel` is a FLARE of the page's own, if it has one. */
export function createGlows({ room = 2048 } = {}) {
  const places = new Float32Array(room * 4), ways = new Float32Array(room * 4), inks = new Float32Array(room * 4), kinds = new Float32Array(room * 4);
  const book = glowTableBook(room);
  let n = 0;
  return {
    room, book,
    get count() { return n; },
    /** Empty every row: at the start of a frame. */
    clear() { kinds.fill(0, 0, n * 4); n = 0; },
    /** One glow: a `kind` (GLOW), where, how big, its colour and how bright. `way` and `long` stretch it along a way,
     *  `life` from 0 to 1 is how far through its life it is, `own` a number of its own, and `flat` lays it on the ground. */
    add(kind, at, size = 1, ink = [1, 1, 1], power = 1, { way = null, long = 0, life = 0, own = 0, flat = false } = {}) {
      if (n >= room) return false;
      const i = n++ * 4;
      places[i] = at[0]; places[i + 1] = at[1]; places[i + 2] = at[2]; places[i + 3] = size;
      if (way) { const l = Math.hypot(way[0], way[1], way[2]) || 1; ways[i] = way[0] / l; ways[i + 1] = way[1] / l; ways[i + 2] = way[2] / l; ways[i + 3] = long; }
      else { ways[i] = ways[i + 1] = ways[i + 2] = ways[i + 3] = 0; }
      inks[i] = ink[0]; inks[i + 1] = ink[1]; inks[i + 2] = ink[2]; inks[i + 3] = power;
      kinds[i] = kind; kinds[i + 1] = life; kinds[i + 2] = own; kinds[i + 3] = flat ? 1 : 0;
      return true;
    },
    /** The tables, by COBOL name, for the frame's values. */
    values() { return { 'GLOW-PLACES': places, 'GLOW-WAYS': ways, 'GLOW-INKS': inks, 'GLOW-KINDS': kinds }; },
    /** The pass that draws them: six corners for each row, added to what is there, behind what is nearer. */
    pass(sources, { pixel = sources.programs.FLARE, file = 'FLARE.cob', name = 'GLOWS' } = {}) {
      return { name, vertex: sources.programs.GLOWS, vertexFile: 'GLOWS.cob', pixel, file, books: { GLOWTABLE: book }, count: 6, instances: room, blend: 'add', depth: 'test' };
    },
  };
}

/* ------------------------------------------------------------------ particles */

/** A pool of particles that fly, fall, slow and fade, drawn as glows. Nothing is made or thrown away
 *  while it runs: when the pool is full, a new one takes the place of the oldest. */
export function createParticles({ room = 1024, gravity = [0, -6, 0], drag = 0 } = {}) {
  const at = new Float32Array(room * 3), v = new Float32Array(room * 3), ink = new Float32Array(room * 3);
  const age = new Float32Array(room), life = new Float32Array(room), size = new Float32Array(room), grow = new Float32Array(room),
    power = new Float32Array(room), kind = new Uint8Array(room), weight = new Float32Array(room), slow = new Float32Array(room);
  let next = 0, live = 0;
  return {
    room,
    get count() { return live; },
    /** One particle: where, its speed, for how many seconds, how big (and how much bigger by the end), its colour and brightness. */
    emit({ at: p, v: s = [0, 0, 0], life: l = 1, size: z = 0.3, grow: g = 0, ink: c = [1, 0.8, 0.5], power: w = 2, kind: k = GLOW.SPARK, weight: m = 1, drag: d = drag }) {
      let i = -1;
      for (let t = 0; t < room; t++) { const j = (next + t) % room; if (life[j] <= 0) { i = j; break; } }
      if (i < 0) { i = next; live--; }
      next = (i + 1) % room; live++;
      at.set(p, i * 3); v.set(s, i * 3); ink.set(c, i * 3);
      age[i] = 0; life[i] = l; size[i] = z; grow[i] = g; power[i] = w; kind[i] = k; weight[i] = m; slow[i] = d;
    },
    /** Move every particle on by `dt` seconds. */
    step(dt) {
      for (let i = 0; i < room; i++) {
        if (life[i] <= 0) continue;
        age[i] += dt;
        if (age[i] >= life[i]) { life[i] = 0; live--; continue; }
        const k = Math.exp(-slow[i] * dt), o = i * 3;
        for (let c = 0; c < 3; c++) { v[o + c] = v[o + c] * k + gravity[c] * weight[i] * dt; at[o + c] += v[o + c] * dt; }
      }
    },
    /** Add every live particle to `glows`, the brighter and bigger as its life says. */
    draw(glows) {
      for (let i = 0; i < room; i++) {
        if (life[i] <= 0) continue;
        const t = age[i] / life[i], o = i * 3;
        glows.add(kind[i], [at[o], at[o + 1], at[o + 2]], size[i] * (1 + grow[i] * t), [ink[o], ink[o + 1], ink[o + 2]], power[i] * (1 - t), { life: t, own: (i * 0.618) % 1 });
      }
    },
    clear() { life.fill(0); live = 0; next = 0; },
  };
}

/* ------------------------------------------------------------------ the cast */

const sub = (a, b) => [a[0] - b[0], a[1] - b[1], a[2] - b[2]];
const cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];

/** Shapes as the GPU reads them. `shapes` is { [number]: triangles }, numbers from 1, each triangle
 *  [a, b, c, paint, shade]: three corners anticlockwise seen from outside, the paint number (SOLID's, or a
 *  material's own), and how much light reaches the face (1 for all of it). Shape n's run is SHAPE-RANGE n + 1. */
export function shapeTables(shapes) {
  const kinds = Object.keys(shapes).map(Number).sort((a, b) => a - b);
  if (kinds.some(k => !(k >= 1) || k !== Math.floor(k))) throw new Error('A shape is numbered from 1.');
  const total = kinds.reduce((n, k) => n + shapes[k].length * 3, 0), rows = Math.max(1, Math.ceil(total / ROW));
  const corners = new Float32Array(rows * ROW * 4), faces = new Float32Array(rows * ROW * 4);
  const most = (kinds.at(-1) ?? 0) + 1, ranges = new Float32Array(most * 4), info = {};
  let i = 0;
  for (const k of kinds) {
    const first = i;
    let r = 0;
    for (const [a, b, c, paint = 1, shade = 1] of shapes[k]) {
      const n = cross(sub(b, a), sub(c, a)), l = Math.hypot(...n) || 1;
      for (const p of [a, b, c]) {
        corners.set([p[0], p[1], p[2], paint], i * 4);
        faces.set([n[0] / l, n[1] / l, n[2] / l, shade], i * 4);
        r = Math.max(r, Math.hypot(...p));
        i++;
      }
    }
    ranges.set([first, i - first, r, 0], k * 4);
    info[k] = { first, count: i - first, radius: r };
  }
  return { corners, faces, ranges, rows, kinds: most, info, total };
}

/** SHAPES: every corner of every shape, its face, and each shape's run. */
export function shapesBook(rows, kinds) {
  const table = (record, prefix, fields) => [`01 ${record}.`, `   05 ${prefix}-ROW OCCURS ${rows} TIMES.`, `      10 ${prefix}-COLUMN OCCURS ${ROW} TIMES.`, ...fields.map(f => `         15 ${f.padEnd(20)} COMP-1.`)];
  return card([
    '* SHAPES: written by cob3d from the page\'s shapes. Do not edit.',
    ...table('SHAPE-CORNERS', 'CORNER', ['CORNER-X', 'CORNER-Y', 'CORNER-Z', 'CORNER-PAINT']),
    ...table('SHAPE-FACES', 'FACE', ['FACE-X', 'FACE-Y', 'FACE-Z', 'FACE-SHADE']),
    '01 SHAPE-RANGES.', `   05 SHAPE-RANGE OCCURS ${kinds} TIMES.`,
    ...['RANGE-FIRST', 'RANGE-COUNT', 'RANGE-RADIUS', 'RANGE-SPARE'].map(f => `      10 ${f.padEnd(20)} COMP-1.`),
  ]);
}

/** CAST: who is on the stage, `rows` of a thousand and twenty-four. */
export function castBook(rows) {
  const table = (record, row, actor, fields) => [`01 ${record}.`, `   05 ${row} OCCURS ${rows} TIMES.`, `      10 ${actor} OCCURS ${ROW} TIMES.`, ...fields.map(f => `         15 ${f.padEnd(15)} COMP-1.`)];
  return card([
    '* CAST: written by cob3d. Who is on the stage this frame: for',
    '* each actor, where it is (and how big), how it is turned (a',
    '* quaternion), its paint (and how bright a flash makes it), and',
    '* what it is: its shape, how much it glows, a clock of its own and',
    '* a number of its own. A row whose shape is 0 is empty. Each draw',
    '* takes its run of rows, from FIRST-ACTOR on.',
    ...table('ACTOR-PLACES', 'PLACE-ROW', 'ACTOR-PLACE', ['PLACE-X', 'PLACE-Y', 'PLACE-Z', 'PLACE-SIZE']),
    ...table('ACTOR-TURNS', 'TURN-ROW', 'ACTOR-TURN', ['TURN-X', 'TURN-Y', 'TURN-Z', 'TURN-W']),
    ...table('ACTOR-PAINTS', 'PAINT-ROW', 'ACTOR-PAINT', ['PAINT-R', 'PAINT-G', 'PAINT-B', 'PAINT-FLASH']),
    ...table('ACTOR-MORES', 'MORE-ROW', 'ACTOR-MORE', ['MORE-SHAPE', 'MORE-GLOW', 'MORE-AGE', 'MORE-OWN']),
    '01 FIRST-ACTOR              COMP-1.', '01 SHAPE-NO                 COMP-1.', '01 FOR-SUN                  COMP-1.',
  ]);
}

/** Turns, as quaternions [x, y, z, w]. */
export const turns = {
  about(axis, radians) { const l = Math.hypot(...axis) || 1, s = Math.sin(radians / 2) / l; return [axis[0] * s, axis[1] * s, axis[2] * s, Math.cos(radians / 2)]; },
  /** a, then b. */
  then(a, b) {
    const [bx, by, bz, bw] = a, [ax, ay, az, aw] = b;
    return [aw * bx + ax * bw + ay * bz - az * by, aw * by - ax * bz + ay * bw + az * bx, aw * bz + ax * by - ay * bx + az * bw, aw * bw - ax * bx - ay * by - az * bz];
  },
  /** Yaw about y, then pitch about x, then roll about z, in radians. */
  of(yaw = 0, pitch = 0, roll = 0) { return turns.then(turns.then(turns.about([0, 0, 1], roll), turns.about([1, 0, 0], pitch)), turns.about([0, 1, 0], yaw)); },
  /** A way, turned: what CRAFT does to every corner. */
  apply([qx, qy, qz, qw], [x, y, z]) {
    const cx = qy * z - qz * y + qw * x, cy = qz * x - qx * z + qw * y, cz = qx * y - qy * x + qw * z;
    return [x + 2 * (qy * cz - qz * cy), y + 2 * (qz * cx - qx * cz), z + 2 * (qx * cy - qy * cx)];
  },
};

/** The cast: many of each shape, each a row of CAST, drawn a block at a time.
 *  `blocks` is [{ name, shape, cap, caster }]: a block draws `cap` actors of one shape (or, with shape 0, each
 *  its own shape), and casts shadows if `caster`. When a frame puts more in a block than it has room for, the
 *  ones past its room are left out, and grow() says so after the frame: lay the blocks out again and rebuild. */
export function createCast(shapes, blocks) {
  const tables = shapeTables(shapes), shapeBook = shapesBook(tables.rows, tables.kinds);
  let rows = 0, list = [], places, turnsT, paints, mores, ids = [], need = new Map(), used = new Map(), byName = new Map();
  const most = Math.max(1, ...Object.values(tables.info).map(i => i.count));
  function layout(wanted = new Map()) {
    let first = 0;
    list = blocks.map(b => {
      const want = wanted.get(b.name) ?? 0, cap = Math.max(b.cap ?? 8, want > (b.cap ?? 8) ? Math.ceil((want * 1.4 + 4) / 8) * 8 : 0);
      b.cap = cap;
      const shape = b.shape ?? 0;
      if (shape && !tables.info[shape]) throw new Error(`There is no shape ${shape}.`);
      const out = { name: b.name, shape, cap, first, count: shape ? tables.info[shape].count : most, caster: !!b.caster };
      first += cap;
      return out;
    });
    rows = Math.max(1, Math.ceil(first / ROW)); ids = [];
    places = new Float32Array(rows * ROW * 4); turnsT = new Float32Array(rows * ROW * 4); paints = new Float32Array(rows * ROW * 4); mores = new Float32Array(rows * ROW * 4);
    byName = new Map(list.map(b => [b.name, b]));
  }
  layout();
  return {
    tables,
    get blocks() { return list; },
    get book() { return castBook(rows); },
    /** How many rows of a thousand and twenty-four there are, and how many actors there is room for. */
    get rows() { return rows; }, get room() { const b = list.at(-1); return b ? b.first + b.cap : 0; },
    books() { return { SHAPES: shapeBook, CAST: castBook(rows) }; },
    /** Who is in row `n` of CAST, from 0: its block, where it is, and the `id` it was put with. */
    who(n) { const b = list.find(b => n >= b.first && n < b.first + b.cap); return b && { id: ids[n], block: b.name, at: [places[n * 4], places[n * 4 + 1], places[n * 4 + 2]], size: places[n * 4 + 3] }; },
    /** The tables that never change, for stage.hold: the shapes. */
    held() { return { 'SHAPE-CORNERS': tables.corners, 'SHAPE-FACES': tables.faces, 'SHAPE-RANGES': tables.ranges }; },
    /** Empty every row: at the start of a frame. */
    clear() { mores.fill(0); ids.length = 0; used.clear(); need.clear(); },
    /** Put an actor in `block` (its name), at `at`. `shape` is for a block of shape 0, and `id` is
     *  what engine.pick() says it is: a name, a number or an object of the page's. Returns false if the block is full. */
    put(block, at, { turn = [0, 0, 0, 1], size = 1, tint = [1, 1, 1], flash = 0, glow = 0, age = 0, own = 0, shape, id } = {}) {
      const b = byName.get(block);
      if (!b) throw new Error(`There is no block called ${block}.`);
      need.set(block, (need.get(block) ?? 0) + 1);
      const n = used.get(block) ?? 0;
      if (n >= b.cap) return false;
      used.set(block, n + 1);
      const i = (b.first + n) * 4;
      places[i] = at[0]; places[i + 1] = at[1]; places[i + 2] = at[2]; places[i + 3] = size;
      turnsT[i] = turn[0]; turnsT[i + 1] = turn[1]; turnsT[i + 2] = turn[2]; turnsT[i + 3] = turn[3];
      paints[i] = tint[0]; paints[i + 1] = tint[1]; paints[i + 2] = tint[2]; paints[i + 3] = flash;
      if (id !== undefined) ids[b.first + n] = id;
      mores[i] = shape ?? b.shape; mores[i + 1] = glow; mores[i + 2] = age; mores[i + 3] = own;
      return true;
    },
    /** After a frame: true if a block was too small, and it has been laid out again. Rebuild the passes then. */
    grow() {
      if (!list.some(b => (need.get(b.name) ?? 0) > b.cap)) return false;
      layout(need);
      return true;
    },
    values() { return { 'ACTOR-PLACES': places, 'ACTOR-TURNS': turnsT, 'ACTOR-PAINTS': paints, 'ACTOR-MORES': mores }; },
    /** A pass for each block, in its material (SOLID unless `pixel`), and, with `shadows` from createShadows,
     *  a pass for each block that casts a shadow, into the sun's picture, before them. */
    passes(sources, { pixel = sources.programs.SOLID, file = 'SOLID.cob', shadows = null, books = {} } = {}) {
      const own = { SHAPES: shapeBook, CAST: castBook(rows), ...(shadows ? shadows.books() : noShadows()), ...books }, out = [];
      if (shadows) for (const b of list) if (b.caster) out.push({ name: `SUN ${b.name}`, vertex: sources.programs.CRAFT, vertexFile: 'CRAFT.cob', pixel: sources.programs.DEPTH, file: 'DEPTH.cob', books: own,
        to: 'SUN', scale: shadows.scale, depth: true, cull: 'none', count: b.count, instances: b.cap, values: { 'FIRST-ACTOR': b.first, 'SHAPE-NO': b.shape, 'FOR-SUN': 1 } });
      for (const b of list) out.push({ name: b.name, vertex: sources.programs.CRAFT, vertexFile: 'CRAFT.cob', pixel, file, books: own, depth: true, cull: 'back',
        count: b.count, instances: b.cap, values: { 'FIRST-ACTOR': b.first, 'SHAPE-NO': b.shape, 'FOR-SUN': 0 } });
      return out;
    },
  };
}

/* ------------------------------------------------------------------ shadows */

/** With no shadows, a material that COPYs SHADOW is handed this one: the sun reaches every spot. */
export const noShadows = () => ({ SUNPIC: card(['* SUNPIC: there are no shadows.']), SHADOW: card(['* SHADOW: there are no shadows: the sun is all there.', 'FIND-THE-SHADOW.', '    MOVE 1 TO SUN-LIT.']) });

/** Sun shadows: a box round where the camera looks, seen from the sun, drawn `scale` times the screen's size. */
export function createShadows({ scale = 1.25, deep = 128, size = PICTURE } = {}) {
  const view = new Float32Array(16);
  return {
    scale, deep, view,
    /** SUNPIC: the SUN picture, for the passes that read it. (SHADOW itself is cob3d's own.) */
    books() {
      return { SUNPIC: card(['* SUNPIC: the SUN picture, as a program reads it.', '01 SUN.', `   05 SUN-ROW OCCURS ${size} TIMES.`, `      10 SUN-DOT OCCURS ${size} TIMES.`,
        '         15 SUN-D           COMP-1.', '         15 SUN-E           COMP-1.', '         15 SUN-F           COMP-1.']) };
    },
    /** SUNLIGHT's values: an orthographic box round `centre`, `reach` across (as the screen is shaped), looking down
     *  the sun's light, which comes from `toward`. */
    values({ centre = [0, 0, 0], toward = [0, 1, 0], reach = 40, aspect = 1, on = true } = {}) {
      const tl = Math.hypot(...toward) || 1, t0 = toward.map(x => x / tl), f = t0.map(x => -x), up = Math.abs(f[1]) > 0.99 ? [0, 0, 1] : [0, 1, 0];
      let r = cross(f, up); const rl = Math.hypot(...r); r = r.map(x => x / rl);
      const u = cross(r, f), back = deep / 2 - 4, eye = centre.map((x, k) => x + t0[k] * back), hw = reach * Math.sqrt(aspect), hh = reach / Math.sqrt(aspect), far = deep - 4;
      const dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
      const V = [r, u, f.map(x => -x)], t = [-dot(r, eye), -dot(u, eye), dot(f, eye)];
      const sx = 1 / hw, sy = 1 / hh, sz = -2 / far, tz = -1;
      for (let col = 0; col < 3; col++) { view[col * 4] = V[0][col] * sx; view[col * 4 + 1] = V[1][col] * sy; view[col * 4 + 2] = V[2][col] * sz; view[col * 4 + 3] = 0; }
      view[12] = t[0] * sx; view[13] = t[1] * sy; view[14] = t[2] * sz + tz; view[15] = 1;
      return { 'SUN-VIEW': view, 'SUN-AT-X': centre[0], 'SUN-AT-Y': centre[1], 'SUN-AT-Z': centre[2], 'SUN-TOWARD-X': t0[0], 'SUN-TOWARD-Y': t0[1], 'SUN-TOWARD-Z': t0[2],
        'SUN-DEEP': deep, 'SUN-SCALE': scale, 'SHADOWS-ON': on ? 1 : 0 };
    },
  };
}
