// geotime.js: THE GEOLOGICAL TIME SCALE on the TIME axis (ISS-155; the author, 3 Dec: "geology ... geological times, are
// they in the T-T time epochs?"). An era of Earth's history, of life's or of ours, placed on the International
// Chronostratigraphic Chart: one row per rank, the eons, then the eras of the eon it falls in, that era's periods, and
// so down to the age, each row in proportion and in the chart's colours, a marker where the era is. The chart is
// public/model/geotime.json, written by `make -C sherlock geotime` from the ICS's own data (CC BY 4.0) after Lean
// checked that every unit's children tile it (sherlock/GeoTimeQueries.lean; the published chart's two slips corrected,
// named there).

// the eras' times (registry/eras.yaml) count seconds from the Big Bang, 13.8 billion Julian years ago
const T0_YEARS = 13.8e9, YEAR_S = 3.15576e7;
const RANKS = ['eon', 'era', 'period', 'sub-period', 'epoch', 'sub-epoch', 'age'];
const BANDS = new Set(['geological', 'palaeontology', 'human']);

let chart = null;
function load(base) {
  chart ??= fetch(`${base}model/geotime.json`).then(r => (r.ok ? r.json() : null)).catch(() => null).then(d => {
    if (!d) return null;
    const children = new Map();
    for (const u of d.units) children.set(u.parent, [...(children.get(u.parent) ?? []), u]);
    for (const list of children.values()) list.sort((a, b) => b.begin - a.begin);
    return { ...d, children };
  });
  return chart;
}

/** Millions of years ago for an era of eras.yaml, or null before the Earth's chart begins. */
export function maOfEra(era) {
  const s = Number(era?.time?.seconds_after_big_bang);
  if (!Number.isFinite(s)) return null;
  const ma = Math.max(0, (T0_YEARS - s / YEAR_S) / 1e6);
  return ma <= 4567 ? ma : null;
}

/** The units containing a time, from the eon down (the super-eon left out). */
export function chainAt(d, ma) {
  return d.units.filter(u => u.rank !== 'super-eon' && u.begin >= ma && (u.end < ma || (ma === 0 && u.end === 0)))
    .sort((a, b) => RANKS.indexOf(a.rank) - RANKS.indexOf(b.rank));
}

const esc = s => String(s).replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c]);
const fmt = ma => (ma >= 1000 ? `${(ma / 1000).toFixed(2)} Ga` : ma >= 1 ? `${+ma.toFixed(2)} Ma` : `${Math.round(ma * 1e6).toLocaleString('en')} years ago`);
const ink = hex => { const n = parseInt(hex.slice(1), 16); return ((n >> 16) * 299 + ((n >> 8) & 255) * 587 + (n & 255) * 114) / 1000 > 140 ? '#10131c' : '#f4f6ff'; };

function rowHtml(units, current, ma) {
  const from = units[0].begin, to = units[units.length - 1].end, span = from - to || 1;
  const cells = units.map(u => {
    const w = ((u.begin - u.end) / span) * 100;
    return `<span class="geotime__cell${u.id === current?.id ? ' here' : ''}" style="flex:${w} 0 0;background:${u.color};color:${ink(u.color)}" title="${esc(u.name)} (${u.rank}): ${u.approx ? 'c. ' : ''}${fmt(u.begin)} to ${u.end ? fmt(u.end) : 'now'}">${w > 9 ? esc(u.name) : ''}</span>`;
  }).join('');
  const at = Math.max(0, Math.min(100, ((from - ma) / span) * 100));
  return `<div class="geotime__row">${cells}<i class="geotime__mark" style="left:${at}%"></i></div>`;
}

/** The chart for an era, appended to the TIME axis's card (async; skipped when the card has moved on). */
export async function appendGeoTime(card, era, base = './') {
  if (!BANDS.has(era?.band)) return;
  const ma = maOfEra(era);
  if (ma === null) return;
  const d = await load(base);
  if (!d || card.dataset.era !== era.id) return;
  const chain = chainAt(d, ma);
  if (!chain.length) return;
  const rows = [rowHtml(d.units.filter(u => u.rank === 'eon').sort((a, b) => b.begin - a.begin), chain[0], ma)];
  for (let k = 1; k < chain.length; k++) {
    const sibs = d.children.get(chain[k - 1].id) ?? [];
    if (sibs.length) rows.push(rowHtml(sibs, chain[k], ma));
  }
  const box = document.createElement('div');
  box.className = 'geotime';
  box.innerHTML = `<p class="geotime__head">ON THE ROCKS' CLOCK · ${esc(fmt(ma))}</p>
    <p class="geotime__chain">${chain.map(u => `<b style="color:${u.color}">${esc(u.name)}</b>`).join(' › ')}</p>${rows.join('')}
    <p class="geotime__source">International Chronostratigraphic Chart (ICS, CC BY 4.0); its tiling checked in Lean, ${d.corrections.length} slips of the published data corrected (GeoTimeQueries)</p>`;
  card.querySelector('.geotime')?.remove();   // two renders of the same era may both arrive
  card.append(box);
}

export function injectGeoTimeStyles() {
  if (document.querySelector('#geotime-styles')) return;
  const style = document.createElement('style');
  style.id = 'geotime-styles';
  style.textContent = `
    .geotime { margin-top: 8px; padding-top: 7px; border-top: 1px solid rgba(246,199,90,.24); }
    .geotime__head, .geotime__source { margin: 0; color: var(--gold, #e2c27e); font: 700 7px/1.3 'Space Mono', monospace; }
    .geotime__source { margin-top: 4px; color: #8a93ad; font-weight: 400; }
    .geotime__chain { margin: 3px 0 5px; font: 700 8px/1.35 'Space Mono', monospace; }
    .geotime__row { position: relative; display: flex; height: 13px; margin: 2px 0; overflow: hidden; border: 1px solid rgba(234,245,255,.18); }
    .geotime__cell { display: flex; align-items: center; justify-content: center; min-width: 1px; overflow: hidden; white-space: nowrap; font: 700 6px/1 'Space Mono', monospace; opacity: .55; }
    .geotime__cell.here { opacity: 1; box-shadow: inset 0 0 0 1px #fff; }
    .geotime__mark { position: absolute; top: -1px; bottom: -1px; width: 2px; margin-left: -1px; background: #fff; box-shadow: 0 0 6px #fff; }
  `;
  document.head.append(style);
}
