// vessel-hull.js: the Soma Machine's hull, the round sub (ship.js's, ISS-145), as wire polylines: pure, no three.js, so
// the vessel page and the MAIN MENU's live vessel draw the same ship (ship.js re-exports radiusAt, finOutlines,
// hullLines for its check). A body of revolution along z, about 4 long, nose at +z: canopy, three fins, the tail's ring.
export const seeded = seed => { let s = seed >>> 0; return () => (s = (Math.imul(s, 1664525) + 1013904223) >>> 0) / 4294967296; };

// ---------------------------------------------------------------- the hull: a body of revolution along z
export const LENGTH = 4.0;
// the radius along the hull, u from the nose (0) to the tail (1): a rounded nose, a full middle, a tapered tail
export function radiusAt(u) {
  const nose = Math.sqrt(Math.max(0, 1 - ((0.18 - Math.min(u, 0.18)) / 0.18) ** 2));
  const tail = u > 0.55 ? 1 - 0.78 * ((u - 0.55) / 0.45) ** 1.6 : 1;
  return 0.62 * nose * tail;
}
export const zAt = u => LENGTH / 2 - u * LENGTH;

// the canopy: a bubble on top, a third of the way back
export const CANOPY = { u: 0.3, r: 0.42, lift: 0.42 };
// the fins and the tail's ring
export const FINS = [0, (2 * Math.PI) / 3, (4 * Math.PI) / 3].map(a => a + Math.PI / 2);
export const RING = { u: 0.93, r: 0.42, w: 0.16 };
// a fin's four corners: the root along the hull, the tip swept back
export function finOutlines() {
  return FINS.map(a => {
    const P = (u, h) => { const r = radiusAt(u) + h; return [r * Math.cos(a), r * Math.sin(a), zAt(u)]; };
    return [P(0.72, 0), P(0.84, 0.55), P(0.97, 0.5), P(0.97, 0)];
  });
}

// Lines: a list of polylines, each with its kind; every vertex knows its line and how far along it it is (0 to 1)
export function hullLines(density = 32, sketch = 0) {
  const rand = seeded(1234);
  const lines = [];
  const meridians = Math.max(6, Math.round(density));
  const rings = Math.max(6, Math.round(density * 0.9));
  const N = 96;
  const jitter = () => (rand() - 0.5) * 0.04 * sketch;
  const strokes = 1 + Math.round(2 * sketch);
  // a sketched stroke wobbles off the line and stops short of its ends, as a hand's does
  const push = (pts, kind) => {
    for (let k = 0; k < strokes; k++) {
      const off = k === 0 ? 0 : 1;
      const trim = off ? Math.floor(rand() * 0.15 * pts.length) : 0;
      const keep = pts.slice(trim, pts.length - (off ? Math.floor(rand() * 0.15 * pts.length) : 0));
      if (keep.length < 2) continue;
      const dx = jitter(), dy = jitter(), dz = jitter();
      lines.push({ kind, pts: keep.map(p => [p[0] + off * (dx + jitter() * 0.3), p[1] + off * (dy + jitter() * 0.3), p[2] + off * (dz + jitter() * 0.3)]) });
    }
  };
  for (let j = 0; j < meridians; j++) {
    const a = (j / meridians) * Math.PI * 2;
    const pts = [];
    for (let i = 0; i <= N; i++) {
      const u = i / N, r = radiusAt(u);
      pts.push([r * Math.cos(a), r * Math.sin(a), zAt(u)]);
    }
    push(pts, 'meridian');
  }
  for (let i = 1; i < rings; i++) {
    const u = i / rings, r = radiusAt(u);
    if (r < 0.01) continue;
    const pts = [];
    for (let j = 0; j <= 64; j++) {
      const a = (j / 64) * Math.PI * 2;
      pts.push([r * Math.cos(a), r * Math.sin(a), zAt(u)]);
    }
    push(pts, 'ring');
  }
  // the canopy: a dome's latitudes and longitudes
  const c = [0, radiusAt(CANOPY.u) * 0.55 + CANOPY.lift * 0.4, zAt(CANOPY.u)];
  const lat = Math.max(4, Math.round(density / 4));
  for (let k = 1; k <= lat; k++) {
    const t = (k / lat) * (Math.PI / 2), rr = CANOPY.r * Math.sin(t), y = CANOPY.r * Math.cos(t);
    const pts = [];
    for (let j = 0; j <= 48; j++) {
      const a = (j / 48) * Math.PI * 2;
      pts.push([c[0] + rr * Math.cos(a), c[1] + y * 0.85, c[2] + rr * Math.sin(a)]);
    }
    push(pts, 'canopy');
  }
  for (let j = 0; j < Math.max(6, Math.round(density / 3)); j++) {
    const a = (j / Math.max(6, Math.round(density / 3))) * Math.PI * 2;
    const pts = [];
    for (let k = 0; k <= 24; k++) {
      const t = (k / 24) * (Math.PI / 2);
      pts.push([c[0] + CANOPY.r * Math.sin(t) * Math.cos(a), c[1] + CANOPY.r * Math.cos(t) * 0.85, c[2] + CANOPY.r * Math.sin(t) * Math.sin(a)]);
    }
    push(pts, 'canopy');
  }
  // three fins at the tail: outlines and a few ribs
  for (const [p0, p1, p2, p3] of finOutlines()) {
    push([p0, p1, p2, p3], 'fin');
    const ribs = Math.max(2, Math.round(density / 10));
    const mix = (a, b, f) => a.map((v, i) => v + (b[i] - v) * f);
    for (let k = 1; k < ribs; k++) push([mix(p0, p3, k / ribs), mix(p1, p2, k / ribs)], 'fin');
  }
  // the ring round the tail (a shroud): two circles and their struts
  for (const du of [-RING.w / 2, RING.w / 2]) {
    const pts = [];
    for (let j = 0; j <= 64; j++) {
      const a = (j / 64) * Math.PI * 2;
      pts.push([(radiusAt(RING.u) + RING.r) * Math.cos(a), (radiusAt(RING.u) + RING.r) * Math.sin(a), zAt(RING.u + du * 0.25)]);
    }
    push(pts, 'ring');
  }
  return lines;
}
