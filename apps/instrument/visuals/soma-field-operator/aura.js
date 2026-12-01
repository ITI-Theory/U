// aura.js: THE FIELD AROUND YOU (aura.html; ISS-127, the chats' emf-projection, 20260830_150157: "the emotional state
// as a model projected into a 3D EMF of light, feeding back through the eyes; no body sensors"). The body map's spots
// (kept in this browser only, usm-bodymap-v1; or its EXAMPLE, ?example=1) as a field of light round the real body
// (BodyParts3D's skin, CC BY 4.0): shells of points along the skin's normals, each lit by the body map's heat at that
// place (bodymap-data.js heatAt, the programme's screened Green's function), front or back, fading outward, in the
// colour of the feeling that dominates there and pulsing outward at its rhythm (pingHz: a throb at the pulse). A calm
// field everywhere else. INTERPRETIVE: a picture of what was marked, not a measurement. For a projector or a tablet:
// PROJECT hides the panel (?ui=clean).

import * as THREE from 'three';
import { OrbitControls } from 'three/examples/jsm/controls/OrbitControls.js';
import { loadAnatomy, worldVertices, ANATOMY_CREDIT } from './anatomy3d.js';
import { EXAMPLE, heatAt, sensationOf, pingHz } from './bodymap-data.js';

const $ = id => document.getElementById(id);
const params = new URLSearchParams(location.search);
const SHELLS = [0.012, 0.03, 0.05, 0.075, 0.1, 0.13];
const CALM = new THREE.Color('#3a6ad0');

function spotsNow() {
  if (params.get('example') === '1') return { spots: EXAMPLE.map(s => ({ ...s })), from: "the body map's example" };
  try {
    const s = JSON.parse(localStorage.getItem('usm-bodymap-v1')) ?? [];
    return { spots: Array.isArray(s) ? s : [], from: 'your body map (this browser only)' };
  } catch {
    return { spots: [], from: 'your body map (this browser only)' };
  }
}

/** The field's points: each skin vertex pushed out along its normal to every shell, with the heat there, the
 *  dominant feeling's colour and rhythm. Pure on its inputs (positions and normals in metres, the voyage's frame). */
export function fieldPoints(positions, normals, spots, { stride = 2 } = {}) {
  const out = { pos: [], colour: [], heat: [], hz: [], shell: [] };
  for (let i = 0; i < positions.length / 3; i += stride) {
    const x = positions[i * 3], y = positions[i * 3 + 1], z = positions[i * 3 + 2];
    const nx = normals[i * 3], ny = normals[i * 3 + 1], nz = normals[i * 3 + 2];
    const side = nz >= 0 ? 'front' : 'back';
    // the feeling that dominates here: the spot whose own heat is the largest
    let best = null, bestH = 0, h = 0;
    for (const s of spots) {
      // a wider spread than the map's own heat (lambda 0.06 m): a field round the body, not a spot on the skin
      const one = heatAt([s], x, y, { side, lambda: 0.13, r0: 0.05 });
      h += one;
      if (one > bestH) { bestH = one; best = s; }
    }
    const lit = Math.min(1, h * 2.2);
    const c = lit > 0.02 && best ? new THREE.Color(sensationOf(best.sensation).colour).lerp(CALM, 1 - Math.min(1, lit * 1.4)) : CALM;
    const rate = best && lit > 0.02 ? pingHz(best.sensation) : 0.12;
    SHELLS.forEach((d, k) => {
      out.pos.push(x + nx * d, y + ny * d, z + nz * d);
      out.colour.push(c.r, c.g, c.b);
      out.heat.push(Math.max(0.1, lit) * Math.exp(-d / 0.09));
      out.hz.push(rate);
      out.shell.push(k);
    });
  }
  return out;
}

const VERT = `
attribute vec3 colour; attribute float heat; attribute float hz; attribute float shell;
uniform float time; uniform float size;
varying vec3 vColour; varying float vAlpha;
void main() {
  // the pulse travels outward: each shell a little later than the one inside it
  float wave = 0.55 + 0.45 * sin(6.2831853 * hz * time - shell * 0.9);
  vColour = colour;
  vAlpha = heat * wave;
  vec4 mv = modelViewMatrix * vec4(position, 1.0);
  gl_PointSize = size * (0.4 + 1.6 * heat) / -mv.z;
  gl_Position = projectionMatrix * mv;
}`;
const FRAG = `
varying vec3 vColour; varying float vAlpha;
void main() {
  float r = length(gl_PointCoord - 0.5);
  if (r > 0.5) discard;
  gl_FragColor = vec4(vColour, vAlpha * smoothstep(0.5, 0.0, r));
}`;

