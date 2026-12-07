// vessel-forms.js: what the vessel becomes at each floor (ISS-145; the author, 30 Nov: "we can't just be humanoid at
// all scales, we have to become it"). The vessel is a dependent type, Vessel : (σ : Level) → Type: at each level it
// takes that level's own self-holding body, the field holding a different shape (Being Barbie taken all the way: the
// body owned sets the world's scale). Inside, the cockpit stays the same.
// Each form is wire polylines in the hull's frame (about 4 long along z, nose at +z); `resample` gives every form the
// same 64 lines of 48 points, so one form morphs into another point by point. Pure: no three.js, checked in Node.
// Labels: each level's body is that level's real entity (sourced); the vessel becoming it is interpretive.

const TAU = Math.PI * 2;
const range = (n, f) => Array.from({ length: n }, (_, i) => f(i, n));
const circle = (c, r, axis = 'z', n = 40) => range(n + 1, i => {
  const a = (i / n) * TAU, u = Math.cos(a) * r, v = Math.sin(a) * r;
  return axis === 'z' ? [c[0] + u, c[1] + v, c[2]] : axis === 'y' ? [c[0] + u, c[1], c[2] + v] : [c[0], c[1] + u, c[2] + v];
});
const sphere = (c, r, lat = 6, lon = 8, sy = 1, sz = 1) => [
  ...range(lat, k => { const t = ((k + 1) / (lat + 1)) * Math.PI; return circle([c[0], c[1] + Math.cos(t) * r * sy, c[2]], Math.sin(t) * r, 'y').map(p => [p[0], p[1], c[2] + (p[2] - c[2]) * sz]); }),
  ...range(lon, k => { const a = (k / lon) * Math.PI; return range(33, i => { const t = (i / 32) * TAU; return [c[0] + Math.sin(t) * Math.cos(a) * r, c[1] + Math.cos(t) * r * sy, c[2] + Math.sin(t) * Math.sin(a) * r * sz]; }); }),
];
const line = (a, b, n = 12) => range(n + 1, i => a.map((v, k) => v + (b[k] - v) * (i / n)));
const helix = (c, r, len, turns, phase = 0, axis = 'z', n = 80) => range(n + 1, i => {
  const t = i / n, a = phase + t * turns * TAU, s = -len / 2 + t * len;
  return axis === 'z' ? [c[0] + Math.cos(a) * r, c[1] + Math.sin(a) * r, c[2] + s] : [c[0] + s, c[1] + Math.cos(a) * r, c[2] + Math.sin(a) * r];
});
const revolve = (profile, n = 16, rings = 10) => [   // a body of revolution along z: profile(u) -> radius, u 0 (nose) .. 1
  ...range(n, k => { const a = (k / n) * TAU; return range(41, i => { const u = i / 40, r = profile(u); return [r * Math.cos(a), r * Math.sin(a), 2 - 4 * u]; }); }),
  ...range(rings, k => { const u = (k + 0.5) / rings; return circle([0, 0, 2 - 4 * u], profile(u)); }),
];

