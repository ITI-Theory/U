// bodymap-data.js: THE BODY MAP's words and places (bodymap.html; ISS-146). Pure: no DOM, so the check runs it in
// Node. A person's body scan, said in a few words ("the left ankle throbs, the right leg is pins and needles, the
// left arm I can't feel, my stomach is booming"), placed on a body in the voyage's own frame (voyage-body.js: metres,
// x to the body's left, y up from the soles), so every spot is a place the vessel can fly to.
//
// The words: the McGill Pain Questionnaire's sensory classes (Melzack 1975: 78 words in 20 classes; its first class,
// the temporal, holds "throbbing"), the neuropathic pair (tingling, "pins and needles"; numbness), the gut's
// rumbling (borborygmi), and the pleasant ones a body scan also finds (warm, open): sourced as vocabulary. Each
// word's rhythm (how its SOMABUOY pings) is the picture's choice, interpretive, except the throb (the pulse) and the
// gut's slow wave (about three a minute in the stomach), which are physiology. The feelings: the emotions of the
// bodily maps of emotions (Nummenmaa et al. 2014, PNAS 111, 646: 701 people coloured body silhouettes; each emotion
// a distinct map). Nothing here diagnoses anything.

export const SENSATIONS = [
  { id: 'throbbing', label: 'THROBS', klass: 'temporal (McGill 1)', hz: 'pulse', bed: 'arterioles', colour: '#ff4d4d' },
  { id: 'aching', label: 'ACHES', klass: 'dullness (McGill 8)', hz: 0.3, bed: null, colour: '#ff9f43' },
  { id: 'sharp', label: 'SHARP / STABS', klass: 'punctate, incisive (McGill 3, 4)', hz: 'spikes', bed: null, colour: '#ffd166' },
  { id: 'burning', label: 'BURNS', klass: 'thermal (McGill 7)', hz: 3, bed: null, colour: '#ff6b35' },
  { id: 'tight', label: 'TIGHT', klass: 'tension (McGill 6)', hz: 0.5, bed: 'muscle', colour: '#f78fb3' },
  { id: 'tingling', label: 'PINS AND NEEDLES', klass: 'neuropathic: tingling', hz: 8, bed: 'nerve', colour: '#b388ff' },
  { id: 'numb', label: "CAN'T FEEL IT", klass: 'neuropathic: numbness', hz: 0.2, bed: 'nerve', colour: '#7f8fa6' },
  { id: 'heavy', label: 'HEAVY', klass: 'pressure (McGill 5)', hz: 0.25, bed: null, colour: '#9aa3ad' },
  { id: 'booming', label: 'BOOMS / RUMBLES', klass: 'visceral: borborygmi', hz: 0.05, bed: 'villi', colour: '#56f0a2' },
  { id: 'cold', label: 'COLD', klass: 'thermal (McGill 7)', hz: 0.2, bed: null, colour: '#5ee7ff' },
  { id: 'warm', label: 'WARM', klass: 'pleasant', hz: 0.3, bed: null, colour: '#ffb3a7' },
  { id: 'open', label: 'OPEN / LIGHT', klass: 'pleasant', hz: 0.1, bed: null, colour: '#e8eefc' },
];
export const FEELINGS = ['anger', 'fear', 'disgust', 'happiness', 'sadness', 'surprise', 'anxiety', 'love', 'pride', 'shame', 'calm'];
export const INTENSITY = ['none', 'mild', 'moderate', 'severe']; // the short-form McGill's 0 to 3

