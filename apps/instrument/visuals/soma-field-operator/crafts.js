// crafts.js: THE SCI-FI THEME's crafts (ISS-158; the author, 9 Dec: "plane->car->sub->mole->microscope", Thunderbirds'
// Mole, The Spy Who Loved Me's car, The Man with the Golden Gun's car that becomes a plane, Blake's 7's three-hulled
// ship, the station). One craft per medium (the state of matter a level's vessel moves through: registry/levels
// `medium:`); in space the craft grows with the scale (a rocket, a ship, a station). Each craft is wire polylines in
// the hull's frame (vessel-forms.js: about 4 long along z, the nose at +z), so the cockpit draws it as it draws a
// level's own body. Pure: no three.js, checked in Node. Interpretive: pictures of a machine, not models of one.

const TAU = Math.PI * 2;
const range = (n, f) => Array.from({ length: n }, (_, i) => f(i, n));
const ring = (z, rx, ry = rx, y0 = 0, n = 32) => range(n + 1, i => [Math.cos((i / n) * TAU) * rx, y0 + Math.sin((i / n) * TAU) * ry, z]);
const ringX = (x, y, z, r, n = 24) => range(n + 1, i => [x, y + Math.cos((i / n) * TAU) * r, z + Math.sin((i / n) * TAU) * r]);
const along = (prof, n = 8) => range(n, k => prof.map(([z, r]) => { const a = (k / n) * TAU; return [Math.cos(a) * r, Math.sin(a) * r, z]; }));
const box = (x0, x1, y0, y1, z0, z1) => [
  [[x0, y0, z0], [x1, y0, z0], [x1, y1, z0], [x0, y1, z0], [x0, y0, z0]],
  [[x0, y0, z1], [x1, y0, z1], [x1, y1, z1], [x0, y1, z1], [x0, y0, z1]],
  [[x0, y0, z0], [x0, y0, z1]], [[x1, y0, z0], [x1, y0, z1]], [[x1, y1, z0], [x1, y1, z1]], [[x0, y1, z0], [x0, y1, z1]],
];
// a body of revolution: rings along its profile [z, r] and lines along it
const hull = prof => [...prof.map(([z, r]) => ring(z, r)), ...along(prof)];

export const CRAFTS = {
  plane: { name: 'THE PLANE', what: 'through the gas: wings, a tail, a cockpit at the nose', lines: () => [
    ...hull([[2, 0.05], [1.6, 0.35], [0.8, 0.45], [-1, 0.4], [-2, 0.15]]),
    [[-2.2, 0, 0.4], [0, 0, 0.6], [2.2, 0, 0.4], [2.4, 0, 0.1], [0, 0, -0.3], [-2.4, 0, 0.1], [-2.2, 0, 0.4]].map(([x, y, z]) => [x, y, z]),
    [[0, 0.3, -1.6], [0, 1.1, -1.9], [0, 1.1, -1.6], [0, 0.35, -1.2]],
    [[-0.9, 0.1, -1.8], [0.9, 0.1, -1.8], [0.9, 0.1, -1.5], [-0.9, 0.1, -1.5], [-0.9, 0.1, -1.8]],
  ] },
  car: { name: 'THE CAR', what: 'on the surface: a body, a cabin, four wheels on the road', lines: () => [
    ...box(-0.8, 0.8, -0.3, 0.2, -1.8, 1.9),
    ...box(-0.7, 0.7, 0.2, 0.65, -0.9, 0.7),
    ...[[-0.85, -0.3, 1.2], [0.85, -0.3, 1.2], [-0.85, -0.3, -1.2], [0.85, -0.3, -1.2]].map(([x, y, z]) => ringX(x, y, z, 0.35)),
  ] },
  sub: { name: 'THE SUB', what: 'through the liquid: a round hull, a canopy, a propeller (Fantastic Voyage)', lines: () => [
    ...hull([[2, 0.05], [1.6, 0.6], [0.6, 0.9], [-1, 0.8], [-1.8, 0.35], [-2, 0.1]]),
    ...range(4, k => { const a = (k / 4) * TAU; return [[0, 0, -2], [Math.cos(a) * 0.5, Math.sin(a) * 0.5, -2.2]]; }),
    [[0, 0.9, 0.2], [0, 1.25, -0.3], [0, 1.25, -0.9], [0, 0.8, -1.1]],
  ] },
  mole: { name: 'THE MOLE', what: 'through the solid: a drill, its spiral cutting, the strata passing (Thunderbirds)', lines: () => [
    ...hull([[0.6, 0.7], [-0.4, 0.75], [-2, 0.7]]),
    ...range(6, k => range(41, i => { const t = i / 40, z = 0.6 + t * 1.5, r = 0.7 * (1 - t) + 0.02, a = t * 5 * TAU + (k / 6) * TAU; return [Math.cos(a) * r, Math.sin(a) * r, z]; })),
    ...box(-0.95, -0.75, -0.75, -0.45, -1.9, 0.4), ...box(0.75, 0.95, -0.75, -0.45, -1.9, 0.4),
  ] },
  microscope: { name: 'THE MICROSCOPE', what: 'below the molecule no state of matter: no hull, a lens to look through (a reverse telescope)', lines: () => [
    ring(1.8, 0.9, 0.9, 0, 48), ring(1.7, 0.85, 0.85, 0, 48), ring(-1.2, 0.3), ring(-1.6, 0.25),
    ...along([[1.75, 0.9], [0.4, 0.5], [-1.2, 0.3], [-1.6, 0.25]], 6),
  ] },
  rocket: { name: 'THE ROCKET', what: 'out of the gas into vacuum: a cone ahead of the cockpit, fins, the engine', lines: () => [
    ...hull([[2.2, 0.02], [1.2, 0.45], [0.6, 0.55], [-1.6, 0.55], [-2, 0.45]]),
    ...range(4, k => { const a = (k / 4) * TAU + TAU / 8, c = Math.cos(a), s = Math.sin(a); return [[c * 0.55, s * 0.55, -0.9], [c * 1.1, s * 1.1, -1.9], [c * 1.1, s * 1.1, -2.2], [c * 0.5, s * 0.5, -2]]; }),
    ring(-2.2, 0.35),
  ] },
  ship: { name: 'THE SHIP', what: 'through vacuum between the stars: three hulls (Blake\'s 7)', lines: () => [
    ...hull([[2, 0.05], [1.2, 0.45], [-1.6, 0.45], [-2, 0.2]]),
    ...[-1.3, 1.3].flatMap(x => [[1.0, 0.2], [-1.8, 0.25], [-2.1, 0.1]].map(([z, r]) => ring(z, r).map(([px, py, pz]) => [px + x, py - 0.2, pz]))
      .concat([[[x, -0.2, 1.0], [x, -0.2, -2.1]], [[0, 0, 0], [x, -0.2, -0.5]]])),
  ] },
  station: { name: 'THE STATION', what: 'a ship and more: a ring round a hub, spokes, docks; the cockpit its bridge', lines: () => [
    ...range(3, k => ring(0.1 * (k - 1), 2, 2, 0, 64).map(([x, y, z]) => [x, z, y])),
    ...range(6, k => { const a = (k / 6) * TAU; return [[0, 0, 0], [Math.cos(a) * 2, 0, Math.sin(a) * 2]]; }),
    ...hull([[0.8, 0.3], [-0.8, 0.3]]),
  ] },
  probe: { name: 'THE SOLAR PROBE', what: 'through the plasma: a heat shield ahead, the body in its shadow (Parker Solar Probe\'s plan)', lines: () => [
    ring(1.2, 1.2, 1.2, 0, 48), ring(1.05, 1.1, 1.1, 0, 48), ...range(8, k => { const a = (k / 8) * TAU; return [[0, 0, 1.25], [Math.cos(a) * 1.2, Math.sin(a) * 1.2, 1.2]]; }),
    ...box(-0.4, 0.4, -0.4, 0.4, -1.4, 0.8),
    [[-0.4, 0, -0.6], [-1.6, 0, -1.0]], [[0.4, 0, -0.6], [1.6, 0, -1.0]],
  ] },
};