/** The forms: id, the levels it is, its name, and what it is. */
export const FORMS = {
  ship: { name: 'THE SHIP', floors: [], what: 'the Soma Machine at the dock: a round sub after Fantastic Voyage\'s' },
  'wave-packet': { name: 'A WAVE PACKET', floors: ['quantum-foam'], what: 'a fluctuation of the field that holds together for a while: the smallest body' },
  string: { name: 'A CLOSED STRING', floors: ['string-boundary'], what: 'a closed string\'s loop, vibrating (string theory\'s object; a model, untested)' },
  nucleon: { name: 'A NUCLEON', floors: ['nuclear'], what: 'three quarks held by the colour field\'s flux tubes' },
  atom: { name: 'AN ATOM', floors: ['atomic'], what: 'a nucleus in its electrons\' orbitals (the s and p clouds)' },
  kinesin: { name: 'A KINESIN', floors: ['molecular'], what: 'the motor protein that walks cargo along a microtubule: the cell\'s own vehicle' },
  bacterium: { name: 'A BACTERIUM', floors: ['cellular-synaptic'], what: 'a cell swimming by its turning flagellum: nature\'s submarine' },
  'brain-wave': { name: 'A TRAVELLING WAVE', floors: ['whole-brain-cemi'], what: 'a wave of activity sweeping across the cortex' },
  human: { name: 'A PERSON', floors: ['human-vertebrate'], what: 'the body itself: at its own scale the vessel is a person' },
  bird: { name: 'A BIRD', floors: ['animal-swarm'], what: 'one bird of a murmuration, steering by its seven neighbours' },
  glider: { name: 'A GLIDER', floors: ['society-city'], what: 'a glider riding the landscape\'s rising air; and over the abstract landscape, the observer' },
  drop: { name: 'A DROP OF WATER', floors: ['geological'], what: 'a drop of the water cycle, carving the land over ages' },
  planet: { name: 'A PLANET', floors: ['planetary'], what: 'the planet itself, its atmosphere a thin shell' },
  comet: { name: 'A COMET', floors: ['orbital-system'], what: 'an icy nucleus, its tail always pointing away from the Sun' },
  star: { name: 'A STAR', floors: ['stellar'], what: 'a star, its magnetic loops arching from the surface' },
  pulsar: { name: 'A PULSAR', floors: ['compact-object'], what: 'a spinning neutron star sweeping its beams: the universe\'s own beacon' },
  'spiral-wave': { name: 'A SPIRAL ARM', floors: ['galactic-disc'], what: 'a density wave winding through the disc, stars passing through it' },
  'globular-cluster': { name: 'A GLOBULAR CLUSTER', floors: ['galactic-halo'], what: 'a ball of old stars orbiting in the halo' },
  galaxy: { name: 'A GALAXY', floors: ['galaxy-cluster'], what: 'a whole galaxy, one of a cluster\'s thousand' },
  'galaxy-group': { name: 'A GALAXY GROUP', floors: ['cosmic-filaments'], what: 'galaxies strung along a filament, flowing towards a node' },
  'light-cone': { name: 'A LIGHT CONE', floors: ['observable-universe'], what: 'all you can see: the past light cone' },
  'web-node': { name: 'A NODE OF THE WEB', floors: ['cosmic-web'], what: 'where filaments meet: the largest bodies there are' },
  marble: { name: 'THE STATE (A MARBLE)', floors: [], what: 'over the abstract landscape you are the state: a marble rolling downhill into a basin' },
};

/** The form for a floor (a level id). */
export const formFor = levelId => Object.keys(FORMS).find(k => FORMS[k].floors.includes(levelId)) ?? 'ship';