// The regions a spot snaps to: a name, a point in the voyage's frame (front view: x, y), where the vessel flies
// (a voyage place) and what is inside there when the sensation does not say (a tendon at the ankle, muscle in the
// calf, the gut's villi in the belly ...).
export const REGIONS = [
  { id: 'head', name: 'HEAD', p: [0, 1.66], to: 'brain', bed: 'neuron' },
  { id: 'neck', name: 'NECK', p: [0, 1.52], to: 'brain', bed: 'muscle' },
  { id: 'shoulder-l', name: 'LEFT SHOULDER', p: [0.18, 1.44], to: 'brachial-l', bed: 'muscle' },
  { id: 'shoulder-r', name: 'RIGHT SHOULDER', p: [-0.18, 1.44], to: 'brachial-r', bed: 'muscle' },
  { id: 'chest-l', name: 'LEFT CHEST', p: [0.09, 1.33], to: 'lung-l', bed: 'alveoli' },
  { id: 'chest-r', name: 'RIGHT CHEST', p: [-0.09, 1.33], to: 'lung-r', bed: 'alveoli' },
  { id: 'heart', name: 'HEART', p: [0.03, 1.27], to: 'heart', bed: 'arterioles' },
  { id: 'arm-l', name: 'LEFT ARM', p: [0.24, 1.15], to: 'brachial-l', bed: 'muscle' },
  { id: 'arm-r', name: 'RIGHT ARM', p: [-0.24, 1.15], to: 'brachial-r', bed: 'muscle' },
  { id: 'hand-l', name: 'LEFT HAND', p: [0.28, 0.82], to: 'hand-l', bed: 'skin' },
  { id: 'hand-r', name: 'RIGHT HAND', p: [-0.28, 0.82], to: 'hand-r', bed: 'skin' },
  { id: 'belly', name: 'STOMACH / BELLY', p: [0, 1.06], to: 'gut', bed: 'villi' },
  { id: 'back-low', name: 'LOWER BACK (KIDNEYS)', p: [0, 1.0], to: 'kidney-l', bed: 'glomerulus' },
  { id: 'hip-l', name: 'LEFT HIP', p: [0.11, 0.92], to: 'femoral-l', bed: 'muscle' },
  { id: 'hip-r', name: 'RIGHT HIP', p: [-0.11, 0.92], to: 'femoral-r', bed: 'muscle' },
  { id: 'thigh-l', name: 'LEFT THIGH', p: [0.1, 0.72], to: 'femoral-l', bed: 'muscle' },
  { id: 'thigh-r', name: 'RIGHT THIGH', p: [-0.1, 0.72], to: 'femoral-r', bed: 'muscle' },
  { id: 'knee-l', name: 'LEFT KNEE', p: [0.09, 0.5], to: 'knee-l', bed: 'cartilage' },
  { id: 'knee-r', name: 'RIGHT KNEE', p: [-0.09, 0.5], to: 'knee-r', bed: 'cartilage' },
  { id: 'calf-l', name: 'LEFT SHIN', p: [0.09, 0.32], to: 'tibia-l', bed: 'bone' },
  { id: 'calf-r', name: 'RIGHT SHIN', p: [-0.09, 0.32], to: 'tibia-r', bed: 'bone' },
  { id: 'ankle-l', name: 'LEFT ANKLE (ACHILLES)', p: [0.1, 0.1], to: 'foot-l', bed: 'tendon' },
  { id: 'ankle-r', name: 'RIGHT ANKLE (ACHILLES)', p: [-0.1, 0.1], to: 'foot-r', bed: 'tendon' },
  { id: 'foot-l', name: 'LEFT FOOT', p: [0.11, 0.03], to: 'foot-l', bed: 'skin' },
  { id: 'foot-r', name: 'RIGHT FOOT', p: [-0.11, 0.03], to: 'foot-r', bed: 'skin' },
];

