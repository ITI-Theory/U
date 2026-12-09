// filaments-page.js: the page for the zoomable structure (filaments.html?preset=cell|web|neurons|delta&phi=0.5): every
// generator in worlds.js, its presets as buttons, one renderer, a slow drift through the scene (the mouse turns the head,
// the wheel moves on and back), the preset switched in place
import * as THREE from 'three';
import { GENERATORS, WORLDS, createWorld, loadNumbers } from './worlds.js';
import { createSliceWorld } from './foam.js';
import { stereoMode, setStereoMode, renderStereo, STEREO_VIEW_MODES, cappedRatio, adaptiveQuality } from './stereo-depth.js';
import { toneWorld, lookOf, bioLook, setBioLook, onBioLook } from './bio-look.js';
import { CRAFTS, crewLines } from './crafts.js';

const $ = id => document.getElementById(id);
const params = new URLSearchParams(location.search);
const renderer = new THREE.WebGLRenderer({ canvas: $('fl-view'), antialias: true });
renderer.setPixelRatio(cappedRatio(innerWidth, innerHeight));
const quality = adaptiveQuality(() => resize());
renderer.toneMapping = THREE.ACESFilmicToneMapping;
const scene = new THREE.Scene();
const camera = new THREE.PerspectiveCamera(62, 1, 0.1, 2000);
let slice = params.get('slice') === '1', world = null, phi = Math.min(1, Math.max(0, Number(params.get('phi') ?? 0.5) || 0.5)), drift = true, z = 0;
const look = { x: 0, y: 0, tx: 0, ty: 0 };
// THE FIGURE FOR SCALE (ISS-159): the ship and a crew member beside it, ahead in view (shrunk with the ship, as in
// Fantastic Voyage), so the world has a size; on by default, FIGURE switches it (`soma-crew-figure`, the cockpit's too)
const FIGURE_KEY = 'soma-crew-figure';
const wire = (lines, color) => { const pos = []; for (const l of lines) for (let i = 1; i < l.length; i++) pos.push(...l[i - 1], ...l[i]);
  const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3));
  return new THREE.LineSegments(g, new THREE.LineBasicMaterial({ color, transparent: true, opacity: 0.9, fog: false })); };
const figure = new THREE.Group();
const figShip = wire(CRAFTS.sub.lines(), '#ffb347'); figShip.rotation.y = Math.PI * 0.62;
const figCrew = wire(crewLines(), '#5ee7ff'); figCrew.position.set(2.9, -0.95, 0.4); figCrew.scale.setScalar(0.62);
figure.add(figShip, figCrew); figure.position.set(3.2, -2.2, -11);
camera.add(figure); scene.add(camera);
let figureOn = (() => { try { return localStorage.getItem(FIGURE_KEY) !== 'off'; } catch { return true; } })();
function showFigure(on = figureOn) {
  figureOn = on; figure.visible = on;
  try { localStorage.setItem(FIGURE_KEY, on ? 'on' : 'off'); } catch { /* private mode */ }
  const b = $('fl-figure'); if (b) { b.textContent = `FIGURE · ${on ? 'ON' : 'OFF'}`; b.classList.toggle('is-on', on); }
}

