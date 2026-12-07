// fx.js: THE FILTERS (ISS-153, ISS-155; the author, 3 Dec: "the trees look great, but not awesome ... to make them look
// real is a lifetime's work, BUT to add an abstract filter, using your tree as the base, works fine ... if we are going
// to FX it, what we have is all we need"). One post-process pass over any three.js view, chosen by name; a plain scene
// underneath, the look on top. The chats' filters (CRT, VHS, grain, vignette; 28 Apr, 8 Oct) and the painters' (the
// neon outline, Kandinsky's flat colour fields, the kaleidoscope), plus trails (the feedback of a video loop).
//   const fx = createFx(renderer, () => scene, () => camera); fx.set('neon'); ... fx.render(t)
// Every mode keeps the scene's shapes: a filter changes how it looks, never what it shows. The nightclub's (ISS-153):
// bloom, the colours split at the edges, the strobe and the lasers; each pulses with THE BEAT (beat.js) when one is on.
// Grain and a vignette sit lightly on every filter; FILM has them in full.

import * as THREE from 'three';
import { EffectComposer } from 'three/examples/jsm/postprocessing/EffectComposer.js';
import { RenderPass } from 'three/examples/jsm/postprocessing/RenderPass.js';
import { ShaderPass } from 'three/examples/jsm/postprocessing/ShaderPass.js';
import { AfterimagePass } from 'three/examples/jsm/postprocessing/AfterimagePass.js';
import { OutputPass } from 'three/examples/jsm/postprocessing/OutputPass.js';
import { beatLevel, strobeLevel } from './beat.js';

export const FX_MODES = [
  ['none', 'NONE', 'the scene as it is'],
  ['neon', 'NEON', 'the edges lit in neon on black, the rest dimmed: the cave walls as laser lines'],
  ['kandinsky', 'KANDINSKY', 'flat fields of a few strong colours, black outlines (Point and Line to Plane)'],
  ['kaleido', 'KALEIDOSCOPE', 'the view folded into six mirrored wedges, turning'],
  ['crt', 'CRT', 'a phosphor screen: scanlines, the glass curved, the colours split at the edge (MOTHER\'s terminal)'],
  ['vhs', 'VHS', 'a worn tape: tracking lines, colour bleeding sideways, noise'],
  ['thermal', 'THERMAL', 'brightness as heat, black through violet and orange to white'],
  ['trails', 'TRAILS', 'video feedback: every frame leaves its ghost (Sigue Sigue Sputnik)'],
  ['bloom', 'BLOOM', 'the bright parts glow and spill over, wider on the beat'],
  ['chroma', 'COLOUR SPLIT', 'red and blue pulled apart towards the edges, as a cheap lens does; further on the beat'],
  ['strobe', 'STROBE', 'a white flash on the beat: at most three a second, never full white; not for anyone sensitive to flashing light'],
  ['film', 'FILM', 'a print through a projector: heavy grain, a deep vignette, the frame weaving in the gate, the lamp flickering, a scratch now and then'],
  ['lasers', 'LASERS', 'the room dark, beams fanning up from the floor through the haze, sweeping; brighter on the beat'],
  // the feedback filters (ISS-160, the FX renderer: MilkDrop's): drawn by fx-overlay.js's feedback stage, led by the
  // score's seven modes when one plays (fx-modes.js); appended, so the filters above keep their numbers in the shader
  ['subtle', 'SUBTLE', 'a little feedback and colour: the last frame breathes into the next; the default'],
  ['psytrance', 'PSYTRANCE', 'MilkDrop\'s feedback in full: the picture zooms, turns and warps into itself, its colours cycling'],
];
/** The filters drawn as feedback (the last frame warped into the next), not by the shader's branches. */
export const FEEDBACK = ['subtle', 'psytrance'];
/** The filter a fresh browser starts with (the author, 7 Dec: "SUBTLE by default"). */
export const FX_DEFAULT = 'subtle';
/** The modes that flash, asked for once before they are shown (photosensitivity). */
export const FLASHING = ['strobe'];

