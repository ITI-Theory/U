// instrument-layer.js: THE INSTRUMENT, EVERYWHERE (ISS-160 rule 11; the author, 7 Dec: "the usm controls (knobs for
// emotions) should be available everywhere ... mid flight etc ... that's the point"). The seven modes' knobs as a layer
// over every page, mode and room, mid-flight and mid-film; never a place. A tab on the right edge; open, the seven
// knobs (Safety to the Pre-verbal) and the weather inside. Moving a knob takes HOLD: the knobs stand for the modes in
// every window of this browser (fx-modes.js: the filters follow them while no score plays; the explorer's knobs follow
// them in CO-PILOT and MANUAL, as a MIDI controller's do). RELEASE gives the modes back. Kept across pages
// (soma-knobs), so a flight carries them from page to page. No sensor: the person's own setting is the instrument.
// Imported by main.js, pagenav.js and menu.js (every page); not in a frame (the page round it has its own), nor with
// ?ui=clean, nor while a page is clean or projecting.
// RECORD (ISS-091; the author, 8 Dec: an optional research use, "not another electro-rubbish kit"): once a second, on
// whatever page, the knobs, HOLD and the weather, and the strap's heart beside them when one is connected (the explorer
// publishes it: publishHeart); SAVE downloads the record as JSON. The knobs alone are a record; no sensor is needed.
import { WEATHERS, readWeather, setWeather } from './fx-modes.js';

export const KNOB_IDS = ['S', 'F', 'C', 'A', 'G', 'L', 'PV'];
export const KNOB_NAMES = { S: 'SAFETY', F: 'FEAR', C: 'CURIOSITY', A: 'AWE', G: 'GRIEF', L: 'LANGUAGE', PV: 'PRE-VERBAL' };
const KEY = 'soma-knobs';
const clean = v => Object.fromEntries(KNOB_IDS.map(id => [id, Math.max(0, Math.min(1, Number(v?.[id]) || 0))]));
const channel = 'BroadcastChannel' in globalThis ? new BroadcastChannel('soma-knobs') : null;

/** The knobs: { held, values } (held: they stand for the modes). */
export function readKnobs() {
  try { const k = JSON.parse(localStorage.getItem(KEY) || 'null'); if (k?.values) return { held: Boolean(k.held), values: clean(k.values) }; } catch { /* private mode */ }
  return { held: false, values: clean({}) };
}
export function writeKnobs(k) {
  const v = { held: Boolean(k.held), values: clean(k.values) };
  try { localStorage.setItem(KEY, JSON.stringify(v)); } catch { /* private mode */ }
  channel?.postMessage(v);
  dispatchEvent(new CustomEvent('soma-knobs', { detail: v }));
  return v;
}
// THE HEART, when a strap is connected (explorer.js publishes it, once a second): { bpm, rmssd, breath, coherence, at }
const heartChannel = 'BroadcastChannel' in globalThis ? new BroadcastChannel('soma-heart') : null;
let heart = null, heartSent = 0;
heartChannel?.addEventListener('message', e => { if (e.data?.bpm) heart = { ...e.data, at: Date.now() }; });
/** The strap's reading, published to every window (at most once a second). */
export function publishHeart(h) {
  if (!(h?.bpm > 0)) return;
  heart = { bpm: Math.round(h.bpm), rmssd: h.rmssd ?? null, breath: h.breath ?? null, coherence: h.coherence ?? null, at: Date.now() };
  if (heart.at - heartSent > 1000) { heartSent = heart.at; heartChannel?.postMessage(heart); }
}

