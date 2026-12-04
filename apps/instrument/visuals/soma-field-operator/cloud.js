// cloud.js: THE CLOUD GENERATOR (ISS-159; sherlock/Generators.lean, CLOUD: "glowing volumes: density by noise, lit
// from within"). One rule at two ends of the zoom: a density made of noise at several scales (fractal: each octave half
// the size and half the weight), lit by sources inside it, the light falling off through the medium it crosses.
// Raymarched in a shell round the ship (a volume, no surfaces), the ship's own field keeping a bubble clear.
//   cytoplasm  the crowded inside of a cell at the molecular floor: a glowing haze of proteins, ribosomes as the bright
//              grains, the light from fluorescent labels in it (GFP green, a red, a blue), thick and close
//   nebula     an emission nebula in the galactic disc: hydrogen glowing red (H-alpha) and oxygen teal round the hot
//              young stars inside it that light it, dark dust lanes across, the same noise a light year across
// Each world says its measured fill (the share of space whose density is over the threshold). Schematic, interpretive.
import * as THREE from 'three';
import { rng, gauss, specks, glowTexture } from './filaments.js';

// ---------------------------------------------------------------- the density, on the CPU (the shader's twin)
const fract = x => x - Math.floor(x);
const hash = (x, y, z) => fract(Math.sin(x * 12.9898 + y * 78.233 + z * 37.719) * 43758.5453);
function noise(x, y, z) {
  const ix = Math.floor(x), iy = Math.floor(y), iz = Math.floor(z);
  let fx = x - ix, fy = y - iy, fz = z - iz; fx = fx * fx * (3 - 2 * fx); fy = fy * fy * (3 - 2 * fy); fz = fz * fz * (3 - 2 * fz);
  const l = (a, b, t) => a + (b - a) * t, h = (a, b, c) => hash(ix + a, iy + b, iz + c);
  return l(l(l(h(0, 0, 0), h(1, 0, 0), fx), l(h(0, 1, 0), h(1, 1, 0), fx), fy), l(l(h(0, 0, 1), h(1, 0, 1), fx), l(h(0, 1, 1), h(1, 1, 1), fx), fy), fz);
}
/** The density at a point: fractal noise (four octaves), less the threshold; positive is inside the cloud. */
export function density(x, y, z, { scale, threshold }) {
  let s = 0, a = 0.5, f = 1 / scale;
  for (let o = 0; o < 4; o++) { s += a * noise(x * f, y * f, z * f); a *= 0.5; f *= 2.03; }
  return s - threshold;
}
/** The share of space inside the cloud, sampled. */
export function fill(P, n = 4000, seed = 3) {
  const r = rng(seed), s = P.scale * 8;
  let k = 0;
  for (let i = 0; i < n; i++) if (density((r() - 0.5) * s, (r() - 0.5) * s, (r() - 0.5) * s, P) > 0) k++;
  return k / n;
}

export const PRESETS = {
  cytoplasm: {
    name: 'THE CYTOPLASM', floor: 'molecular', scale: '10⁻⁸ m', background: '#020305', fog: ['#050a10', 0.006], behind: false,
    noise: 38, threshold: 0.47, mode: 0, cols: ['#3dff7a', '#ff4d6a', '#3d7bff'],
    caption: 'The crowded inside of a cell, a molecule\'s size: a glowing haze of proteins, ribosomes the bright grains, lit by fluorescent labels in it (green, red, blue). One rule: a density of noise at several scales, lit from within. Schematic.',
    legend: [['#3dff7a', 'LABEL (GFP)'], ['#ff4d6a', 'LABEL (RED)'], ['#3d7bff', 'LABEL (BLUE)'], ['#fff3dc', 'RIBOSOMES']],
  },
  nebula: {
    name: 'THE NEBULA', floor: 'galactic-disc', scale: '10¹⁷ m', background: '#010104', fog: ['#020108', 0.0022], behind: false,
    noise: 110, threshold: 0.5, mode: 1, cols: ['#ff3d5a', '#3dffd8', '#ffd27a'],
    caption: 'An emission nebula: hydrogen glowing red and oxygen teal round the hot young stars inside it that light it, dark dust lanes across. The same rule as the cytoplasm\'s: noise at several scales, lit from within, a light year across. Schematic.',
    legend: [['#ff3d5a', 'HYDROGEN (H-ALPHA)'], ['#3dffd8', 'OXYGEN (O III)'], ['#ffffff', 'YOUNG STARS'], ['#2a1a10', 'DUST']],
  },
};

