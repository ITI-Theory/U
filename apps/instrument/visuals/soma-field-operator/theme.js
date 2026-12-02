// theme.js: THE LOOK (ISS-150). One layer over every page and the main app: the INSTRUMENT's colours, surfaces and
// button, so the pages stop being four styles. The scenes themselves (the canvases: the domes, the caverns, the worlds)
// are not touched: they are the IMMERSIVE UI.
//   look      native (each page as it was), violet (dark neon violet with polished silver surfaces; the author, 1 Dec:
//             "working everywhere"), cyan (the main app's look everywhere; only by the address, for comparing), neon
//             (silver and purple neon, HUD brackets, from the author's "cyber silver and purple neon" pictures; by the address only)
//   sections  each section its accent (BODY cyan, MIND violet, WORLDS green, MACHINE gold) or one accent everywhere
// Two switches (the author, 1 Dec: "a simple setting, NATIVE on/off ... off is violet and silver, accent per section
// (but that is also another simple switch)"): NATIVE and ACCENT PER SECTION, in SETTINGS › RICE and in every page's
// PAGES ▾. The default: NATIVE off, accents per section on (the author's own pick, ISS-150).
// Kept in localStorage (soma-look), the same on every page; ?look=violet&sections=0 overrides it for one visit (the
// side-by-side pictures). The section comes from pages.js for a page, from the stop in the main app.
import { GROUPS, SECTION_OF_STOP } from './pages.js';

const KEY = 'soma-look';
const LOOKS = ['native', 'cyan', 'violet', 'neon'];
const SECTION_OF_GROUP = { 'THE BODY': 'body', 'THE WORLDS': 'worlds', 'THE MIND': 'mind', 'THE MACHINE': 'machine' };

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
    // the main app with no place open (the level view) keeps the look's own accent, not MACHINE's gold (2 Dec UAT)
    return SECTION_OF_STOP[stop] ?? 'none';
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
/* NEON, silver and purple neon (the author's "cyber silver and purple neon ... wireframe" pictures, 2 Dec): silver lines and
   text lit purple, HUD corner brackets, the switch that is on in its section's colour, the pressed one purple into cyan;
   only by the address (?look=neon) until chosen */
html[data-look="neon"] { --ui-bg: #07020f; --ui-text: #eef0f6; --ui-dim: rgba(238,240,246,.6); --ui-silver: #cfd4de;
  --ui-btn: linear-gradient(180deg, rgba(40,14,70,.55), rgba(12,4,26,.7)); --ui-btn-text: var(--ui-silver); --ui-line: rgba(207,212,222,.7);
  --ui-radius: 1px; --ui-base-accent: #b54dff;
  --ui-brackets: linear-gradient(var(--ui-accent), var(--ui-accent)) top left / 14px 2px no-repeat,
    linear-gradient(var(--ui-accent), var(--ui-accent)) top left / 2px 14px no-repeat,
    linear-gradient(var(--ui-accent), var(--ui-accent)) top right / 14px 2px no-repeat,
    linear-gradient(var(--ui-accent), var(--ui-accent)) top right / 2px 14px no-repeat,
    linear-gradient(var(--ui-accent), var(--ui-accent)) bottom left / 14px 2px no-repeat,
    linear-gradient(var(--ui-accent), var(--ui-accent)) bottom left / 2px 14px no-repeat,
    linear-gradient(var(--ui-accent), var(--ui-accent)) bottom right / 14px 2px no-repeat,
    linear-gradient(var(--ui-accent), var(--ui-accent)) bottom right / 2px 14px no-repeat;
  --ui-surface: var(--ui-brackets), linear-gradient(165deg, rgba(36,10,64,.78), rgba(8,3,20,.86)); }
html[data-look]:not([data-look="native"]) { --ui-accent: var(--ui-base-accent); }
html[data-look]:not([data-look="native"])[data-sections="1"][data-section="body"] { --ui-accent: #5ee7ff; }
html[data-look]:not([data-look="native"])[data-sections="1"][data-section="mind"] { --ui-accent: #b46bff; }
html[data-look]:not([data-look="native"])[data-sections="1"][data-section="worlds"] { --ui-accent: #39ff9e; }
html[data-look]:not([data-look="native"])[data-sections="1"][data-section="machine"] { --ui-accent: #ffd166; }
/* NEON's machine is its purple, never gold (the author, 2 Dec: "the yellow, nooo") */
html[data-look="neon"]:not([data-look="native"])[data-sections="1"][data-section="machine"] { --ui-accent: var(--ui-base-accent); }

/* the instrument's button: one shape, one size, everywhere (a layer over the pages' own; hence !important) */
html[data-look]:not([data-look="native"]) body button:not(.ui-own) {
  font: 700 11px/1.2 'Space Mono', Consolas, monospace !important; letter-spacing: .05em !important; text-transform: none !important;
  color: var(--ui-btn-text) !important; background: var(--ui-btn) !important; border: 1px solid var(--ui-line) !important;
  border-radius: var(--ui-radius) !important; box-shadow: none !important; }
html[data-look]:not([data-look="native"]) body button.off:not(.ui-own) { opacity: .55; filter: saturate(.4); }
html[data-look]:not([data-look="native"]) body button:is(.active, .is-on, [aria-pressed="true"]):not(.ui-own),
html[data-look]:not([data-look="native"]):not([data-look="neon"])[data-offstyle="1"] body button:not(.off):not(.ui-own) {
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
html[data-look="neon"] body button:not(.ui-own) { text-shadow: 0 0 5px rgba(181,77,255,.7);
  box-shadow: 0 0 6px rgba(181,77,255,.45), inset 0 0 6px rgba(181,77,255,.18) !important; }
html[data-look="neon"][data-offstyle="1"] body button:not(.off):not(.ui-own) { color: var(--ui-accent) !important;
  border-color: var(--ui-accent) !important; text-shadow: 0 0 6px var(--ui-accent);
  box-shadow: 0 0 10px color-mix(in srgb, var(--ui-accent) 60%, transparent), inset 0 0 8px color-mix(in srgb, var(--ui-accent) 25%, transparent) !important; }
html[data-look="neon"]:is([data-offstyle="0"], [data-offstyle="1"]) body button:is(.active, .is-on, [aria-pressed="true"]):not(.off):not(.ui-own) { color: #07020f !important; text-shadow: none;
  background: linear-gradient(90deg, var(--ui-base-accent), #5ee7ff) !important; border-color: var(--ui-silver) !important;
  box-shadow: 0 0 14px rgba(181,77,255,.8), 0 0 4px #fff inset !important; }
html[data-look="neon"] body button.off:not(.ui-own) { opacity: .5; filter: none; box-shadow: none !important; text-shadow: none; }
html[data-look="neon"] body :is(.wm-panel, .pagenav, .levels-bar, .sh-panel, .televator, .explorer__info, #tr-relief, .explorer__places,
  .tour-card, .question-card, .board__card, .card) {
  backdrop-filter: blur(6px) saturate(1.3); border-color: rgba(207,212,222,.55) !important;
  box-shadow: 0 0 0 1px rgba(181,77,255,.35), 0 0 18px rgba(181,77,255,.45), inset 0 0 24px rgba(181,77,255,.14) !important; }
html[data-look="neon"] body :is(h1, h2, h3, .levels-bar__title, #tr-title, .pagenav b) { color: #f4f5fa !important;
  text-shadow: 0 0 6px var(--ui-accent), 0 0 18px color-mix(in srgb, var(--ui-accent) 70%, transparent); }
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