// Seen from behind: the places only the back shows (the body's left on the viewer's left)
export const BACK_REGIONS = [
  { id: 'head-back', name: 'BACK OF THE HEAD', p: [0, 1.66], to: 'brain', bed: 'neuron' },
  { id: 'neck-back', name: 'BACK OF THE NECK', p: [0, 1.52], to: 'brain', bed: 'muscle' },
  { id: 'blade-l', name: 'LEFT SHOULDER BLADE', p: [0.11, 1.38], to: 'subclavian-l', bed: 'muscle' },
  { id: 'blade-r', name: 'RIGHT SHOULDER BLADE', p: [-0.11, 1.38], to: 'subclavian-r', bed: 'muscle' },
  { id: 'back-up', name: 'UPPER BACK (THE SPINE)', p: [0, 1.28], to: 'thoracic-aorta', bed: 'nerve' },
  { id: 'lumbar', name: 'LOWER BACK', p: [0, 1.04], to: 'abdominal-aorta', bed: 'muscle' },
  { id: 'kidney-l', name: 'LEFT KIDNEY', p: [0.07, 1.1], to: 'kidney-l', bed: 'glomerulus' },
  { id: 'kidney-r', name: 'RIGHT KIDNEY', p: [-0.07, 1.1], to: 'kidney-r', bed: 'glomerulus' },
  { id: 'elbow-l', name: 'LEFT ELBOW', p: [0.24, 1.1], to: 'brachial-l', bed: 'tendon' },
  { id: 'elbow-r', name: 'RIGHT ELBOW', p: [-0.24, 1.1], to: 'brachial-r', bed: 'tendon' },
  { id: 'buttock-l', name: 'LEFT BUTTOCK', p: [0.08, 0.88], to: 'femoral-l', bed: 'muscle' },
  { id: 'buttock-r', name: 'RIGHT BUTTOCK', p: [-0.08, 0.88], to: 'femoral-r', bed: 'muscle' },
  { id: 'hamstring-l', name: 'LEFT HAMSTRING', p: [0.1, 0.7], to: 'femoral-l', bed: 'muscle' },
  { id: 'hamstring-r', name: 'RIGHT HAMSTRING', p: [-0.1, 0.7], to: 'femoral-r', bed: 'muscle' },
  { id: 'knee-back-l', name: 'BACK OF THE LEFT KNEE', p: [0.09, 0.5], to: 'popliteal-l', bed: 'arterioles' },
  { id: 'knee-back-r', name: 'BACK OF THE RIGHT KNEE', p: [-0.09, 0.5], to: 'popliteal-r', bed: 'arterioles' },
  { id: 'calf-back-l', name: 'LEFT CALF (BEHIND)', p: [0.09, 0.32], to: 'popliteal-l', bed: 'muscle' },
  { id: 'calf-back-r', name: 'RIGHT CALF (BEHIND)', p: [-0.09, 0.32], to: 'popliteal-r', bed: 'muscle' },
  { id: 'achilles-l', name: 'LEFT ACHILLES TENDON', p: [0.1, 0.12], to: 'foot-l', bed: 'tendon' },
  { id: 'achilles-r', name: 'RIGHT ACHILLES TENDON', p: [-0.1, 0.12], to: 'foot-r', bed: 'tendon' },
  { id: 'heel-l', name: 'LEFT HEEL', p: [0.1, 0.03], to: 'foot-l', bed: 'skin' },
  { id: 'heel-r', name: 'RIGHT HEEL', p: [-0.1, 0.03], to: 'foot-r', bed: 'skin' },
];

export const sensationOf = id => SENSATIONS.find(s => s.id === id) ?? SENSATIONS[0];

/** The region nearest a point (x, y) in the voyage's frame, on the front (default) or the back. */
export function regionAt(x, y, side = 'front') {
  let best = REGIONS[0], d = Infinity;
  for (const r of side === 'back' ? BACK_REGIONS : REGIONS) {
    const e = Math.hypot(r.p[0] - x, (r.p[1] - y) * 0.8);
    if (e < d) { d = e; best = r; }
  }
  return best;
}

/** Where a spot goes inside: the sensation's own place (a nerve for pins and needles, the gut for a rumble), else the
 *  region's (a tendon at the ankle). */
export function bedFor(spot) {
  return sensationOf(spot.sensation).bed ?? regionAt(spot.x, spot.y, spot.side).bed;
}

/** A SOMABUOY's ping rate (Hz) for a sensation: the pulse (bpm/60) for a throb, else the word's. */
export function pingHz(sensation, bpm = 64) {
  const s = sensationOf(sensation);
  if (s.hz === 'pulse') return bpm / 60;
  if (s.hz === 'spikes') return 0.7;
  return s.hz;
}

/** The heat map: each spot a source, its response falling off as a screened Green's function, e^(-r/λ)/(r + r₀)
 *  (the programme's kernel; the width λ the picture's); intensity 0 to 3 scales it. A spot on the other side of the
 *  body (front or back) reaches through it, weakened. Pure: a value at (x, y). */
export function heatAt(spots, x, y, { lambda = 0.06, r0 = 0.02, side = 'front', through = 0.25 } = {}) {
  let h = 0;
  for (const s of spots) {
    const r = Math.hypot(s.x - x, s.y - y);
    h += ((s.side ?? 'front') === side ? 1 : through) * (s.intensity / 3) * Math.exp(-r / lambda) * r0 / (r + r0);
  }
  return h;
}

/** The voyage's address for going inside a spot: the flight from the heart, the bed, the buoy to launch. */
export function voyageHref(spot) {
  const r = regionAt(spot.x, spot.y, spot.side);
  const q = new URLSearchParams({ from: 'heart', to: r.to, view: 'inside', bed: bedFor(spot), buoy: spot.sensation, i: String(spot.intensity), spot: spot.id, back: 'bodymap' });
  return `./voyage.html?${q}`;
}

