// bio-look.js: THE LOOK of the generated worlds, NEON or WARM (the author, 4 Dec 03:00: "after HAL earlier you changed
// the design to what we have, away from warm; let's put that in settings, warm/neon ... that keeps everyone happy").
//   NEON  fluorescence on the dark (H-AL on the chats, 3 Dec: "we're doing sci-fi, not medicine ... neon blue, neon
//         purple, neon pink"): the colours as each generator draws them. The default.
//   WARM  the film's backlit resin and the photoreal warm of an exhibition like Human Universe (Madrid, 2026): every
//         colour remapped by its brightness onto one warm ramp, umber → deep red → orange → amber → cream, a little of
//         its own hue kept so the parts still tell apart.
// One uniform for every material (`WARM`): a world is toned once (its fragment shader wrapped: the original main, then
// the ramp), and the switch is then a number, no rebuild. The background and the fog are mapped on the CPU by the same
// ramp. Stored in localStorage 'soma-bio-look'; every window follows (the storage event, and 'soma-bio-look' here).
import * as THREE from 'three';

export const BIO_LOOK_KEY = 'soma-bio-look';
export const BIO_LOOKS = ['neon', 'warm'];
export const WARM = { value: 0 };

export function bioLook() {
  try { const v = localStorage.getItem(BIO_LOOK_KEY); return BIO_LOOKS.includes(v) ? v : 'neon'; } catch { return 'neon'; }
}
export function setBioLook(look) {
  if (!BIO_LOOKS.includes(look)) return;
  try { localStorage.setItem(BIO_LOOK_KEY, look); } catch { /* private mode */ }
  WARM.value = look === 'warm' ? 1 : 0;
  globalThis.dispatchEvent?.(new CustomEvent(BIO_LOOK_KEY, { detail: look }));
}
/** Call back on a change of the look, here or in another window. */
export function onBioLook(cb) {
  const here = e => cb(e.detail);
  const there = e => { if (e.key === BIO_LOOK_KEY) { WARM.value = bioLook() === 'warm' ? 1 : 0; cb(bioLook()); } };
  addEventListener(BIO_LOOK_KEY, here); addEventListener('storage', there);
  return () => { removeEventListener(BIO_LOOK_KEY, here); removeEventListener('storage', there); };
}
WARM.value = bioLook() === 'warm' ? 1 : 0;

const RAMP = `
  uniform float uBioWarm;
  vec3 bioWarm(vec3 c) {
    float l = dot(c, vec3(0.299, 0.587, 0.114)), m = max(c.r, max(c.g, c.b)), k = mix(l, m, 0.55);
    vec3 g = mix(vec3(0.03, 0.012, 0.006), vec3(0.5, 0.07, 0.03), smoothstep(0.0, 0.25, k));
    g = mix(g, vec3(1.0, 0.42, 0.1), smoothstep(0.22, 0.6, k));
    g = mix(g, vec3(1.0, 0.86, 0.62), smoothstep(0.55, 1.2, k));
    g *= max(1.0, m);                                   // over-bright glows stay over-bright (the bloom of the additive)
    return mix(c, mix(g, c * vec3(1.0, 0.55, 0.35), 0.14), uBioWarm);
  }
`;
const toned = new WeakSet();
/** Tone every material under `root` by the look (once each; later switches are the uniform). */
export function toneWorld(root) {
  root.traverse(o => {
    for (const m of [].concat(o.material ?? [])) {
      if (!m || toned.has(m)) continue;
      toned.add(m);
      const before = m.onBeforeCompile;
      m.onBeforeCompile = (shader, renderer) => {
        before?.call(m, shader, renderer);
        shader.uniforms.uBioWarm = WARM;
        shader.fragmentShader = RAMP + shader.fragmentShader.replace(/void\s+main\s*\(\s*\)/, 'void bioMain()')
          + '\nvoid main() { bioMain(); gl_FragColor.rgb = bioWarm(gl_FragColor.rgb); }\n';
      };
      const key = m.customProgramCacheKey?.bind(m);
      m.customProgramCacheKey = () => `${key ? key() : ''}|bio-look`;
      m.needsUpdate = true;
    }
  });
}
/** The ramp on the CPU, for a background or a fog colour. */
export function warmColor(color, look = bioLook()) {
  const c = new THREE.Color(color);
  if (look !== 'warm') return c;
  const l = 0.299 * c.r + 0.587 * c.g + 0.114 * c.b, m = Math.max(c.r, c.g, c.b), k = l + (m - l) * 0.55;
  const ss = (a, b, x) => { const t = Math.min(1, Math.max(0, (x - a) / (b - a))); return t * t * (3 - 2 * t); };
  const mix = (a, b, t) => a.map((v, i) => v + (b[i] - v) * t);
  let g = mix([0.03, 0.012, 0.006], [0.5, 0.07, 0.03], ss(0, 0.25, k));
  g = mix(g, [1, 0.42, 0.1], ss(0.22, 0.6, k));
  g = mix(g, [1, 0.86, 0.62], ss(0.55, 1.2, k));
  const out = mix(g, [c.r, c.g * 0.55, c.b * 0.35], 0.14);
  return new THREE.Color(out[0], out[1], out[2]);
}
/** A world's background and fog under the look (its own values kept on it, so a switch maps from them again). */
export function lookOf(world, look = bioLook()) {
  world.baseBackground ??= world.background.clone();
  world.baseFog ??= world.fog.color.clone();
  world.background.copy(warmColor(world.baseBackground, look));
  world.fog.color.copy(warmColor(world.baseFog, look));
  return world;
}