async function main() {
  if (params.get('ui') === 'clean') document.body.classList.add('clean');
  const { spots, from } = spotsNow();
  $('au-from').textContent = spots.length ? `From ${from}: ${spots.length} ${spots.length === 1 ? 'place' : 'places'} marked.` : `Nothing marked yet in ${from}: the field is calm. Mark a feeling on the body map, or see the example.`;
  $('au-spots').innerHTML = spots.map(s => { const f = sensationOf(s.sensation); return `<span style="background:${f.colour}">${f.label.toLowerCase()}</span>`; }).join('')
    + (spots.length ? '' : ' <a href="./aura.html?example=1">THE EXAMPLE ▸</a>');
  $('au-credit').textContent = ANATOMY_CREDIT;
  $('au-full').onclick = () => document.documentElement.requestFullscreen?.().catch(() => {});
  $('au-clean').onclick = () => document.body.classList.add('clean');
  addEventListener('keydown', e => { if (e.key === 'Escape') document.body.classList.remove('clean'); });
// the way back from PROJECT, on the screen too (the author's UAT, 1 Dec: "clicked on project ... all blank ... stuck")
$('au-back').onclick = () => document.body.classList.remove('clean');

  const renderer = new THREE.WebGLRenderer({ antialias: true, preserveDrawingBuffer: true });
  renderer.setPixelRatio(Math.min(2, devicePixelRatio));
  renderer.setSize(innerWidth, innerHeight);
  $('au-view').appendChild(renderer.domElement);
  const scene = new THREE.Scene();
  scene.background = new THREE.Color('#000000');
  const camera = new THREE.PerspectiveCamera(32, innerWidth / innerHeight, 0.05, 20);
  camera.position.set(0, 1.0, 3.4);
  const controls = new OrbitControls(camera, renderer.domElement);
  controls.target.set(0, 0.92, 0);
  controls.enableDamping = true;
  controls.autoRotate = true;
  controls.autoRotateSpeed = 0.5;
  scene.add(new THREE.AmbientLight('#ffffff', 0.6));

  const { parts } = await loadAnatomy();
  const skin = parts.skin;
  const pos = worldVertices(skin);
  const geoSkin = new THREE.BufferGeometry();
  geoSkin.setAttribute('position', new THREE.BufferAttribute(pos, 3));
  if (skin.geometry.index) geoSkin.setIndex(skin.geometry.index.clone());
  geoSkin.computeVertexNormals();
  scene.add(new THREE.Mesh(geoSkin, new THREE.MeshBasicMaterial({ color: '#0d1830', transparent: true, opacity: 0.55, depthWrite: true })));
  const field = fieldPoints(pos, geoSkin.attributes.normal.array, spots);
  const geo = new THREE.BufferGeometry();
  geo.setAttribute('position', new THREE.Float32BufferAttribute(field.pos, 3));
  geo.setAttribute('colour', new THREE.Float32BufferAttribute(field.colour, 3));
  geo.setAttribute('heat', new THREE.Float32BufferAttribute(field.heat, 1));
  geo.setAttribute('hz', new THREE.Float32BufferAttribute(field.hz, 1));
  geo.setAttribute('shell', new THREE.Float32BufferAttribute(field.shell, 1));
  const mat = new THREE.ShaderMaterial({ vertexShader: VERT, fragmentShader: FRAG, transparent: true, depthWrite: false, blending: THREE.AdditiveBlending,
    uniforms: { time: { value: 0 }, size: { value: 40 * Math.min(2, devicePixelRatio) } } });
  scene.add(new THREE.Points(geo, mat));

  addEventListener('resize', () => {
    camera.aspect = innerWidth / innerHeight;
    camera.updateProjectionMatrix();
    renderer.setSize(innerWidth, innerHeight);
  });
  const clock = new THREE.Clock();
  renderer.setAnimationLoop(() => {
    mat.uniforms.time.value = clock.getElapsedTime();
    controls.update();
    renderer.render(scene, camera);
  });
  const lit = field.heat.filter((h, i) => field.shell[i] === 0 && h > 0.1).length;
  window.aura = { ready: true, points: field.heat.length, spots: spots.length, lit, controls };
}

window.aura = { ready: false };
main().catch(e => { window.aura = { ready: true, error: String(e) }; $('au-from').textContent = `The field could not be drawn: ${e.message}`; });
