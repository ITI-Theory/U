// theme.js: THE LOOK (ISS-150). One layer over every page and the main app: the INSTRUMENT's colours, surfaces and
// button, so the pages stop being four styles. The scenes themselves (the canvases: the domes, the caverns, the worlds)
// are not touched: they are the IMMERSIVE UI.
//   look      native (each page as it was), violet (dark neon violet with polished silver surfaces; the author, 1 Dec:
//             "working everywhere"), cyan (the main app's look everywhere; only by the address, for comparing)
//   sections  each section its accent (BODY cyan, MIND violet, WORLDS green, MACHINE gold) or one accent everywhere
// Two switches (the author, 1 Dec: "a simple setting, NATIVE on/off ... off is violet and silver, accent per section
// (but that is also another simple switch)"): NATIVE and ACCENT PER SECTION, in SETTINGS › RICE and in every page's
// PAGES ▾. The default: NATIVE off, accents per section on (the author's own pick, ISS-150).
// Kept in localStorage (soma-look), the same on every page; ?look=violet&sections=0 overrides it for one visit (the
// side-by-side pictures). The section comes from pages.js for a page, from the stop in the main app.
import { GROUPS } from './pages.js';

const KEY = 'soma-look';
const LOOKS = ['native', 'cyan', 'violet'];
const SECTION_OF_GROUP = { 'THE BODY': 'body', 'THE WORLDS': 'worlds', 'THE MIND': 'mind', 'THE MACHINE': 'machine' };
const SECTION_OF_STOP = {
  human: 'body', body: 'body', wayin: 'body', ureter: 'body', tunnel: 'body', brain: 'body', limbic: 'body', neuron: 'body', network: 'mind',
  thought: 'mind', landscape: 'mind', dyad: 'mind', worlds: 'worlds', flight: 'worlds', score: 'machine',
};

export function readLook() {
  let saved = {};
  try { saved = JSON.parse(localStorage.getItem(KEY) || '{}'); } catch { /* private mode */ }
  const q = new URLSearchParams(location.search);
  const look = LOOKS.includes(q.get('look')) ? q.get('look') : LOOKS.includes(saved.look) ? saved.look : 'violet';
  const sections = q.has('sections') ? q.get('sections') !== '0' : saved.sections !== false;
  return { look, sections };
}
export function saveLook(next) {
  const cur = { ...readLook(), ...next };
  try { localStorage.setItem(KEY, JSON.stringify(cur)); } catch { /* private mode */ }
  apply();
  dispatchEvent(new CustomEvent('soma-look', { detail: cur }));
  return cur;
}

function sectionHere() {
  const page = location.pathname.split('/').pop() || 'index.html';
  if (page === 'index.html' || page === '') {
    const stop = new URLSearchParams(location.hash.slice(1)).get('voyage');
    return SECTION_OF_STOP[stop] ?? 'machine';
  }
  const g = GROUPS.find(([, pages]) => pages.some(([href]) => href.split('?')[0] === page));
  return SECTION_OF_GROUP[g?.[0]] ?? 'machine';
}