const vertex = `varying vec3 vW; void main() { vec4 w = modelMatrix * vec4(position, 1.0); vW = w.xyz; gl_Position = projectionMatrix * viewMatrix * w; }`;
const fragment = `
  uniform mat4 uInv; uniform float uTime, uPhi, uScale, uThr, uMode, uFogD; uniform vec3 uFog, uC0, uC1, uC2; uniform vec3 uLights[4];
  varying vec3 vW;
  float h(vec3 p) { return fract(sin(dot(p, vec3(12.9898, 78.233, 37.719))) * 43758.5453); }
  float n3(vec3 p) { vec3 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
    return mix(mix(mix(h(i), h(i + vec3(1,0,0)), f.x), mix(h(i + vec3(0,1,0)), h(i + vec3(1,1,0)), f.x), f.y), mix(mix(h(i + vec3(0,0,1)), h(i + vec3(1,0,1)), f.x), mix(h(i + vec3(0,1,1)), h(i + vec3(1,1,1)), f.x), f.y), f.z); }
  float dens(vec3 p) {
    vec3 q = p / uScale + vec3(0.0, uTime * 0.01, uTime * 0.006);
    float s = 0.5 * n3(q) + 0.25 * n3(q * 2.03) + 0.125 * n3(q * 4.12) + 0.0625 * n3(q * 8.3);
    return s - uThr;
  }
  void main() {
    vec3 camO = (uInv * vec4(cameraPosition, 1.0)).xyz;
    vec3 rd = normalize((uInv * vec4(vW, 1.0)).xyz - camO);
    float far = min(860.0, 3.2 / uFogD), t = 6.0, trans = 1.0;
    vec3 acc = vec3(0.0);
    for (int s = 0; s < 40; s++) {
      vec3 p = camO + rd * t;
      float d = dens(p), stepLen = 6.0 + t * 0.045;
      if (d > 0.0) {
        float a = 1.0 - exp(-d * stepLen * 0.09);
        // lit from within: each source's light falling off with distance; the colour by which side of the noise
        vec3 light = vec3(0.0);
        for (int k = 0; k < 4; k++) { float r = length(p - uLights[k]); light += vec3(1.0) * 60.0 / (20.0 + r); }
        float hue = n3(p / (uScale * 1.7) + 9.0);
        vec3 c = uMode < 0.5 ? mix(mix(uC2, uC0, smoothstep(0.3, 0.55, hue)), uC1, smoothstep(0.6, 0.8, hue))
                             : mix(uC0, uC1, smoothstep(0.45, 0.75, hue));
        float dust = uMode > 0.5 ? smoothstep(0.62, 0.7, n3(p / (uScale * 0.6) + 31.0)) : 0.0;   // the dark lanes
        c *= (0.25 + 0.45 * light) * (0.7 + 0.6 * uPhi) * (1.0 - 0.85 * dust);
        vec3 gq = p * 0.35, gc = floor(gq), gf = fract(gq) - 0.5;
        float grain = uMode < 0.5 ? step(0.9, h(gc)) * exp(-dot(gf, gf) * 60.0) * 3.0 : 0.0;          // ribosomes: round grains
        acc += trans * a * (c + grain * vec3(1.0, 0.95, 0.85)) * exp(-t * uFogD);
        trans *= 1.0 - a * (0.6 + 0.4 * dust);
        if (trans < 0.03) break;
      }
      t += stepLen;
      if (t > far) break;
    }
    gl_FragColor = vec4(uFog * trans + acc, 1.0);
  }`;