function show(preset) {
  if (world) { scene.remove(world.group); world.dispose(); }
  const key = WORLDS[preset] ? preset : 'cell';
  world = slice && WORLDS[key].generator === 'foam' ? createSliceWorld(key) : createWorld(key);
  toneWorld(world.group); lookOf(world);
  scene.add(world.group); scene.fog = world.fog; scene.background = world.background;
  $('fl-name').innerHTML = `${world.name} <small>${world.scale}</small>`;
  $('fl-caption').textContent = world.caption;
  $('fl-file').textContent = `${WORLDS[key].generator.toUpperCase()} (${WORLDS[key].file})${world.slice ? ' · THE SLICE (foamHeight)' : ''}`;
  $('fl-legend').innerHTML = world.legend.map(([c, l]) => `<div style="color:${c}"><i style="background:${c}"></i>${l}</div>`).join('');
  for (const b of document.querySelectorAll('[data-preset]')) b.classList.toggle('is-on', b.dataset.preset === key);
  $('fl-slice').hidden = WORLDS[key].generator !== 'foam'; $('fl-slice').classList.toggle('is-on', !!world.slice);
  const q = new URLSearchParams(location.search); q.set('preset', key); if (world.slice) q.set('slice', '1'); else q.delete('slice'); history.replaceState(null, '', `${location.pathname}?${q}`);
  z = 0;
}
document.querySelector('.fl-bar').addEventListener('click', e => {
  const b = e.target.closest('[data-preset]'); if (b) show(b.dataset.preset);
});
$('fl-presets').innerHTML = GENERATORS.map(g => Object.entries(g.presets).map(([k, v]) => `<button type="button" data-preset="${k}" class="ui-own" title="${g.id} (${g.file})">${v.name.replace(/^THE /, '')} · ${v.scale}</button>`).join('')).join('<i></i>');
// 3D: the app's stereo setting (?stereo=half|full or the engine room's), toggled here too; the world's scale is
// hundreds of units, so the eyes are set wide
let stereo = stereoMode();
const stereoCam = new THREE.StereoCamera();
function setStereo(m) { stereo = m; $('fl-stereo').textContent = m === 'off' ? '3D' : `3D ${m.toUpperCase()}`; $('fl-stereo').classList.toggle('is-on', m !== 'off'); }
$('fl-stereo').addEventListener('click', () => { const m = STEREO_VIEW_MODES[(STEREO_VIEW_MODES.indexOf(stereo) + 1) % STEREO_VIEW_MODES.length]; setStereoMode(m); setStereo(m); });
addEventListener('storage', e => { if (e.key === 'soma-stereo') setStereo(stereoMode()); });
setStereo(stereo);
// THE LOOK (bio-look.js): NEON or WARM, the app's setting, switched here too
function showLook(l) { $('fl-look').textContent = `LOOK · ${l.toUpperCase()}`; $('fl-look').classList.toggle('is-on', l === 'warm'); if (world) lookOf(world, l); }
$('fl-look').addEventListener('click', () => setBioLook(bioLook() === 'warm' ? 'neon' : 'warm'));
onBioLook(showLook);
showLook(bioLook());
$('fl-phi').value = phi;
$('fl-phi').addEventListener('input', e => { phi = Number(e.target.value); });
$('fl-drift').addEventListener('click', e => { drift = !drift; e.target.classList.toggle('is-on', drift); });
addEventListener('pointermove', e => { look.tx = -(e.clientX / innerWidth - 0.5) * 0.9; look.ty = -(e.clientY / innerHeight - 0.5) * 0.5; });
addEventListener('wheel', e => { z = Math.max(-170, Math.min(40, z - e.deltaY * 0.05)); }, { passive: true });
function resize() { renderer.setPixelRatio(cappedRatio(innerWidth, innerHeight, quality.quality)); renderer.setSize(innerWidth, innerHeight, false); camera.aspect = innerWidth / innerHeight; camera.updateProjectionMatrix(); }
addEventListener('resize', resize); resize();
await loadNumbers();
show(params.get('preset') || 'cell');
// the neurons' avalanches: σ (2Φ) and the last avalanche's size, once a second
setInterval(() => { const st = world.stats; $('fl-stats').textContent = st ? `σ = ${st.sigma.toFixed(2)} ${st.sigma > 1.02 ? '(SUPERCRITICAL)' : st.sigma < 0.98 ? '(SUBCRITICAL)' : '(CRITICAL)'} · AVALANCHE ${st.avalanche || st.last}` : ''; }, 1000);

const t0 = performance.now();
let lastNow = 0;
function frame(now) {
  if (lastNow) quality.step(now - lastNow); lastNow = now;
  const t = (now - t0) / 1000;
  if (drift) z = Math.max(-170, z - 0.02 * (0.5 + phi));
  look.x += (look.tx - look.x) * 0.05; look.y += (look.ty - look.y) * 0.05;
  if (world.slice) { camera.position.set(Math.sin(t * 0.03) * 60, 120, 230 + z); camera.rotation.set(-0.5 + look.y, look.x + Math.sin(t * 0.02) * 0.2, 0, 'YXZ'); world.update(t, phi); renderStereo(renderer, scene, camera, stereoCam, 1.6, stereo); requestAnimationFrame(frame); return; }
  camera.position.set(Math.sin(t * 0.05) * 6, Math.sin(t * 0.07) * 4, z);
  camera.rotation.set(look.y, look.x + Math.sin(t * 0.03) * 0.06, 0, 'YXZ');
  world.update(t, phi);
  renderStereo(renderer, scene, camera, stereoCam, 1.6, stereo);
  requestAnimationFrame(frame);
}
requestAnimationFrame(frame);
$('fl-slice').addEventListener('click', () => { slice = !slice; show(new URLSearchParams(location.search).get('preset') || 'bone'); });
$('fl-figure')?.addEventListener('click', () => showFigure(!figureOn));
showFigure();
window.filaments = { get figure() { return figure.visible; }, get slice() { return !!world.slice; }, get preset() { return world.preset; }, get stereo() { return stereo; }, get look() { return bioLook(); }, show, get objects() { let n = 0; world.group.traverse(() => n++); return n; } };
