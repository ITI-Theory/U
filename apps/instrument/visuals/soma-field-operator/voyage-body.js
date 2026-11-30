// voyage-body.js: the body's arterial tree as data, for THE VOYAGE (voyage.html; ISS-127, the author's Fantastic
// Voyage chat of 21 Nov: "the whole body ... a flight plan from A to B ... turn off and pilot by hand"; "a hundred
// thousand miles of vessels"; "as we get to these ultra small vessels ... I can actually shrink").
// Pure: no DOM, no three.js, so scripts/voyage-check.mjs runs it in Node.
//
// The major arteries are named, placed in a standing adult (metres: x to the body's left, y up from the soles,
// z forward), with textbook lumen diameters (mm; adult averages, rounded: Gray's Anatomy; Guyton and Hall). The
// places are a simplified schematic for flying, not a measured anatomy. Below them the tree goes on by Murray's
// law (r³ of a parent = the sum of its children's r³; for two equal children each is r/2^(1/3)): generations
// from a small artery's millimetre to the capillary's 8 µm, which is how a few dozen named vessels become
// about ten billion capillaries. Labels: the anatomy `sourced` (simplified), the branching `simulated` (a rule,
// not a map), the places' look `interpretive`.

/** The named places, and where they are. `kind`: a hub (the app's atriums), an organ (a destination with its own
 *  cathedral at the end), or a waypoint on the way. */
