// filaments-page.js: the page for filaments.js (filaments.html?preset=cell|web&phi=0.5): one renderer, a slow drift
// through the scene (the mouse turns the head, the wheel moves on and back), the preset switched in place
import * as THREE from 'three';
import { createFilamentWorld, PRESETS } from './filaments.js';

const $ = id => document.getElementById(id);
const params = new URLSearchParams(location.search);
const renderer = new THREE.WebGLRenderer({ canvas: $('fl-view'), antialias: true });
renderer.setPixelRatio(Math.min(devicePixelRatio, 2));
renderer.toneMapping = THREE.ACESFilmicToneMapping;
const scene = new THREE.Scene();
const camera = new THREE.PerspectiveCamera(62, 1, 0.1, 2000);
let world = null, phi = Math.min(1, Math.max(0, Number(params.get('phi') ?? 0.5) || 0.5)), drift = true, z = 0;
const look = { x: 0, y: 0, tx: 0, ty: 0 };

function show(preset) {
  if (world) { scene.remove(world.group); world.dispose(); }
  world = createFilamentWorld(PRESETS[preset] ? preset : 'cell');
  scene.add(world.group); scene.fog = world.fog; scene.background = world.background;
  $('fl-name').innerHTML = `${world.name} <small>${world.scale}</small>`;
  $('fl-caption').textContent = world.caption;
  $('fl-legend').innerHTML = world.legend.map(([c, l]) => `<div style="color:${c}"><i style="background:${c}"></i>${l}</div>`).join('');
  for (const b of document.querySelectorAll('[data-preset]')) b.classList.toggle('is-on', b.dataset.preset === world.preset);
  const q = new URLSearchParams(location.search); q.set('preset', world.preset); history.replaceState(null, '', `${location.pathname}?${q}`);
  z = 0;
}
document.querySelector('.fl-bar').addEventListener('click', e => {
  const b = e.target.closest('[data-preset]'); if (b) show(b.dataset.preset);
});
$('fl-phi').value = phi;
$('fl-phi').addEventListener('input', e => { phi = Number(e.target.value); });
$('fl-drift').addEventListener('click', e => { drift = !drift; e.target.classList.toggle('is-on', drift); });
addEventListener('pointermove', e => { look.tx = -(e.clientX / innerWidth - 0.5) * 0.9; look.ty = -(e.clientY / innerHeight - 0.5) * 0.5; });
addEventListener('wheel', e => { z = Math.max(-170, Math.min(40, z - e.deltaY * 0.05)); }, { passive: true });
function resize() { renderer.setSize(innerWidth, innerHeight, false); camera.aspect = innerWidth / innerHeight; camera.updateProjectionMatrix(); }
addEventListener('resize', resize); resize();
show(params.get('preset') || 'cell');

const t0 = performance.now();
function frame(now) {
  const t = (now - t0) / 1000;
  if (drift) z = Math.max(-170, z - 0.02 * (0.5 + phi));
  look.x += (look.tx - look.x) * 0.05; look.y += (look.ty - look.y) * 0.05;
  camera.position.set(Math.sin(t * 0.05) * 6, Math.sin(t * 0.07) * 4, z);
  camera.rotation.set(look.y, look.x + Math.sin(t * 0.03) * 0.06, 0, 'YXZ');
  world.update(t, phi);
  renderer.render(scene, camera);
  requestAnimationFrame(frame);
}
requestAnimationFrame(frame);
window.filaments = { get preset() { return world.preset; }, show, get objects() { let n = 0; world.group.traverse(() => n++); return n; } };
