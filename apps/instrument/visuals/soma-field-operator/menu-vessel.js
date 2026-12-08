// menu-vessel.js: THE MAIN MENU's live vessel (ISS-160; the author, 7 Dec: "for the default sub only ... sketch the
// interior with the rooms? nightclub etc? makes a visual point that it has rooms ... that view rotates for say 5-10s.
// then the machine morphs smallest -> largest -> default ... make it more emf ... really BUZZZZZ. so this shows it's a
// soma field, and diff zoom shapes"). One loop, about half a minute:
//   THE ROOMS   the sub in cutaway, turning: the hull's wire faint, the 13 rooms inside on two decks (the model's list,
//               pages.js ROOMS), each named; a name is a door (its room's first door)
//   THE FORMS   it becomes each level's own body in turn, the smallest (a wave packet) to the largest (a node of the
//               cosmic web), point by point (vessel-forms.js: every form the same 64 lines of 48 points), then the sub
//   THE FIELD   all the while, field lines round it, a dipole's, buzzing: a fast flicker running along them, the hull's
//               wire shivering with it. Interpretive: the vessel as a soma field, not a drawing of a measured one.
// Light on the GPU: loaded only where WebGL runs and motion is wanted (menu.js), one pixel a pixel, about 30 frames a
// second, stopped while the page is hidden. The still picture stays underneath, for everything else.
import * as THREE from 'three';
import { FORMS, formLines, resample, MORPH } from './vessel-forms.js';
import { hullLines, zAt, CANOPY } from './vessel-hull.js';

const ROOMS_S = 8, STEP_S = 1.0, HOME_S = 1.4;
const ORDER = Object.keys(FORMS).filter(k => k !== 'ship' && k !== 'marble' && FORMS[k].floors.length);

// a form as 64 x 48 points, scaled so its farthest point is 2 from the middle (the sub is 4 long)
function formPoints(id) {
  const ship = hullLines(24, 0).map(l => l.pts);
  const p = resample(formLines(id, ship));
  let far = 0;
  for (let i = 0; i < p.length; i += 3) far = Math.max(far, Math.hypot(p[i], p[i + 1], p[i + 2]));
  const k = 2 / (far || 1);
  for (let i = 0; i < p.length; i++) p[i] *= k;
  return p;
}

// polylines (Float32Array of L lines x P points) as line segments, with each vertex's place along its line and its line
function segments(L, P) {
  const s = [], id = [], idx = [];
  for (let k = 0; k < L; k++) for (let i = 0; i < P - 1; i++) { s.push(i / (P - 1), (i + 1) / (P - 1)); id.push(k, k); idx.push(k * P + i, k * P + i + 1); }
  const g = new THREE.BufferGeometry();
  g.setAttribute('position', new THREE.Float32BufferAttribute(new Float32Array(idx.length * 3), 3));
  g.setAttribute('aS', new THREE.Float32BufferAttribute(s, 1));
  g.setAttribute('aLine', new THREE.Float32BufferAttribute(id, 1));
  return { g, idx };
}
const fill = (g, idx, pts) => { const a = g.attributes.position.array; idx.forEach((j, n) => { a[n * 3] = pts[j * 3]; a[n * 3 + 1] = pts[j * 3 + 1]; a[n * 3 + 2] = pts[j * 3 + 2]; }); g.attributes.position.needsUpdate = true; };

// THE BUZZ: a flicker running along each line, fast, with a noise on top; the wire shivers a little with it
const buzz = (color, alpha, shiver, speed) => new THREE.ShaderMaterial({
  transparent: true, depthWrite: false, blending: THREE.AdditiveBlending,
  uniforms: { uTime: { value: 0 }, uAlpha: { value: alpha }, uColor: { value: new THREE.Color(color) } },
  vertexShader: `attribute float aS; attribute float aLine; uniform float uTime; varying float vS; varying float vLine;
    void main() { vS = aS; vLine = aLine; vec3 p = position;
      float j = sin(uTime * 97.0 + aLine * 7.3 + aS * 41.0) * sin(uTime * 61.0 + aLine * 2.1);
      p += normalize(p + vec3(1e-4)) * j * ${shiver.toFixed(4)};
      gl_Position = projectionMatrix * modelViewMatrix * vec4(p, 1.0); }`,
  fragmentShader: `uniform float uTime; uniform float uAlpha; uniform vec3 uColor; varying float vS; varying float vLine;
    void main() { float run = 0.5 + 0.5 * sin(vS * 80.0 - uTime * ${speed.toFixed(1)} + vLine * 3.1);
      float n = fract(sin(floor(uTime * 40.0) * 12.9898 + vLine * 78.233) * 43758.5453);
      gl_FragColor = vec4(uColor, uAlpha * (0.35 + 0.65 * run) * (0.7 + 0.3 * n)); }`,
});

