// The camera, moved by what createInput heard: circling a point, flying, or walking.
//
//   const controls = createControls(engine, { kind: 'fly' });
//   each frame:  controls.step(input.poll(), dt, { over: ink.at(now.x, now.y) !== null });
//
// It says where the camera should be, and SCENE eases it there.

const RADIANS = Math.PI / 180, KINDS = ['orbit', 'fly', 'walk'];

/** `kind` is 'orbit' (drag to circle, wheel or pinch to come closer), 'fly' (drag to look, W A S D or the arrows to go where you
 *  look, Q and E or Space for down and up, Shift for faster, the wheel or a pinch for touch) or 'walk' (the same, but feet stay
 *  on the ground: `floor(x, z)` is how high that is, and `eye` how high the eye is over it). `near` and `far` are how close to and how
 *  far from what it circles the camera may come. */
export function createControls(engine, { kind = 'orbit', turn = 0.3, speed = 8, near = 1, far = 1000, eye = 1.7, floor = () => 0 } = {}) {
  const L = engine.L;
  let mine = true, idle = Infinity, drift = L.CAMERA_DRIFT;

  /** Where the camera wants to look, as a way of length 1. */
  function ahead() {
    const y = L.WANT_YAW * RADIANS, p = L.WANT_PITCH * RADIANS;
    return [-Math.cos(p) * Math.sin(y), -Math.sin(p), -Math.cos(p) * Math.cos(y)];
  }
  function become(next, options = {}) {
    if (!KINDS.includes(next)) throw new Error(`There is no camera called ${next}. Use ${KINDS.join(', ')}.`);
    kind = next;
    if (kind === 'orbit') {
      // Without something to circle, the point it was looking at.
      const { lookAt = [L.LOOK_X, L.LOOK_Y, L.LOOK_Z], distance = L.WANT_DISTANCE } = options;
      engine.camera({ lookAt, distance });
    } else if (!L.CAMERA_KIND) engine.camera({ free: true });
  }
  become(kind);

  /** Move by a frame: `now` is input.poll()'s, `dt` its seconds. With `over`, the pointer is on something of the page's own, so a
   *  press there isn't the camera's until it is let go. */
  function step(now, dt, { over = false } = {}) {
    if (now.pressed) mine = !over;
    const dragged = mine && (now.dx || now.dy), wheel = over ? 0 : now.wheel, pinch = mine ? now.pinch : 1, two = now.fingers > 1;
    if (dragged && !(two && kind !== 'orbit')) { L.WANT_YAW -= now.dx * turn; L.WANT_PITCH += now.dy * turn; }
    if (kind === 'orbit') {
      if (wheel || pinch !== 1) L.WANT_DISTANCE = Math.min(far, Math.max(near, L.WANT_DISTANCE * Math.exp(wheel * 0.001) / pinch));
      // It drifts until someone takes hold, and again when they have let it be for a while.
      if (dragged || wheel || pinch !== 1 || (now.down && mine)) { if (idle >= 4) drift = L.CAMERA_DRIFT; idle = 0; L.CAMERA_DRIFT = 0; }
      else if (idle < 4 && (idle += dt) >= 4) L.CAMERA_DRIFT = drift;
      return;
    }
    const a = ahead(), flat = Math.hypot(a[0], a[2]) || 1, side = [-a[2] / flat, 0, a[0] / flat], way = kind === 'walk' ? [a[0] / flat, 0, a[2] / flat] : a;
    const go = now.axis(['KeyS', 'ArrowDown'], ['KeyW', 'ArrowUp']), across = now.axis(['KeyA', 'ArrowLeft'], ['KeyD', 'ArrowRight']);
    const lift = kind === 'fly' ? now.axis(['KeyQ'], ['KeyE', 'Space']) : 0, long = Math.hypot(go, across, lift) || 1;
    const fast = speed * dt * (now.key('ShiftLeft') || now.key('ShiftRight') ? 4 : 1) / long;
    // The wheel and two fingers go forward and back; two fingers dragged go across, and up and down.
    const push = -wheel * speed * 0.004 + Math.log(pinch) * speed * 1.5, slide = two && mine ? speed * 0.01 : 0;
    const f = go * fast + push, s = across * fast - now.dx * slide, u = lift * fast + (kind === 'fly' ? now.dy * slide : 0);
    L.WANT_AT_X += way[0] * f + side[0] * s; L.WANT_AT_Z += way[2] * f + side[2] * s; L.WANT_AT_Y += way[1] * f + u;
    if (kind === 'walk') L.WANT_AT_Y = floor(L.WANT_AT_X, L.WANT_AT_Z) + eye;
  }
  return { step, become, get kind() { return kind; }, get speed() { return speed; }, set speed(v) { speed = v; } };
}