export function createCloudWorld(preset = 'cytoplasm', { seed = 31 } = {}) {
  const P = PRESETS[preset] ?? PRESETS.cytoplasm, r = rng(seed + (preset === 'nebula' ? 13 : 0));
  const group = new THREE.Group();
  const fog = new THREE.Color(P.fog[0]), cs = P.cols.map(c => new THREE.Color(c));
  // the sources inside: the young stars of the nebula, the brightest labelled spots of the cell
  const lights = Array.from({ length: 4 }, () => new THREE.Vector3(gauss(r) * P.noise * 1.4, gauss(r) * P.noise * 0.7, -P.noise * (0.8 + 2.2 * r())));
  const mat = new THREE.ShaderMaterial({
    side: THREE.BackSide, depthWrite: false,
    uniforms: {
      uInv: { value: new THREE.Matrix4() }, uTime: { value: 0 }, uPhi: { value: 0.5 }, uScale: { value: P.noise }, uThr: { value: P.threshold }, uMode: { value: P.mode },
      uFog: { value: new THREE.Vector3(fog.r, fog.g, fog.b) }, uFogD: { value: P.fog[1] },
      uC0: { value: new THREE.Vector3(cs[0].r, cs[0].g, cs[0].b) }, uC1: { value: new THREE.Vector3(cs[1].r, cs[1].g, cs[1].b) }, uC2: { value: new THREE.Vector3(cs[2].r, cs[2].g, cs[2].b) },
      uLights: { value: lights },
    },
    vertexShader: vertex, fragmentShader: fragment,
  });
  const shell = new THREE.Mesh(new THREE.SphereGeometry(880, 48, 24), mat);
  shell.renderOrder = -10; shell.frustumCulled = false;
  shell.onBeforeRender = () => { mat.uniforms.uInv.value.copy(shell.matrixWorld).invert(); };
  group.add(shell);
  // the sources themselves: stars (the nebula), bright labels (the cell)
  const starMat = new THREE.SpriteMaterial({ map: glowTexture('#ffffff', P.mode ? '#bfe0ff' : '#c8ffd8'), transparent: true, depthWrite: false, blending: THREE.AdditiveBlending });
  for (const l of lights) { const s = new THREE.Sprite(starMat); s.position.copy(l); s.scale.setScalar(P.mode ? 22 : 9); group.add(s); }
  const pos = [], col = [];
  for (let i = 0; i < 1500; i++) { const v = new THREE.Vector3(gauss(r), gauss(r), gauss(r)).multiplyScalar(P.noise * 2.5); pos.push(v.x, v.y, v.z); const b = 0.25 + 0.5 * r(); col.push(b, b * 0.95, b * 0.9); }
  const motes = specks(pos, col, P.mode ? 1.6 : 1.1); group.add(motes);
  const measured = fill({ scale: P.noise, threshold: P.threshold });
  let last = 0;
  return {
    preset, name: P.name, legend: P.legend, scale: P.scale, floor: P.floor, measured,
    caption: `${P.caption} Measured here: ${Math.round(measured * 100)}% of the space inside the cloud.`,
    fog: new THREE.FogExp2(P.fog[0], P.fog[1]), background: new THREE.Color(P.background), group,
    update(t, phi = 0.5) {
      const dt = Math.min(0.1, last ? t - last : 0); last = t;
      mat.uniforms.uTime.value = t; mat.uniforms.uPhi.value = phi;
      motes.rotation.y += dt * 0.008 * (0.5 + phi);
    },
    dispose() { group.traverse(o => { o.geometry?.dispose?.(); }); mat.dispose(); },
  };
}

/** The rule in small, for a dome's hologram: points on the cloud's edge (short strokes, unit size). */
export function holo(preset = 'cytoplasm', seed = 7) {
  const P = PRESETS[preset] ?? PRESETS.cytoplasm, r = rng(seed), out = [], s = P.noise * 4, D = { scale: P.noise, threshold: P.threshold };
  for (let i = 0; i < 9000 && out.length < 700; i++) {
    const x = (r() - 0.5) * s, y = (r() - 0.5) * s, z = (r() - 0.5) * s, d = density(x, y, z, D);
    if (d > 0 && d < 0.02) out.push([[x / s, y / s, z / s], [x / s + 0.02, y / s + 0.01, z / s]]);
  }
  return out;
}