// THE RECORD: { on, started, samples: [{ t, held, values, weather, heart }] }, one sample a second, an hour at most
const REC = 'soma-knobs-record';
const readRecord = () => { try { return JSON.parse(localStorage.getItem(REC) || 'null') ?? { on: false, started: 0, samples: [] }; } catch { return { on: false, started: 0, samples: [] }; } };
const writeRecord = r => { try { localStorage.setItem(REC, JSON.stringify(r)); } catch { /* full or private */ } return r; };
function sampleRecord() {
  const r = readRecord();
  if (!r.on) return r;
  const t = Math.floor((Date.now() - r.started) / 1000);
  if (r.samples.length && r.samples.at(-1).t >= t) return r;        // another window took this second
  const k = readKnobs();
  let weather = 'none'; try { weather = localStorage.getItem('soma-weather') || 'none'; } catch { /* private */ }
  r.samples.push({ t, held: k.held, values: k.values, weather, heart: heart && Date.now() - heart.at < 5000 ? { bpm: heart.bpm, rmssd: heart.rmssd, breath: heart.breath, coherence: heart.coherence } : null });
  if (r.samples.length > 3600) r.samples.splice(0, r.samples.length - 3600);
  return writeRecord(r);
}
function saveRecord() {
  const r = readRecord();
  const blob = new Blob([JSON.stringify({ what: 'the Soma Machine: the knobs over time, and the heart where a strap was connected (an optional record; not a clinical measure)', started: new Date(r.started).toISOString(), samples: r.samples }, null, 1)], { type: 'application/json' });
  const a = document.createElement('a');
  a.href = URL.createObjectURL(blob);
  a.download = `soma-record-${new Date(r.started || Date.now()).toISOString().slice(0, 16).replace(/[:T]/g, '-')}.json`;
  document.body.append(a); a.click(); a.remove();
  setTimeout(() => URL.revokeObjectURL(a.href), 2000);
}

/** fn({ held, values }) whenever the knobs move, in this window or another. */
export function onKnobs(fn) {
  channel?.addEventListener('message', e => { if (e.data?.values) fn(e.data); });
  addEventListener('soma-knobs', e => fn(e.detail));
}

const CSS = `
.inst { position: fixed; right: 0; top: 50%; transform: translateY(-50%); z-index: 9000; display: flex; align-items: center; font: 11px 'Space Mono', monospace; color: #c9d4f2; }
.inst__tab { writing-mode: vertical-rl; padding: 12px 6px; background: rgba(8,12,20,.86); color: #c8a2ff; border: 1px solid rgba(200,162,255,.45); border-right: 0;
  border-radius: 8px 0 0 8px; cursor: pointer; font: 700 10px 'Space Mono', monospace; letter-spacing: .18em; }
.inst__tab b { writing-mode: horizontal-tb; display: block; margin-bottom: 6px; font-size: 13px; }
.inst.is-held .inst__tab { color: #ffd166; border-color: rgba(255,209,102,.6); }
.inst__panel { padding: 10px 12px; background: rgba(8,12,20,.94); border: 1px solid rgba(200,162,255,.35); border-right: 0; border-radius: 10px 0 0 10px; width: 330px; }
.inst__panel[hidden] { display: none; }
.inst__panel header { display: flex; align-items: baseline; gap: 8px; margin-bottom: 8px; } .inst__panel header b { color: #c8a2ff; letter-spacing: .14em; }
.inst__panel header small { color: #7d88a6; font-size: 9px; }
.inst__knobs { display: grid; grid-template-columns: repeat(7, 1fr); gap: 4px; text-align: center; }
.inst__knobs label { display: flex; flex-direction: column; align-items: center; gap: 3px; }
.inst__knobs input { writing-mode: vertical-lr; direction: rtl; width: 18px; height: 110px; accent-color: #c8a2ff; }
.inst__knobs span { font-weight: 700; color: #e6dcff; } .inst__knobs small { font-size: 7px; color: #7d88a6; letter-spacing: .04em; }
.inst__row { display: flex; flex-wrap: wrap; gap: 4px; align-items: center; margin-top: 8px; }
.inst__row button { font: 700 9px 'Space Mono', monospace; color: #c9d4f2; background: #161d2b; border: 1px solid #2a3448; border-radius: 5px; padding: 3px 6px; cursor: pointer; }
.inst__row button.is-on { color: #04121a; background: #c8a2ff; border-color: #c8a2ff; }
.inst__row button[data-hold].is-on { background: #ffd166; border-color: #ffd166; }
.inst__say { color: #7d88a6; font-size: 9px; margin-top: 6px; min-height: 2.4em; }
body.clean .inst, body.show-mode .inst { display: none; }
@media print { .inst { display: none; } }`;