/** Penfield's order along the somatosensory strip, from the top (by the midline) down the side (Penfield and
 *  Rasmussen 1950): the genitals and toes, foot, leg, hip, trunk, neck, head, shoulder, arm, elbow, forearm, wrist,
 *  hand, the fingers and thumb, eye, nose, face, lips, teeth and gums, jaw, tongue, the throat, the abdomen's organs. */
export const HOMUNCULUS = ['toes', 'foot', 'leg', 'hip', 'trunk', 'neck', 'head', 'shoulder', 'arm', 'elbow', 'forearm', 'wrist', 'hand',
  'fingers', 'thumb', 'eye', 'nose', 'face', 'lips', 'teeth and gums', 'jaw', 'tongue', 'throat', 'the abdomen\'s organs'];
/** Where a region sits in that order. */
export function homunculusPart(regionId) {
  const id = regionId.replace(/-(l|r)$/, '');
  const table = { foot: 'foot', heel: 'foot', achilles: 'foot', ankle: 'foot', 'calf-back': 'leg', calf: 'leg', shin: 'leg', knee: 'leg', 'knee-back': 'leg',
    hamstring: 'leg', thigh: 'leg', buttock: 'hip', hip: 'hip', 'back-up': 'trunk', lumbar: 'trunk', 'back-low': 'the abdomen\'s organs', kidney: 'the abdomen\'s organs',
    belly: 'the abdomen\'s organs', heart: 'trunk', chest: 'trunk', blade: 'shoulder', shoulder: 'shoulder', arm: 'arm', elbow: 'elbow', hand: 'hand',
    neck: 'neck', 'neck-back': 'neck', head: 'head', 'head-back': 'head' };
  return table[id] ?? 'trunk';
}

/** Where on the somatosensory strip a region is mapped (Penfield's homunculus, sourced as its layout): the leg and the
 *  foot at the top and down the midline, then the trunk, the arm, the hand (large), the face low on the side; the
 *  organs' feelings are the insula's. */
export function homunculusOf(regionId) {
  const id = regionId.replace(/-(l|r)$/, '');
  if (/foot|heel|achilles|ankle|calf|shin|knee|hamstring|thigh|buttock|hip/.test(id)) return 'the leg and foot: at the top of the strip, down the midline';
  if (/hand/.test(id)) return 'the hand: halfway down the side, a large patch';
  if (/arm|elbow|shoulder|blade/.test(id)) return 'the arm and shoulder: high on the side, above the hand';
  if (/head|neck/.test(id)) return 'the head and neck: between the hand and the face';
  if (/belly|kidney|heart|chest/.test(id)) return 'the inside of the body: mapped weakly here; felt in the insula';
  return 'the trunk: near the top, beside the leg';
}

/** The brain for a spot: the somatosensory cortex on the other side (the pathways cross), or the insula. */
export function brainHref(spot, where = 's1') {
  const r = regionAt(spot.x, spot.y, spot.side);
  const left = spot.x > 0.01, mid = Math.abs(spot.x) <= 0.01;
  const to = where === 'insula' ? (left ? 'insula-r' : 'insula-l') : mid ? 's1-l' : left ? 's1-r' : 's1-l';
  const q = new URLSearchParams({ from: 'heart', to, view: 'inside', bed: 'neuron', buoy: spot.sensation, i: String(spot.intensity), spot: `${spot.id}-${where}`, back: 'bodymap',
    map: where === 'insula' ? `${r.name.toLowerCase()}: felt here, the body's state as a feeling` : `${r.name.toLowerCase()}: ${homunculusOf(r.id)}` });
  if (where !== 'insula') q.set('part', homunculusPart(r.id));
  return `./voyage.html?${q}`;
}

// A made-up example (public): not anyone's scan.
export const EXAMPLE = [
  { id: 'ex1', x: -0.09, y: 0.5, sensation: 'aching', intensity: 2, feeling: 'sadness' },
  { id: 'ex2', x: 0.0, y: 1.06, sensation: 'booming', intensity: 2, feeling: 'anxiety' },
  { id: 'ex3', x: 0.28, y: 0.82, sensation: 'tingling', intensity: 1, feeling: '' },
  { id: 'ex4', x: 0.0, y: 1.33, sensation: 'tight', intensity: 3, feeling: 'fear' },
];