export const PLACES = {
  heart: { name: 'THE HEART · LEFT ATRIUM', p: [0.02, 1.30, 0.04], kind: 'hub' },
  'aortic-root': { name: 'AORTIC ROOT', p: [0.01, 1.34, 0.04] },
  'aortic-arch': { name: 'AORTIC ARCH', p: [0.00, 1.42, 0.01] },
  'brachiocephalic': { name: 'BRACHIOCEPHALIC TRUNK', p: [-0.03, 1.46, 0.02] },
  'carotid-r': { name: 'RIGHT COMMON CAROTID', p: [-0.03, 1.55, 0.03] },
  'carotid-l': { name: 'LEFT COMMON CAROTID', p: [0.03, 1.55, 0.03] },
  willis: { name: 'CIRCLE OF WILLIS', p: [0.00, 1.64, 0.03] },
  brain: { name: 'THE BRAIN · CORTEX', p: [0.00, 1.70, 0.02], kind: 'organ', bed: 'neuron' },
  'subclavian-l': { name: 'LEFT SUBCLAVIAN', p: [0.10, 1.47, 0.00] },
  'subclavian-r': { name: 'RIGHT SUBCLAVIAN', p: [-0.10, 1.47, 0.00] },
  'brachial-l': { name: 'LEFT BRACHIAL', p: [0.24, 1.17, 0.00] },
  'brachial-r': { name: 'RIGHT BRACHIAL', p: [-0.24, 1.17, 0.00] },
  'hand-l': { name: 'LEFT HAND · FINGERTIP', p: [0.28, 0.80, 0.02], kind: 'organ', bed: 'skin' },
  'hand-r': { name: 'RIGHT HAND · FINGERTIP', p: [-0.28, 0.80, 0.02], kind: 'organ', bed: 'skin' },
  'pulmonary-trunk': { name: 'PULMONARY TRUNK', p: [-0.01, 1.36, 0.05] },
  'lung-l': { name: 'LEFT LUNG · ALVEOLI', p: [0.10, 1.36, 0.00], kind: 'organ', bed: 'alveoli' },
  'lung-r': { name: 'RIGHT LUNG · ALVEOLI', p: [-0.10, 1.36, 0.00], kind: 'organ', bed: 'alveoli' },
  'thoracic-aorta': { name: 'DESCENDING AORTA', p: [0.01, 1.25, -0.05] },
  'abdominal-aorta': { name: 'ABDOMINAL AORTA', p: [0.00, 1.07, -0.03] },
  gut: { name: 'THE GUT · VILLI', p: [0.00, 0.98, 0.06], kind: 'organ', bed: 'villi' },
  'kidney-l': { name: 'LEFT KIDNEY · GLOMERULI', p: [0.063, 1.116, -0.032], kind: 'organ', bed: 'glomerulus' },
  'kidney-r': { name: 'RIGHT KIDNEY · GLOMERULI', p: [-0.058, 1.097, -0.024], kind: 'organ', bed: 'glomerulus' },
  bifurcation: { name: 'AORTIC BIFURCATION', p: [0.00, 0.93, -0.01] },
  'femoral-l': { name: 'LEFT FEMORAL', p: [0.09, 0.78, 0.02] },
  'femoral-r': { name: 'RIGHT FEMORAL', p: [-0.09, 0.78, 0.02] },
  'popliteal-l': { name: 'LEFT POPLITEAL (KNEE)', p: [0.09, 0.48, -0.02] },
  'popliteal-r': { name: 'RIGHT POPLITEAL (KNEE)', p: [-0.09, 0.48, -0.02] },
  'foot-l': { name: 'LEFT FOOT · TOE', p: [0.10, 0.04, 0.10], kind: 'organ', bed: 'skin' },
  'foot-r': { name: 'RIGHT FOOT · TOE', p: [-0.10, 0.04, 0.10], kind: 'organ', bed: 'skin' },
  // the brain's places (ISS-146), by the arteries that feed them: the middle cerebral the insula and the body's map
  // (the somatosensory cortex, each side mapping the other side's body), the anterior the prefrontal cortex and the
  // corpus callosum, the posterior the occipital cortex, the basilar the brainstem and the cerebellum. Where
  // BodyParts3D has the part (public/anatomy/body.json), its centre: the postcentral gyri, the cerebellum, the brainstem.
  'mca-l': { name: 'LEFT MIDDLE CEREBRAL ARTERY', p: [0.04, 1.62, 0.0] },
  'mca-r': { name: 'RIGHT MIDDLE CEREBRAL ARTERY', p: [-0.04, 1.62, 0.0] },
  'insula-l': { name: 'LEFT INSULA · WHERE THE BODY IS FELT', p: [0.045, 1.635, -0.01], kind: 'organ', bed: 'neuron' },
  'insula-r': { name: 'RIGHT INSULA · WHERE THE BODY IS FELT', p: [-0.045, 1.635, -0.01], kind: 'organ', bed: 'neuron' },
  's1-l': { name: "LEFT SOMATOSENSORY CORTEX · THE RIGHT BODY'S MAP", p: [0.035, 1.672, -0.056], kind: 'organ', bed: 'neuron' },
  's1-r': { name: "RIGHT SOMATOSENSORY CORTEX · THE LEFT BODY'S MAP", p: [-0.034, 1.672, -0.056], kind: 'organ', bed: 'neuron' },
  aca: { name: 'ANTERIOR CEREBRAL ARTERY', p: [0.0, 1.64, 0.03] },
  prefrontal: { name: 'PREFRONTAL CORTEX', p: [0.0, 1.66, 0.04], kind: 'organ', bed: 'neuron' },
  'corpus-callosum': { name: 'CORPUS CALLOSUM · WHITE MATTER', p: [0.0, 1.65, -0.03], kind: 'organ', bed: 'whitematter' },
  pca: { name: 'POSTERIOR CEREBRAL ARTERY', p: [0.0, 1.61, -0.05] },
  occipital: { name: 'OCCIPITAL CORTEX · SEEING', p: [0.0, 1.63, -0.1], kind: 'organ', bed: 'neuron' },
  basilar: { name: 'BASILAR ARTERY', p: [0.0, 1.59, -0.02] },
  brainstem: { name: 'BRAINSTEM', p: [0.001, 1.584, -0.038], kind: 'organ', bed: 'whitematter' },
  cerebellum: { name: 'CEREBELLUM', p: [0.001, 1.592, -0.071], kind: 'organ', bed: 'neuron' },
  // more of the brain (ISS-146, 30 Nov). BodyParts3D's centres: the motor cortex (the precentral gyri, just in front
  // of the body's map, each side moving the other side's body) and the hippocampi. Placed by their neighbours (not in
  // the model; estimates): the amygdalae just in front of the hippocampi, the thalamus over the brainstem under the
  // corpus callosum, the hypothalamus below it by the circle of Willis, the auditory cortex on the temporal lobe's top.
  'm1-l': { name: "LEFT MOTOR CORTEX · MOVES THE RIGHT BODY", p: [0.033, 1.672, -0.040], kind: 'organ', bed: 'neuron' },
  'm1-r': { name: "RIGHT MOTOR CORTEX · MOVES THE LEFT BODY", p: [-0.031, 1.672, -0.040], kind: 'organ', bed: 'neuron' },
  'hippocampus-l': { name: 'LEFT HIPPOCAMPUS · MEMORY', p: [0.028, 1.618, -0.031], kind: 'organ', bed: 'neuron' },
  'hippocampus-r': { name: 'RIGHT HIPPOCAMPUS · MEMORY', p: [-0.027, 1.618, -0.031], kind: 'organ', bed: 'neuron' },
  'amygdala-l': { name: 'LEFT AMYGDALA · ALARM (LIMBIC)', p: [0.025, 1.612, -0.002], kind: 'organ', bed: 'neuron' },
  'amygdala-r': { name: 'RIGHT AMYGDALA · ALARM (LIMBIC)', p: [-0.025, 1.612, -0.002], kind: 'organ', bed: 'neuron' },
  thalamus: { name: 'THALAMUS · THE RELAY TO THE CORTEX', p: [0.0, 1.635, -0.035], kind: 'organ', bed: 'neuron' },
  hypothalamus: { name: "HYPOTHALAMUS · THE BODY'S SETTINGS", p: [0.0, 1.612, -0.008], kind: 'organ', bed: 'neuron' },
  'a1-l': { name: 'LEFT AUDITORY CORTEX · HEARING', p: [0.055, 1.635, -0.03], kind: 'organ', bed: 'neuron' },
  'a1-r': { name: 'RIGHT AUDITORY CORTEX · HEARING', p: [-0.055, 1.635, -0.03], kind: 'organ', bed: 'neuron' },
  // the shin's bone and the knee's cartilage, by the tibial arteries
  'tibia-l': { name: 'LEFT SHIN · THE TIBIA', p: [0.09, 0.3, 0.05], kind: 'organ', bed: 'bone' },
  'tibia-r': { name: 'RIGHT SHIN · THE TIBIA', p: [-0.09, 0.3, 0.05], kind: 'organ', bed: 'bone' },
  'knee-l': { name: 'LEFT KNEE · THE CARTILAGE', p: [0.09, 0.5, 0.04], kind: 'organ', bed: 'cartilage' },
  'knee-r': { name: 'RIGHT KNEE · THE CARTILAGE', p: [-0.09, 0.5, 0.04], kind: 'organ', bed: 'cartilage' },
};