function mount() {
  if (document.querySelector('.inst')) return;
  const style = document.createElement('style');
  style.textContent = CSS;
  document.head.append(style);
  const el = document.createElement('div');
  el.className = 'inst';
  el.innerHTML = `<button type="button" class="inst__tab" title="THE INSTRUMENT: the seven modes, on every page, mid-flight too"><b>◉</b>INSTRUMENT</button>
    <div class="inst__panel" hidden><header><b>THE INSTRUMENT</b><small>the seven modes, as you set them · no sensor</small></header>
    <div class="inst__knobs">${KNOB_IDS.map(id => `<label title="${KNOB_NAMES[id]}"><input type="range" min="0" max="1" step="0.05" value="0" data-k="${id}" aria-label="${KNOB_NAMES[id]}" /><span>${id}</span><small>${KNOB_NAMES[id]}</small></label>`).join('')}</div>
    <div class="inst__row"><button type="button" data-hold title="HOLD: the knobs stand for the modes in every window; RELEASE gives them back">HOLD</button><button type="button" data-zero>ZERO</button><button type="button" data-rec title="RECORD: the knobs once a second on every page, and the heart beside them if a strap is connected (optional)">● RECORD</button><button type="button" data-save title="SAVE the record as a JSON file">⇩ SAVE</button></div>
    <div class="inst__row" title="THE WEATHER INSIDE: where a journey begins (JOURNEY's CONDITIONS)">${WEATHERS.filter(w => w.id !== 'live').map(w => `<button type="button" data-w="${w.id}" title="${w.say}">${w.name}</button>`).join('')}</div>
    <div class="inst__say"></div></div>`;
  for (const b of el.querySelectorAll('button')) b.classList.add('ui-own');   // its own look, not the theme's buttons
  document.body.append(el);
  const panel = el.querySelector('.inst__panel'), say = el.querySelector('.inst__say');
  const show = k => {
    el.classList.toggle('is-held', k.held);
    for (const input of el.querySelectorAll('[data-k]')) if (document.activeElement !== input) input.value = String(k.values[input.dataset.k]);
    el.querySelector('[data-hold]').classList.toggle('is-on', k.held);
    el.querySelector('[data-hold]').textContent = k.held ? 'HELD · RELEASE' : 'HOLD';
    const w = readWeather();
    for (const b of el.querySelectorAll('[data-w]')) b.classList.toggle('is-on', b.dataset.w === w.id);
    const r = readRecord();
    el.querySelector('[data-rec]').classList.toggle('is-on', r.on);
    el.querySelector('[data-rec]').textContent = r.on ? `■ STOP · ${r.samples.length} S` : '● RECORD';
    el.querySelector('[data-save]').disabled = !r.samples.length;
    say.textContent = r.on ? `Recording: the knobs once a second${heart && Date.now() - heart.at < 5000 ? ', and the heart' : ''}, on every page.`
      : k.held ? 'The knobs stand for the modes, on every page, until RELEASE.' : `The weather inside: ${w.say}.`;
  };
  el.querySelector('.inst__tab').addEventListener('click', () => { panel.hidden = !panel.hidden; });
  el.addEventListener('input', e => {
    const id = e.target.dataset?.k; if (!id) return;
    const k = readKnobs(); k.values[id] = Number(e.target.value); k.held = true;
    show(writeKnobs(k));
  });
  el.addEventListener('click', e => {
    const b = e.target.closest('button'); if (!b || b.classList.contains('inst__tab')) return;
    const k = readKnobs();
    if (b.hasAttribute('data-rec')) { const r = readRecord(); writeRecord(r.on ? { ...r, on: false } : { on: true, started: Date.now(), samples: [] }); sampleRecord(); show(k); }
    else if (b.hasAttribute('data-save')) saveRecord();
    else if (b.hasAttribute('data-hold')) show(writeKnobs({ ...k, held: !k.held }));
    else if (b.hasAttribute('data-zero')) show(writeKnobs({ held: k.held, values: {} }));
    else if (b.dataset.w) {
      setWeather(b.dataset.w);
      const w = WEATHERS.find(x => x.id === b.dataset.w);
      show(writeKnobs({ held: k.held, values: w?.modes ?? {} }));   // the knobs start from the weather; HOLD keeps them
    }
  });
  onKnobs(show);
  addEventListener('storage', e => { if (e.key === KEY || e.key === 'soma-weather') show(readKnobs()); });
  show(readKnobs());
  setInterval(() => { if (readRecord().on) { sampleRecord(); show(readKnobs()); } }, 1000);
  window.instrument = {
    get record() { const r = readRecord(); return { on: r.on, samples: r.samples.length, last: r.samples.at(-1) ?? null }; },
    get knobs() { return readKnobs(); },
    get open() { return !panel.hidden; },
    toggle() { panel.hidden = !panel.hidden; },
  };
}

const framed = (() => { try { return window.top !== window; } catch { return true; } })();
if (typeof document !== 'undefined' && !framed && new URLSearchParams(location.search).get('ui') !== 'clean') {
  if (document.body) mount(); else addEventListener('DOMContentLoaded', mount, { once: true });
}
