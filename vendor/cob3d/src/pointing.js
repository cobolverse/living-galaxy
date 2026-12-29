// From the world to the screen and back: PIN says where a point of the world is on the
// screen, and PICK which actor is under the pointer. Both are COBOL, on the CPU, and read
// the VIEW that SCENE made for the frame, so they agree with what the GPU draws.
import { compile } from '../vendor/cobgl/src/cobgl.js';

const run = (source, books, file) => new Function(compile(source, { target: 'js', books, file }).code)();

// The JavaScript target keeps an array for each field of a table: take one apart into them.
function unweave(L, names, table) {
  names.forEach((name, f) => { const a = L[name], n = Math.min(a.length, Math.floor(table.length / 4)); for (let i = 0; i < n; i++) a[i] = table[i * 4 + f]; });
}
const VIEW = ['VIEW_X', 'VIEW_Y', 'VIEW_Z', 'VIEW_W'];

/** pin() and pick() for the scene whose LINKAGE SECTION is `scene`. */
export function createPointing(sources, scene) {
  let pinner = null;
  const pickers = new WeakMap();
  const look = L => { for (const v of VIEW) for (let c = 0; c < 4; c++) L[v][c] = scene[v][c]; };

  function pin(point, [w, h]) {
    pinner ??= run(sources.programs.PIN, sources.books, 'PIN.cob');
    const { L, RUN } = pinner;
    look(L); [L.POINT_X, L.POINT_Y, L.POINT_Z] = point; RUN();
    const ahead = L.PINNED_DEEP > 0;
    return { x: (L.PINNED_X + 1) / 2 * w, y: (1 - L.PINNED_Y) / 2 * h, deep: L.PINNED_DEEP, ahead, inside: ahead && Math.abs(L.PINNED_X) <= 1 && Math.abs(L.PINNED_Y) <= 1 };
  }

  function pick(cast, x, y, [w, h], { slack = 0 } = {}) {
    let p = pickers.get(cast);
    // A cast that grew has more rows, and the program says how many.
    if (!p || p.rows !== cast.rows) {
      pickers.set(cast, p = { ...run(sources.programs.PICK, { ...sources.books, ...cast.books() }, 'PICK.cob'), rows: cast.rows });
      const held = cast.held();
      unweave(p.L, ['CORNER_X', 'CORNER_Y', 'CORNER_Z', 'CORNER_PAINT'], held['SHAPE-CORNERS']);
      unweave(p.L, ['RANGE_FIRST', 'RANGE_COUNT', 'RANGE_RADIUS', 'RANGE_SPARE'], held['SHAPE-RANGES']);
    }
    const { L, RUN } = p, now = cast.values();
    unweave(L, ['PLACE_X', 'PLACE_Y', 'PLACE_Z', 'PLACE_SIZE'], now['ACTOR-PLACES']);
    unweave(L, ['TURN_X', 'TURN_Y', 'TURN_Z', 'TURN_W'], now['ACTOR-TURNS']);
    unweave(L, ['MORE_SHAPE', 'MORE_GLOW', 'MORE_AGE', 'MORE_OWN'], now['ACTOR-MORES']);
    look(L);
    L.EYE_X = scene.EYE_X; L.EYE_Y = scene.EYE_Y; L.EYE_Z = scene.EYE_Z;
    L.POINTER_X = x / w * 2 - 1; L.POINTER_Y = 1 - y / h * 2; L.ACTOR_TOTAL = cast.room;
    L.SLACK = slack * 2 / h * Math.tan(scene.CAMERA_FOV * Math.PI / 360);
    RUN();
    if (!L.HIT_ACTOR) return null;
    const d = L.HIT_DISTANCE;
    return { ...cast.who(L.HIT_ACTOR - 1), distance: d, point: [scene.EYE_X + L.RAY_X * d, scene.EYE_Y + L.RAY_Y * d, scene.EYE_Z + L.RAY_Z * d] };
  }
  return { pin, pick };
}