export function startMenuVessel(back, rooms) {
  const canvas = document.createElement('canvas');
  canvas.className = 'mm-vessel';
  back.classList.add('is-live');
  back.prepend(canvas);
  const labels = document.createElement('div');
  labels.className = 'mm-vrooms';
  document.body.append(labels);
  const caption = document.createElement('div');
  caption.className = 'mm-vform';
  document.body.append(caption);

  const renderer = new THREE.WebGLRenderer({ canvas, antialias: false, alpha: true, powerPreference: 'low-power' });
  renderer.setPixelRatio(1);
  const scene = new THREE.Scene();
  const camera = new THREE.PerspectiveCamera(34, 1, 0.1, 100);
  camera.position.set(0, 1.4, 8.2);
  camera.lookAt(0, 0, 0);
  const vessel = new THREE.Group();
  scene.add(vessel);

  // the wire: one geometry, morphed form to form
  const { lines: L, points: P } = MORPH;
  const forms = Object.fromEntries(['ship', ...ORDER].map(id => [id, formPoints(id)]));
  const hull = segments(L, P);
  const hullMat = buzz('#8fe9ff', 0.55, 0.012, 30);
  vessel.add(new THREE.LineSegments(hull.g, hullMat));
  const now = new Float32Array(L * P * 3);

  // THE FIELD: a dipole's lines along the vessel's axis (r = s sin² θ), on three shells, twelve round
  const FL = 36, FP = 64, fieldPts = new Float32Array(FL * FP * 3);
  for (let k = 0; k < FL; k++) {
    const phi = (k % 12) / 12 * Math.PI * 2, shell = [2.4, 3.1, 3.9][Math.floor(k / 12)];
    for (let i = 0; i < FP; i++) {
      const th = 0.16 + (i / (FP - 1)) * (Math.PI - 0.32), r = shell * Math.sin(th) ** 2;
      fieldPts.set([r * Math.sin(th) * Math.cos(phi), r * Math.sin(th) * Math.sin(phi), r * Math.cos(th)], (k * FP + i) * 3);
    }
  }
  const field = segments(FL, FP);
  fill(field.g, field.idx, fieldPts);
  const fieldMat = buzz('#b07bff', 0.34, 0.02, 60);
  const fieldLines = new THREE.LineSegments(field.g, fieldMat);
  vessel.add(fieldLines);

  // THE ROOMS: two decks inside the hull; the cockpit under the canopy, the engine room at the tail
  const deckY = [0.14, -0.24];
  const placeOf = (r, n) => {
    if (r.id === 'cockpit') return [0, 0.42, zAt(CANOPY.u)];
    if (r.id === 'engine-room') return [0, -0.2, zAt(0.82)];
    const k = n, deck = k % 2, slot = Math.floor(k / 2), z = 1.35 - slot * 0.42;
    return [(slot % 2 ? -1 : 1) * 0.16, deckY[deck], z];
  };
  let n = 0;
  const boxes = new THREE.Group();
  const boxMat = new THREE.LineBasicMaterial({ color: '#e2c27e', transparent: true, opacity: 0.7 });
  const roomAt = rooms.map(r => {
    const at = placeOf(r, ['cockpit', 'engine-room'].includes(r.id) ? -1 : n++);
    const box = new THREE.LineSegments(new THREE.EdgesGeometry(new THREE.BoxGeometry(0.26, 0.2, 0.3)), boxMat);
    box.position.set(...at);
    boxes.add(box);
    const a = document.createElement('a');
    a.className = 'mm-vroom';
    a.href = `./${r.doors?.[0]?.[0] ?? `index.html?room=${r.id}`}`;
    a.textContent = r.name.replace(/^THE /, '');
    a.title = r.note ?? r.name;
    labels.append(a);
    return { id: r.id, at: new THREE.Vector3(...at), a };
  });
  vessel.add(boxes);

  // the loop: THE ROOMS turning, then THE FORMS smallest to largest, then home to the sub
  const seq = ['ship', ...ORDER, 'ship'];
  const cycle = ROOMS_S + ORDER.length * STEP_S + HOME_S;
  const state = { phase: 'rooms', form: 'ship', t: 0 };
  const ease = x => x * x * (3 - 2 * x);
  function formAt(t) {
    if (t < ROOMS_S) return { a: 'ship', b: 'ship', f: 0, rooms: 1 - ease(Math.max(0, (t - ROOMS_S + 0.8) / 0.8)) };
    const u = t - ROOMS_S;
    if (u < ORDER.length * STEP_S) { const k = Math.floor(u / STEP_S), f = Math.min(1, (u - k * STEP_S) / (STEP_S * 0.6)); return { a: seq[k], b: seq[k + 1], f: ease(f), rooms: 0 }; }
    const f = Math.min(1, (u - ORDER.length * STEP_S) / HOME_S);
    return { a: ORDER.at(-1), b: 'ship', f: ease(f), rooms: ease(Math.max(0, (f - 0.6) / 0.4)) };
  }

  const v = new THREE.Vector3();
  function size() {
    const w = innerWidth, h = innerHeight;
    renderer.setSize(w, h, false);
    camera.aspect = w / h;
    camera.updateProjectionMatrix();
    const half = Math.tan((camera.fov / 2) * Math.PI / 180) * camera.position.length() * camera.aspect;
    vessel.position.x = half * 0.36;   // to the right of the tiles
  }
  size();
  addEventListener('resize', size);

  let last = 0, acc = 0, running = true, raf = 0;
  const t0 = performance.now();
  function frame(ms) {
    raf = requestAnimationFrame(frame);
    acc += ms - last; last = ms;
    if (acc < 33) return;                                    // about 30 frames a second
    acc = 0;
    const t = ((ms - t0) / 1000) % cycle, time = (ms - t0) / 1000;
    const m = formAt(t), A = forms[m.a], B = forms[m.b];
    for (let i = 0; i < now.length; i++) now[i] = A[i] + (B[i] - A[i]) * m.f;
    fill(hull.g, hull.idx, now);
    hullMat.uniforms.uTime.value = fieldMat.uniforms.uTime.value = time;
    hullMat.uniforms.uAlpha.value = 0.3 + 0.35 * (1 - m.rooms);         // the hull faint while the rooms show
    boxMat.opacity = 0.7 * m.rooms;
    boxes.visible = m.rooms > 0.02;
    vessel.rotation.y = time * 0.32;
    vessel.rotation.x = 0.18 + Math.sin(time * 0.21) * 0.05;
    state.phase = m.rooms > 0.5 ? 'rooms' : 'forms';
    state.form = m.f > 0.5 ? m.b : m.a;
    state.t = t;
    renderer.render(scene, camera);
    // the room names, where their rooms are; a name nearer the eye brighter
    labels.style.opacity = String(m.rooms);
    labels.style.pointerEvents = m.rooms > 0.5 ? '' : 'none';
    if (m.rooms > 0.02) for (const r of roomAt) {
      v.copy(r.at); vessel.localToWorld(v);
      const depth = v.distanceTo(camera.position); v.project(camera);
      r.a.style.transform = `translate(${((v.x + 1) / 2) * innerWidth}px, ${((1 - v.y) / 2) * innerHeight}px) translate(-50%, -50%)`;
      r.a.style.opacity = String(Math.max(0.35, Math.min(1, (10 - depth) / 3)));
    }
    caption.textContent = state.phase === 'rooms' ? 'THE VESSEL · ITS ROOMS' : `${FORMS[state.form]?.name ?? ''}${FORMS[state.form]?.floors?.length ? ' · at its own level' : ''}`;
  }
  const go = () => { if (!running) { running = true; last = performance.now(); raf = requestAnimationFrame(frame); } };
  const halt = () => { running = false; cancelAnimationFrame(raf); };
  document.addEventListener('visibilitychange', () => (document.hidden ? halt() : go()));
  last = performance.now();
  raf = requestAnimationFrame(frame);
  return { get phase() { return state.phase; }, get form() { return state.form; }, get rooms() { return roomAt.length; }, get running() { return running; }, cycle, forms: ORDER.length };
}