const BUILD = {
  'wave-packet': () => range(24, k => { const a = (k / 24) * TAU; return range(60, i => { const z = -2 + (i / 59) * 4, r = 0.7 * Math.exp(-(z * z) / 0.9) * (0.65 + 0.35 * Math.cos(7 * z + a)); return [r * Math.cos(a), r * Math.sin(a), z]; }); }),
  string: () => range(10, k => range(160, i => {
    const t = (i / 159) * TAU, p = 2, q = 3, R = 1.3, r = 0.5, off = (k / 10) * TAU;
    const x0 = (R + r * Math.cos(q * t)) * Math.cos(p * t), y0 = (R + r * Math.cos(q * t)) * Math.sin(p * t), z0 = r * Math.sin(q * t);
    return [x0 + 0.08 * Math.cos(off + t * 9), y0 + 0.08 * Math.sin(off + t * 9), z0 * 1.4];
  })),
  nucleon: () => {
    const q = [[0, 0.8, 0.5], [-0.7, -0.4, 0.5], [0.7, -0.4, 0.5]];
    return [...q.flatMap(c => sphere(c, 0.32, 3, 4)), ...q.flatMap((a, i) => range(4, k => helix([0, 0, 0], 0.06, 1, 4, k * 1.5, 'x').map((p, j, arr) => { const b = q[(i + 1) % 3], t = j / (arr.length - 1); return [a[0] + (b[0] - a[0]) * t + p[1], a[1] + (b[1] - a[1]) * t + p[2], a[2] + (b[2] - a[2]) * t]; })))];
  },
  atom: () => [
    ...sphere([0, 0, 0], 0.15, 2, 3),
    ...['x', 'y', 'z'].flatMap(ax => [1, -1].flatMap(sg => range(5, k => range(31, i => {
      const t = (i / 30) * Math.PI, a = (k / 5) * TAU, r = 0.9 * Math.sin(t), along = sg * (0.15 + 1.1 * (1 - Math.cos(t)) / 2) ;
      const u = Math.cos(a) * r * 0.55, v = Math.sin(a) * r * 0.55;
      return ax === 'x' ? [along, u, v] : ax === 'y' ? [u, along, v] : [u, v, along];
    })))),
    ...range(4, k => circle([0, 0, 0], 1.7 + k * 0.05, k % 2 ? 'y' : 'z', 48)),
  ],
  kinesin: () => [
    ...range(8, k => { const a = (k / 8) * TAU; return line([Math.cos(a) * 0.25, -1.3 + Math.sin(a) * 0.25, -2], [Math.cos(a) * 0.25, -1.3 + Math.sin(a) * 0.25, 2], 30); }),   // the microtubule's protofilaments
    ...sphere([-0.15, -0.85, 0.5], 0.3, 3, 4), ...sphere([0.15, -0.85, -0.3], 0.3, 3, 4),            // the two heads, stepping
    ...range(2, k => helix([0, -0.2, 0], 0.07, 1.4, 5, k * Math.PI, 'x').map(p => [p[1], p[0] * 0.9 + 0.1, p[2]])),   // the coiled-coil stalk
    ...sphere([0, 1.2, 0], 0.65, 4, 6),                                                           // the cargo
  ],
  bacterium: () => [
    ...revolve(u => 0.6 * Math.sqrt(Math.max(0, 1 - Math.pow(2 * u - 1, 8))) * (u < 0.62 ? 1 : 1), 12, 6).map(l => l.map(p => [p[0], p[1], p[2] * 0.55 + 0.6])),
    ...range(3, k => helix([0, 0, -1.6], 0.16, 2.2, 5, (k / 3) * TAU, 'z', 90)),
  ],
  'brain-wave': () => [
    ...range(14, k => range(41, i => { const x = -2 + (i / 40) * 4, z = -2 + (k / 13) * 4; return [x, 0.5 * Math.sin(2.2 * x - 1.4 * z), z]; })),
    ...range(10, k => range(41, i => { const z = -2 + (i / 40) * 4, x = -2 + (k / 9) * 4; return [x, 0.5 * Math.sin(2.2 * x - 1.4 * z), z]; })),
  ],
  human: () => [
    ...sphere([0, 1.55, 0], 0.22, 3, 4),
    ...revolve(u => 0.32 * Math.sin(Math.PI * Math.min(1, u * 1.05)) + 0.02, 8, 4).map(l => l.map(p => [p[0], 0.55 + p[2] * 0.22, p[1] * 0.6])),
    ...[1, -1].flatMap(s => range(3, k => line([s * 0.36, 1.1, 0.03 * k], [s * 0.58, 0.15, 0.03 * k], 16))),
    ...[1, -1].flatMap(s => range(3, k => line([s * 0.15, 0.1, 0.03 * k], [s * 0.21, -1.75, 0.03 * k], 18))),
  ],
  bird: () => {
    // a wing: its span lines (leading edge to trailing edge), ribs across the chord, swept back towards the tip
    const wing = s => {
      const at = (t, c) => [s * 2.1 * t, 0.22 * Math.sin(Math.PI * t) * (1 - 0.4 * c), 0.5 - 0.35 * t * t - c * (0.95 - 0.6 * t)];
      return [...range(5, k => range(25, i => at(i / 24, k / 4))), ...range(6, j => range(9, i => at(0.1 + j * 0.17, i / 8)))];
    };
    return [
      ...revolve(u => 0.28 * Math.sin(Math.PI * u) * (u < 0.15 ? u / 0.15 : 1) + 0.01, 8, 4).map(l => l.map(p => [p[0] * 0.8, p[1] * 0.8, p[2] * 0.6])),
      ...wing(1), ...wing(-1),
      ...range(7, k => { const a = (k - 3) * 0.16; return line([0, 0, -1.1], [Math.sin(a) * 0.8, 0, -1.1 - Math.cos(a) * 0.8], 8); }),   // the tail fan
    ];
  },
  glider: () => [
    ...revolve(u => 0.22 * Math.sqrt(Math.sin(Math.PI * Math.min(1, u * 1.1))) + 0.005, 8, 5),
    ...[1, -1].flatMap(s => range(4, k => line([s * 0.15, 0.1, 0.5 - k * 0.1], [s * 2.6, 0.3, 0.2 - k * 0.07], 24))),
    ...range(3, k => line([0, 0, -1.8 - 0.05 * k], [0, 0.7, -2], 8)), ...range(2, k => line([-0.7, 0.05, -1.9 + 0.1 * k], [0.7, 0.05, -1.9 + 0.1 * k], 10)),
  ],
  drop: () => revolve(u => { const z = 1 - u; return 0.9 * Math.pow(Math.sin(Math.PI * z), 1) * Math.pow(z, 0.9) + 0.005; }, 16, 8),
  planet: () => [...sphere([0, 0, 0], 1.4, 7, 10), ...range(3, k => circle([0, 0, 0], 1.55 + k * 0.03, 'y', 48))],
  comet: () => [...sphere([0, 0, 1.4], 0.35, 3, 5), ...range(16, k => { const a = (k / 16) * TAU; return range(31, i => { const t = i / 30; return [Math.cos(a) * (0.2 + 0.7 * t), Math.sin(a) * (0.2 + 0.7 * t) + 0.3 * t * t, 1.4 - t * 3.6]; }); })],
  star: () => [...sphere([0, 0, 0], 1.1, 6, 8), ...range(8, k => { const a = (k / 8) * TAU; return range(25, i => { const t = (i / 24) * Math.PI, r = 1.1 + 0.6 * Math.sin(t); return [Math.cos(a) * r * Math.cos(t * 0.35), r * Math.sin(t * 0.35) * 0.4 + Math.sin(a) * r * Math.cos(t * 0.35) * 0.3, Math.sin(a) * r * Math.cos(t * 0.35)]; }); })],
  pulsar: () => [
    ...sphere([0, 0, 0], 0.4, 3, 5),
    ...[1, -1].flatMap(s => range(8, k => { const a = (k / 8) * TAU; return line([0, s * 0.4, 0], [Math.cos(a) * 0.45, s * 2.2, Math.sin(a) * 0.45], 16); })),
    ...range(8, k => { const a = (k / 8) * TAU; return range(41, i => { const t = (i / 40) * Math.PI, r = 1.5 * Math.sin(t) ** 2; return [Math.cos(a) * r * Math.sin(t), r * Math.cos(t), Math.sin(a) * r * Math.sin(t)]; }); }),
  ],
  'spiral-wave': () => range(2, arm => range(16, k => range(41, i => { const t = (i / 40) * 3.2, a = t * 1.9 + arm * Math.PI + (k - 8) * 0.025, r = 0.25 + t * 0.6; return [r * Math.cos(a), (k - 8) * 0.012, r * Math.sin(a)]; }))).flat(),
  'globular-cluster': () => range(30, k => { const a = (k / 30) * TAU * 3.7, b = Math.acos(1 - 2 * ((k + 0.5) / 30)); const c = [Math.sin(b) * Math.cos(a), Math.cos(b), Math.sin(b) * Math.sin(a)].map(v => v * 1.2); return circle(c, 0.08, 'y', 8); }).concat(sphere([0, 0, 0], 1.5, 4, 6)),
  galaxy: () => [...range(3, arm => range(8, k => range(41, i => { const t = (i / 40) * 2.6, a = t * 2.1 + (arm * TAU) / 3 + (k - 4) * 0.04, r = 0.15 + t * 0.7; return [r * Math.cos(a), (k - 4) * 0.015, r * Math.sin(a)]; }))).flat(), ...sphere([0, 0, 0], 0.35, 3, 4, 0.5)],
  'galaxy-group': () => [...range(6, k => line([-2.2, -0.4 + 0.15 * (k % 3), -0.2 * k], [2.2, 0.4 - 0.15 * (k % 3), 0.2 * k], 30)), ...range(5, k => sphere([-1.8 + k * 0.9, 0, 0], 0.22, 2, 3, 0.4)).flat()],
  'light-cone': () => [...range(16, k => { const a = (k / 16) * TAU; return line([0, 0, 1.8], [Math.cos(a) * 1.6, Math.sin(a) * 1.6, -2], 30); }), ...range(6, k => circle([0, 0, 1.8 - (k + 1) * 0.6], ((k + 1) * 0.6 * 1.6) / 3.8, 'z', 40))],
  'web-node': () => [...sphere([0, 0, 0], 0.4, 3, 4), ...range(7, k => { const a = (k / 7) * TAU, b = (k % 3) * 0.6 - 0.6; return range(4, j => range(31, i => { const t = i / 30, w = 0.04 * Math.sin(t * 9 + j); return [Math.cos(a) * (0.4 + 1.8 * t) + w, b * t * 1.5 + w, Math.sin(a) * (0.4 + 1.8 * t)]; })); }).flat()],
  marble: () => sphere([0, 0, 0], 1.0, 8, 10),
};