/** The vessels: [from, to, lumen diameter in mm] (adult averages, rounded). The pulmonary circuit leaves the right
 *  heart; the schematic starts both circuits from the heart hub. */
export const VESSELS = [
  ['heart', 'aortic-root', 25], ['aortic-root', 'aortic-arch', 25],
  ['aortic-arch', 'brachiocephalic', 12], ['brachiocephalic', 'carotid-r', 7], ['brachiocephalic', 'subclavian-r', 9],
  ['aortic-arch', 'carotid-l', 7], ['aortic-arch', 'subclavian-l', 9],
  ['carotid-r', 'willis', 4], ['carotid-l', 'willis', 4], ['willis', 'brain', 3],
  ['subclavian-l', 'brachial-l', 4], ['subclavian-r', 'brachial-r', 4], ['brachial-l', 'hand-l', 2.5], ['brachial-r', 'hand-r', 2.5],
  ['heart', 'pulmonary-trunk', 25], ['pulmonary-trunk', 'lung-l', 20], ['pulmonary-trunk', 'lung-r', 20],
  ['aortic-arch', 'thoracic-aorta', 22], ['thoracic-aorta', 'abdominal-aorta', 19],
  ['abdominal-aorta', 'gut', 7], ['abdominal-aorta', 'kidney-l', 5.5], ['abdominal-aorta', 'kidney-r', 5.5],
  ['abdominal-aorta', 'bifurcation', 17], ['bifurcation', 'femoral-l', 9], ['bifurcation', 'femoral-r', 9],
  ['femoral-l', 'popliteal-l', 6], ['femoral-r', 'popliteal-r', 6], ['popliteal-l', 'foot-l', 3], ['popliteal-r', 'foot-r', 3],
  // the brain (the cerebral arteries' textbook calibres, rounded; the last leg a cortical branch)
  ['willis', 'mca-l', 3], ['willis', 'mca-r', 3], ['mca-l', 'insula-l', 1], ['mca-r', 'insula-r', 1], ['mca-l', 's1-l', 1], ['mca-r', 's1-r', 1],
  ['willis', 'aca', 2.2], ['aca', 'prefrontal', 1], ['aca', 'corpus-callosum', 0.8],
  ['willis', 'pca', 2.1], ['pca', 'occipital', 1],
  ['willis', 'basilar', 3.2], ['basilar', 'brainstem', 0.8], ['basilar', 'cerebellum', 1],
  // the middle cerebral the motor cortex and the auditory cortex; the posterior the hippocampus and the thalamus (its
  // perforating branches); the anterior choroidal, off the internal carotid at the circle, the amygdala; the circle's
  // own small perforators the hypothalamus
  ['mca-l', 'm1-l', 1], ['mca-r', 'm1-r', 1], ['mca-l', 'a1-l', 0.9], ['mca-r', 'a1-r', 0.9],
  ['pca', 'hippocampus-l', 0.7], ['pca', 'hippocampus-r', 0.7], ['pca', 'thalamus', 0.6],
  ['willis', 'amygdala-l', 0.7], ['willis', 'amygdala-r', 0.7], ['willis', 'hypothalamus', 0.4],
  // the leg's bone and joint: the anterior tibial artery to the shin, the genicular arteries to the knee
  ['popliteal-l', 'tibia-l', 3], ['popliteal-r', 'tibia-r', 3], ['popliteal-l', 'knee-l', 1.5], ['popliteal-r', 'knee-r', 1.5],
];

