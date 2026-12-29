// The shapes the cast is made of: triangles of [a, b, c, paint, shade], anticlockwise from outside. The paint number is
// PLANET's. Ball and ring are as in cob3d's star system.

/** A ball of radius 1. */
export function ball(paint, across = 32, down = 18) {
  const p = (i, j) => { const a = i / across * Math.PI * 2, b = j / down * Math.PI; return [Math.sin(b) * Math.sin(a), Math.cos(b), Math.sin(b) * Math.cos(a)]; }, out = [];
  for (let j = 0; j < down; j++) for (let i = 0; i < across; i++) {
    const [a, b, c, d] = [p(i, j), p(i, j + 1), p(i + 1, j + 1), p(i + 1, j)];
    if (j < down - 1) out.push([a, b, c, paint, 1]);
    if (j > 0) out.push([a, c, d, paint, 1]);
  }
  return out;
}

/** A flat ring, both its sides. */
export function ring(inner, outer, paint, across = 72) {
  const p = (i, r) => { const a = i / across * Math.PI * 2; return [Math.sin(a) * r, 0, Math.cos(a) * r]; }, out = [];
  for (let i = 0; i < across; i++) {
    const [a, b, c, d] = [p(i, inner), p(i, outer), p(i + 1, outer), p(i + 1, inner)];
    out.push([a, b, c, paint, 1], [a, c, d, paint, 1], [a, c, b, paint, 1], [a, d, c, paint, 1]);
  }
  return out;
}

/** A prism along z: a cross-section, [[x, y], ...] anticlockwise seen from +z, at each of [[z, size, up], ...], front last. */
function hull(section, stations, paint) {
  const at = ([z, s, up = 0]) => section.map(([x, y]) => [x * s, y * s + up, z]), out = [], n = section.length;
  for (let k = 0; k + 1 < stations.length; k++) {
    const [a, b] = [at(stations[k]), at(stations[k + 1])];
    for (let i = 0; i < n; i++) { const j = (i + 1) % n; out.push([a[i], a[j], b[j], paint, 1], [a[i], b[j], b[i], paint, 1]); }
  }
  const [back, front] = [at(stations[0]), at(stations.at(-1))];
  for (let i = 1; i + 1 < n; i++) { out.push([back[0], back[i + 1], back[i], paint, 0.6]); out.push([front[0], front[i], front[i + 1], paint, 1]); }
  return out;
}
const moved = (list, x, y) => list.map(([a, b, c, p, s]) => [...[a, b, c].map(v => [v[0] + x, v[1] + y, v[2]]), p, s]);

/** A freighter, its nose along +z: a spine, a bridge, and a pod of cargo and an engine on each side. */
export function freighter(paint = 1) {
  const eight = Array.from({ length: 8 }, (_, i) => { const a = (i + 0.5) * Math.PI / 4; return [Math.cos(a), Math.sin(a)]; });
  return [
    ...hull(eight, [[-1.1, 0.2], [0.7, 0.26], [1.3, 0.2], [1.75, 0.05]], paint),
    ...hull([[1, 0], [0, 0.6], [-1, 0]], [[0.1, 0.16, 0.2], [0.5, 0.2, 0.22], [0.95, 0.05, 0.22]], paint),
    ...[-1, 1].flatMap(s => [...moved(hull(eight, [[-0.7, 0.2], [-0.6, 0.29], [0.35, 0.29], [0.5, 0.17]], paint), s * 0.56, 0),
      ...moved(hull(eight, [[-1.5, 0.17], [-1.15, 0.13], [-0.7, 0.13]], paint), s * 0.56, 0)]),
  ];
}