export const SHADER = {
  uniforms: { tDiffuse: { value: null }, uMode: { value: 0 }, uTime: { value: 0 }, uRes: { value: new THREE.Vector2(1, 1) }, uAmount: { value: 1 }, uBeat: { value: 0 }, uFlash: { value: 0 } },
  vertexShader: 'varying vec2 vUv; void main() { vUv = uv; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }',
  fragmentShader: `
    uniform sampler2D tDiffuse; uniform int uMode; uniform float uTime, uAmount, uBeat, uFlash; uniform vec2 uRes; varying vec2 vUv;
    float luma(vec3 c) { return dot(c, vec3(0.299, 0.587, 0.114)); }
    float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
    float edge(vec2 uv) {
      vec2 px = 1.0 / uRes; float s = 0.0;
      float tl = luma(texture2D(tDiffuse, uv + px * vec2(-1, 1)).rgb), t = luma(texture2D(tDiffuse, uv + px * vec2(0, 1)).rgb),
            tr = luma(texture2D(tDiffuse, uv + px * vec2(1, 1)).rgb), l = luma(texture2D(tDiffuse, uv + px * vec2(-1, 0)).rgb),
            r = luma(texture2D(tDiffuse, uv + px * vec2(1, 0)).rgb), bl = luma(texture2D(tDiffuse, uv + px * vec2(-1, -1)).rgb),
            b = luma(texture2D(tDiffuse, uv + px * vec2(0, -1)).rgb), br = luma(texture2D(tDiffuse, uv + px * vec2(1, -1)).rgb);
      float gx = -tl - 2.0 * l - bl + tr + 2.0 * r + br, gy = -tl - 2.0 * t - tr + bl + 2.0 * b + br;
      return sqrt(gx * gx + gy * gy);
    }
    vec3 neonPal(float h) { return 0.5 + 0.5 * cos(6.2832 * (h + vec3(0.0, 0.33, 0.67))); }
    void main() {
      vec2 uv = vUv; vec3 c = texture2D(tDiffuse, uv).rgb; vec3 o = c;
      if (uMode == 1) {            // neon
        float e = smoothstep(0.08, 0.45, edge(uv));
        vec3 hue = neonPal(uv.x * 0.6 + uv.y * 0.3 + uTime * 0.05 + luma(c) * 0.4);
        o = c * 0.12 + hue * e * (1.6 + 1.4 * uBeat);
      } else if (uMode == 2) {     // kandinsky: the hue posterised to six strong colours, the brightness to three steps
        vec3 hc = c / max(max(c.r, c.g), max(c.b, 0.001));
        float mx = max(hc.r, max(hc.g, hc.b)), mn = min(hc.r, min(hc.g, hc.b)), d = mx - mn + 1e-4, h;
        if (mx == hc.r) h = mod((hc.g - hc.b) / d, 6.0); else if (mx == hc.g) h = (hc.b - hc.r) / d + 2.0; else h = (hc.r - hc.g) / d + 4.0;
        int k = int(mod(floor(h + 0.5 + uv.x * 0.0), 6.0));
        vec3 f = vec3(0.85, 0.12, 0.12);
        if (k == 1) f = vec3(0.98, 0.78, 0.08); if (k == 2) f = vec3(0.1, 0.55, 0.25); if (k == 3) f = vec3(0.1, 0.65, 0.75);
        if (k == 4) f = vec3(0.12, 0.2, 0.7); if (k == 5) f = vec3(0.6, 0.15, 0.6);
        float l = pow(clamp(luma(c) * 2.2, 0.0, 1.0), 0.6), v = floor(l * 3.0) / 2.0;
        f = d < 0.08 ? vec3(0.94, 0.91, 0.82) * (0.3 + 0.7 * v) : f * (0.35 + 0.75 * v);
        o = mix(f, vec3(0.02), smoothstep(0.1, 0.28, edge(uv)));      } else if (uMode == 3) {     // kaleidoscope
        vec2 p = uv - 0.5; p.x *= uRes.x / uRes.y; float a = atan(p.y, p.x) + uTime * 0.08, r = length(p), seg = 6.2832 / 6.0;
        a = mod(a, seg); a = abs(a - seg * 0.5); p = vec2(cos(a), sin(a)) * r; p.x /= uRes.x / uRes.y;
        o = texture2D(tDiffuse, p + 0.5).rgb;
      } else if (uMode == 4) {     // crt
        vec2 q = uv * 2.0 - 1.0; q *= 1.0 + 0.08 * dot(q.yx, q.yx); vec2 cu = q * 0.5 + 0.5;
        if (cu.x < 0.0 || cu.x > 1.0 || cu.y < 0.0 || cu.y > 1.0) { gl_FragColor = vec4(0, 0, 0, 1); return; }
        float sp = 0.002 * length(q);
        o = vec3(texture2D(tDiffuse, cu + vec2(sp, 0)).r, texture2D(tDiffuse, cu).g, texture2D(tDiffuse, cu - vec2(sp, 0)).b);
        o *= 0.75 + 0.25 * sin(cu.y * uRes.y * 3.1416);
        o *= 0.9 + 0.1 * sin(cu.x * uRes.x * 2.0944 + vec3(0, 2.09, 4.19));
        o *= 1.0 - 0.35 * dot(q, q) * 0.5; o *= 1.25;
      } else if (uMode == 5) {     // vhs
        float line = floor(uv.y * 240.0), jit = (hash(vec2(line, floor(uTime * 12.0))) - 0.5) * 0.004;
        float band = smoothstep(0.0, 0.02, abs(fract(uv.y - uTime * 0.07) - 0.5) - 0.47);
        vec2 u2 = uv + vec2(jit + (1.0 - band) * 0.02, 0);
        o = vec3(texture2D(tDiffuse, u2 + vec2(0.004, 0)).r, texture2D(tDiffuse, u2).g, texture2D(tDiffuse, u2 - vec2(0.004, 0)).b);
        o = mix(o, vec3(luma(o)), 0.25) + (hash(uv * uRes + uTime) - 0.5) * 0.12 + (1.0 - band) * 0.15;
      } else if (uMode == 6) {     // thermal
        float l = pow(luma(c), 0.8);
        o = mix(mix(vec3(0.0, 0.0, 0.05), vec3(0.45, 0.05, 0.6), smoothstep(0.0, 0.35, l)), mix(vec3(1.0, 0.45, 0.0), vec3(1.0, 1.0, 0.85), smoothstep(0.7, 1.0, l)), smoothstep(0.3, 0.75, l));
      } else if (uMode == 8) {     // bloom: the bright parts, gathered from two rings around the point
        vec3 g = vec3(0.0);
        for (int i = 0; i < 12; i++) {
          float a = float(i) * 0.5236;
          for (int k = 1; k <= 2; k++) g += max(texture2D(tDiffuse, uv + vec2(cos(a), sin(a)) * float(k) * (5.0 + 6.0 * uBeat) / uRes).rgb - 0.45, 0.0);
        }
        o = c + g / 24.0 * (2.2 + 2.0 * uBeat);
      } else if (uMode == 9) {     // colour split
        vec2 d = (uv - 0.5) * (0.012 + 0.025 * uBeat);
        o = vec3(texture2D(tDiffuse, uv + d).r, c.g, texture2D(tDiffuse, uv - d).b);
      } else if (uMode == 10) {    // strobe: the flash is capped in beat.js
        o = mix(c * 0.85, vec3(1.0), uFlash);
      } else if (uMode == 11) {    // film: 24 frames a second of weave, flicker and grain; a scratch on one frame in eight
        float fr = floor(uTime * 24.0);
        vec2 u2 = uv + vec2(hash(vec2(fr, 1.0)) - 0.5, hash(vec2(fr, 2.0)) - 0.5) * vec2(0.0016, 0.0024);
        o = texture2D(tDiffuse, u2).rgb;
        o = mix(o, luma(o) * vec3(1.06, 1.0, 0.86), 0.3) * (0.93 + 0.07 * hash(vec2(fr, 3.0)));
        o += (hash(uv * uRes + fract(fr * 0.618034) * 91.0) - 0.5) * (0.03 + 0.2 * luma(o));   // grain shows in the mid-tones
        float sx = hash(vec2(fr, 4.0));
        if (hash(vec2(fr, 5.0)) > 0.875) o = mix(o, vec3(0.85), (1.0 - smoothstep(0.0, 1.2 / uRes.x, abs(uv.x - sx))) * 0.6);
        vec2 v = uv - 0.5; o *= smoothstep(0.82, 0.28, length(v * vec2(uRes.x / uRes.y, 1.0)) * 0.8);
      } else if (uMode == 12) {    // lasers: nine beams from the floor's middle, fanning and sweeping, through haze
        vec2 p = (uv - vec2(0.5, -0.04)) * vec2(uRes.x / uRes.y, 1.0);
        vec3 beams = vec3(0.0);
        for (int i = 0; i < 9; i++) {
          float fi = float(i), a = 1.5708 + (fi / 8.0 - 0.5) * 1.9 + 0.35 * sin(uTime * 0.6 + fi * 0.9);
          vec2 d = vec2(cos(a), sin(a));
          float along = dot(p, d), off = abs(p.x * d.y - p.y * d.x);
          float w = 0.0025 + along * 0.004;
          float b = along > 0.0 ? exp(-off * off / (w * w)) * (1.0 - smoothstep(0.4, 1.3, along)) : 0.0;
          beams += neonPal(fi * 0.11 + uTime * 0.04) * b;
        }
        float haze = 0.75 + 0.25 * hash(floor(uv * uRes / 6.0) + floor(uTime * 8.0));
        o = c * 0.5 + beams * haze * (0.7 + 1.3 * uBeat);
      }
      if (uMode != 0) {            // the grain and the vignette, light, on every filter
        o += (hash(uv * uRes + fract(uTime)) - 0.5) * 0.04;
        vec2 v = uv - 0.5; o *= 1.0 - dot(v, v) * 0.6;
      }
      gl_FragColor = vec4(mix(c, o, uAmount), 1.0);
    }`,
};