/** The SCI-FI craft for a medium; in vacuum it grows with the scale: a rocket near a planet, a ship among the stars,
    a station from the galaxy clusters up (the level's length, a power of ten in metres). */
export function craftFor(medium, lengthExp = 0) {
  if (medium === 'vacuum') return lengthExp <= 13 ? 'rocket' : lengthExp <= 21 ? 'ship' : 'station';
  return { gas: 'plane', surface: 'car', liquid: 'sub', solid: 'mole', plasma: 'probe', particle: 'microscope' }[medium] ?? 'plane';
}

/** THE SCALE RULE (the author, 9 Dec, the telescope): the cockpit is always the pilot's size; the hull shrinks to a
    bubble round it below human scale and grows round it above. `decades` is the level's length against a person's
    (10^0 m): the hull's scale against the cockpit's. */
export function hullScale(decades) {
  return decades < 0 ? Math.max(0.35, 1 + decades * 0.06) : Math.min(3.5, 1 + decades * 0.1);
}

/** A level's length as a power of ten in metres, from its length_scale ("10^-10 m", {display}). */
export const lengthExp = level => Number(String(level?.length_scale?.display ?? level?.length_scale ?? '').match(/10\^?(-?\d+(?:\.\d+)?)/)?.[1] ?? 0);

/** THE FIGURE FOR SCALE (ISS-159, the author, 9 Dec: "a crew member as the figure for scale"): a crew member in a
    suit, standing, 1.8 tall (feet at 0), in wire lines; beside the ship it says how big the ship is, and so the world. */
export function crewLines() {
  const head = range(25, i => { const a = (i / 24) * TAU; return [Math.cos(a) * 0.14, 1.64 + Math.sin(a) * 0.15, 0]; });
  const visor = range(13, i => { const a = Math.PI * 1.15 + (i / 12) * Math.PI * 0.7; return [Math.cos(a) * 0.1, 1.66 + Math.sin(a) * 0.08 + 0.1, 0.05]; });
  return [head, visor,
    [[0, 1.49, 0], [0, 0.95, 0]],                                   // the spine
    [[-0.24, 1.4, 0], [0.24, 1.4, 0]],                              // the shoulders
    [[-0.24, 1.4, 0], [-0.34, 1.1, 0.04], [-0.3, 0.85, 0.08]],      // the arms
    [[0.24, 1.4, 0], [0.34, 1.1, 0.04], [0.3, 0.85, 0.08]],
    [[-0.16, 0.95, 0], [0.16, 0.95, 0]],                            // the hips
    [[-0.13, 0.95, 0], [-0.15, 0.5, 0.02], [-0.15, 0, 0.04], [-0.05, 0, 0.18]],   // the legs, the boots
    [[0.13, 0.95, 0], [0.15, 0.5, 0.02], [0.15, 0, 0.04], [0.25, 0, 0.18]],
    ...box(-0.14, 0.14, 1.0, 1.32, -0.2, -0.08)];                   // the pack on the back
}