/** A form's polylines (the ship's are given, since its hull is ship.js's own). */
export function formLines(id, shipLines = []) {
  if (id === 'ship') return shipLines;
  return (BUILD[id] ?? BUILD.marble)();
}

const L = 64, P = 48;
/** Every form as the same 64 lines of 48 points (by arc length; lines repeated or the shortest dropped to fit), so
 *  two forms morph point by point. */
export function resample(lines) {
  const usable = lines.filter(l => l.length >= 2);
  const len = l => l.reduce((s, p, i) => (i ? s + Math.hypot(p[0] - l[i - 1][0], p[1] - l[i - 1][1], p[2] - l[i - 1][2]) : 0), 0);
  let chosen = usable.map(l => ({ l, n: len(l) })).sort((a, b) => b.n - a.n).slice(0, L).map(x => x.l);
  if (!chosen.length) chosen = [[[0, 0, 0], [0, 0, 0.01]]];
  const out = new Float32Array(L * P * 3);
  for (let k = 0; k < L; k++) {
    const l = chosen[k % chosen.length], acc = [0];
    for (let i = 1; i < l.length; i++) acc.push(acc[i - 1] + Math.hypot(l[i][0] - l[i - 1][0], l[i][1] - l[i - 1][1], l[i][2] - l[i - 1][2]));
    const total = acc.at(-1) || 1;
    let j = 0;
    for (let i = 0; i < P; i++) {
      const s = (i / (P - 1)) * total;
      while (j < acc.length - 2 && acc[j + 1] < s) j++;
      const f = (s - acc[j]) / ((acc[j + 1] - acc[j]) || 1);
      for (let c = 0; c < 3; c++) out[(k * P + i) * 3 + c] = l[j][c] + (l[j + 1][c] - l[j][c]) * Math.min(1, Math.max(0, f));
    }
  }
  return out;
}
export const MORPH = { lines: L, points: P };