const CSS = `
html[data-look="cyan"] { --ui-bg: #05070e; --ui-surface: rgba(7,10,22,.9); --ui-text: #e8eefc; --ui-dim: rgba(232,238,252,.6);
  --ui-btn: rgba(10,14,28,.85); --ui-btn-text: #e8eefc; --ui-line: rgba(94,231,255,.5); --ui-radius: 0px; --ui-base-accent: #5ee7ff; }
html[data-look="violet"] { --ui-bg: #0a0512; --ui-surface: linear-gradient(160deg, rgba(40,12,72,.92), rgba(14,5,28,.92)); --ui-text: #ece6f7; --ui-dim: rgba(236,230,247,.62);
  --ui-btn: linear-gradient(180deg, #f6f7fa 0%, #d3d7de 42%, #a3aab5 52%, #e2e5ea 100%); --ui-btn-text: #1b1026;
  --ui-line: rgba(196,202,212,.7); --ui-radius: 2px; --ui-base-accent: #b46bff; }
html[data-look]:not([data-look="native"]) { --ui-accent: var(--ui-base-accent); }
html[data-look]:not([data-look="native"])[data-sections="1"][data-section="body"] { --ui-accent: #5ee7ff; }
html[data-look]:not([data-look="native"])[data-sections="1"][data-section="mind"] { --ui-accent: #b46bff; }
html[data-look]:not([data-look="native"])[data-sections="1"][data-section="worlds"] { --ui-accent: #39ff9e; }
html[data-look]:not([data-look="native"])[data-sections="1"][data-section="machine"] { --ui-accent: #ffd166; }

/* the instrument's button: one shape, one size, everywhere (a layer over the pages' own; hence !important) */
html[data-look]:not([data-look="native"]) body button:not(.ui-own) {
  font: 700 11px/1.2 'Space Mono', Consolas, monospace !important; letter-spacing: .05em !important; text-transform: none !important;
  color: var(--ui-btn-text) !important; background: var(--ui-btn) !important; border: 1px solid var(--ui-line) !important;
  border-radius: var(--ui-radius) !important; box-shadow: none !important; }
html[data-look]:not([data-look="native"]) body button.off:not(.ui-own) { opacity: .55; filter: saturate(.4); }
html[data-look]:not([data-look="native"]) body button:is(.active, .is-on, [aria-pressed="true"]):not(.ui-own),
html[data-look]:not([data-look="native"])[data-offstyle="1"] body button:not(.off):not(.ui-own) {
  color: #0a0512 !important; background: var(--ui-accent) !important; border-color: var(--ui-accent) !important;
  box-shadow: 0 0 10px color-mix(in srgb, var(--ui-accent) 55%, transparent) !important; opacity: 1; filter: none; }
html[data-look]:not([data-look="native"]) body button:disabled { opacity: .35; }
html[data-look]:not([data-look="native"]) body input[type="range"] { accent-color: var(--ui-accent); }

/* the instrument's surfaces: the panels, the bars, the menus */
html[data-look]:not([data-look="native"]) body :is(.wm-panel, .pagenav, .pagenav__menu, .explorer__places, .levels-bar, .sh-panel,
  .sh-instrument, #tr-relief, .televator, .tour-card, .question-card, .explorer__info, .board__card, .card) {
  background: var(--ui-surface) !important; border-color: color-mix(in srgb, var(--ui-accent) 45%, transparent) !important;
  color: var(--ui-text); }
html[data-look="violet"] body :is(.wm-panel, .pagenav, .levels-bar, .sh-panel, .televator, .explorer__info, #tr-relief) {
  box-shadow: 0 0 18px color-mix(in srgb, var(--ui-accent) 25%, transparent), inset 0 1px 0 rgba(255,255,255,.12) !important; }
html[data-look]:not([data-look="native"]) body :is(.pagenav a, .pagenav button, .explorer__page-row a) { color: var(--ui-accent) !important; }
html[data-look]:not([data-look="native"]) body .pagenav button { background: none !important; border: 0 !important; box-shadow: none !important; }
html[data-look]:not([data-look="native"]) body :is(h1, h2, h3, .levels-bar__title, #tr-title, .pagenav b) { color: var(--ui-accent) !important; }
`;

function apply() {
  const { look, sections } = readLook();
  const h = document.documentElement;
  h.dataset.look = look;
  h.dataset.sections = sections ? '1' : '0';
  h.dataset.section = sectionHere();
  h.dataset.offstyle = document.querySelector('button.off') ? '1' : '0';
}

if (!document.getElementById('soma-look-css')) {
  const s = document.createElement('style');
  s.id = 'soma-look-css';
  s.textContent = CSS;
  document.head.append(s);
}
apply();
// the two switches, wherever they are on the page (SETTINGS › RICE in the main app, PAGES ▾ on a page)
export function bindSwitches(root = document) {
  const native = root.querySelector('[data-look-switch="native"]'), sections = root.querySelector('[data-look-switch="sections"]');
  if (native?.dataset.bound || sections?.dataset.bound) return;
  if (native) native.dataset.bound = '1';
  if (sections) sections.dataset.bound = '1';
  const show = () => { const l = readLook(); if (native) native.checked = l.look === 'native'; if (sections) { sections.checked = l.sections; sections.disabled = l.look === 'native'; } };
  native?.addEventListener('change', () => saveLook({ look: native.checked ? 'native' : 'violet' }));
  sections?.addEventListener('change', () => saveLook({ sections: sections.checked }));
  addEventListener('soma-look', show);
  addEventListener('storage', show);
  show();
}
addEventListener('DOMContentLoaded', () => bindSwitches());
addEventListener('hashchange', apply);
addEventListener('DOMContentLoaded', apply);
addEventListener('load', apply);
addEventListener('storage', e => { if (e.key === KEY) apply(); });