export function createFx(renderer, getScene, getCamera) {
  const composer = new EffectComposer(renderer);
  const rp = new RenderPass(getScene(), getCamera());
  const trails = new AfterimagePass(0.9);
  const pass = new ShaderPass(SHADER);
  composer.addPass(rp); composer.addPass(trails); composer.addPass(pass); composer.addPass(new OutputPass());
  let mode = 'none';
  const size = new THREE.Vector2();
  const api = {
    get mode() { return mode; },
    set(m) {
      mode = FX_MODES.some(x => x[0] === m) ? m : 'none';
      pass.uniforms.uMode.value = Math.max(0, FX_MODES.findIndex(x => x[0] === mode));
      trails.enabled = mode === 'trails' || FEEDBACK.includes(mode);
      trails.uniforms.damp.value = mode === 'subtle' ? 0.6 : mode === 'psytrance' ? 0.92 : 0.9;
      pass.enabled = mode !== 'none' && mode !== 'trails' && !FEEDBACK.includes(mode);
      return mode;
    },
    setAmount(a) { pass.uniforms.uAmount.value = a; },
    render(t) {
      if (mode === 'none') { renderer.render(getScene(), getCamera()); return; }
      rp.scene = getScene(); rp.camera = getCamera();
      renderer.getDrawingBufferSize(size);
      composer.setSize(size.x / renderer.getPixelRatio(), size.y / renderer.getPixelRatio());
      pass.uniforms.uRes.value.copy(size);
      pass.uniforms.uTime.value = t;
      pass.uniforms.uBeat.value = beatLevel();
      pass.uniforms.uFlash.value = mode === 'strobe' ? strobeLevel() : 0;
      composer.render();
    },
  };
  api.set('none');
  return api;
}