/** The microcirculation, as the zoom operator's levels (σ on the app's dial: the organism 8, the cell 5). */
export const SCALES = [
  { sigma: 8, name: 'ARTERIES', size: 'cm to mm', bed: null },
  { sigma: 7, name: 'ARTERIOLES', size: '0.1 mm to 30 µm', bed: 'arterioles' },
  { sigma: 6, name: 'CAPILLARIES', size: '8 µm: one red cell wide', bed: 'capillaries' },
  { sigma: 5, name: 'INSIDE A CELL', size: '10 µm across, its girders 25 nm', bed: 'cell' },
];

/** What the body's vessels add up to (sourced, with the spread): the usual figure and what the counts give. */
export const TOTALS = {
  quoted_km: 100000,
  quoted: 'about 100,000 km (60,000 miles) of vessels is the figure usually quoted (the film said 100,000 miles)',
  capillaries: 1e10,
  capillary_mm: 1,
  note: 'counts of capillaries (about 10 to 40 billion, about 1 mm each) give 10,000 to 40,000 km of capillaries: the quoted figure is an order of magnitude, not a measurement',
};

/** Murray's law for two equal daughters: each radius r / 2^(1/3). */
export const murrayChild = r => r / Math.cbrt(2);

/** How many equal-split generations take a vessel of diameter `fromMm` down to `toMm`. */
export function generations(fromMm, toMm = 0.008) {
  return Math.ceil(Math.log(fromMm / toMm) / Math.log(Math.cbrt(2)));
}

const key = (a, b) => (a < b ? `${a}|${b}` : `${b}|${a}`);
const dist = (a, b) => Math.hypot(...PLACES[a].p.map((v, i) => v - PLACES[b].p[i]));

/** The graph: each place's neighbours with the vessel's length (m) and diameter (mm). */
export function graph() {
  const g = Object.fromEntries(Object.keys(PLACES).map(k => [k, []]));
  for (const [a, b, d] of VESSELS) {
    const len = dist(a, b);
    g[a].push({ to: b, len, d });
    g[b].push({ to: a, len, d });
  }
  return g;
}

/** The shortest way from `a` to `b` (Dijkstra by length): the places in order, or null. */
export function shortest(a, b, g = graph()) {
  const best = { [a]: 0 }, prev = {}, done = new Set();
  for (;;) {
    let u = null;
    for (const k of Object.keys(best)) if (!done.has(k) && (u === null || best[k] < best[u])) u = k;
    if (u === null) return null;
    if (u === b) break;
    done.add(u);
    for (const e of g[u]) {
      const nd = best[u] + e.len;
      if (best[e.to] === undefined || nd < best[e.to]) { best[e.to] = nd; prev[e.to] = u; }
    }
  }
  const path = [b];
  while (path[0] !== a) path.unshift(prev[path[0]]);
  return path;
}

/** A flight plan A -> C -> B (C optional): the places, each leg the shortest way, joined without repeating C. */
export function flightPlan(a, b, c = null) {
  if (!PLACES[a] || !PLACES[b] || (c && !PLACES[c])) throw new Error(`voyage: unknown place in ${a} -> ${c ?? ''} -> ${b}`);
  if (!c) return shortest(a, b);
  const one = shortest(a, c), two = shortest(c, b);
  return one && two ? [...one, ...two.slice(1)] : null;
}

/** The vessel between two neighbouring places: its diameter (mm), or null. */
export function vesselBetween(a, b) {
  const v = VESSELS.find(([x, y]) => key(x, y) === key(a, b));
  return v ? v[2] : null;
}

/** A plan's legs with their lengths (m) and diameters, and its total length. */
export function legs(plan) {
  const out = [];
  for (let i = 0; i + 1 < plan.length; i++) out.push({ from: plan[i], to: plan[i + 1], len: dist(plan[i], plan[i + 1]), d: vesselBetween(plan[i], plan[i + 1]) });
  return { legs: out, length: out.reduce((s, l) => s + l.len, 0) };
}

/** The named tree's own length (m), and how many capillaries Murray's law hangs under it if every terminal
 *  vessel splits equally down to 8 µm (a rule, not a count: it shows the order of magnitude). */
export function treeTotals() {
  const named = VESSELS.reduce((s, [a, b]) => s + dist(a, b), 0);
  const ends = Object.entries(PLACES).filter(([, p]) => p.kind === 'organ').map(([k]) => k);
  const capillaries = ends.reduce((s, k) => {
    const d = VESSELS.find(([, b]) => b === k)[2];
    return s + 2 ** generations(d);
  }, 0);
  return { named_m: named, capillaries };
}
