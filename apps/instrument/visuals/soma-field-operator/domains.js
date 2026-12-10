// domains.js: the academic dependent-type browser in the app (ISS-141; TTLib/Machine/Browser.lean). Beside the observation
// layers, DOMAINS: fourteen switches, T-Theory's own and the books'. With domains D on, the level σ in view shows
// Soma(D, σ) = Σ φ : Field σ, Π d ∈ D, Layer(d, σ, φ): the physics as it is, and for each domain on its layer there,
// that is its book's ledger rows placed on the floor (public/model/layers.json, `make -C sherlock usm-data`; the levels
// Sherlock's suggestion in registry/book-floors.yaml, the author confirming). Non-interference, on the screen: the
// domains only add this panel; they never change the view (Browser.non-interference; domains-check.mjs checks it).
// The switches persist in localStorage; ?domains=law,philosophy opens with those on.

import { USC_STATES } from './screens.js';

const KEY = 'soma.domains';
const COLOUR = Object.fromEntries(USC_STATES.map(([id, , c]) => [id, c]));
const stateId = s => ({ 'kernel-verified': 'kernel_verified', 'derived-under-assumptions': 'derived' }[s] ?? String(s).replace(/-/g, '_'));
const esc = s => String(s).replace(/[&<>]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;' }[c]));
// the claims' words as plain text: the documents' `label` marks dimmed, TeX's $ dropped
const words = s => esc(String(s).replace(/\$/g, '')).replace(/`([^`]+)`/g, '<span class="dl-tag">$1</span>');

export function createDomains(switchesEl, panelEl) {
  const params = new URLSearchParams(location.search);
  let on = new Set((params.get('domains') ?? localStorage.getItem(KEY) ?? '').split(',').filter(Boolean));
  let data = null, level = null, shown = '';

  fetch(`${import.meta.env.BASE_URL}model/layers.json`).then(r => (r.ok ? r.json() : null)).catch(() => null).then(d => {
    data = d;
    if (!data) { switchesEl.innerHTML = '<small>no layers.json (make -C sherlock usm-data)</small>'; return; }
    switchesEl.innerHTML = data.domains.map(d => `<label title="${esc(d.label)}: its book's claims on this level"><input type="checkbox" data-domain="${d.id}"${on.has(d.id) ? ' checked' : ''} /> ${esc(d.label)}</label>`).join('');
    switchesEl.addEventListener('change', e => {
      const id = e.target?.dataset?.domain;
      if (!id) return;
      if (e.target.checked) on.add(id); else on.delete(id);
      localStorage.setItem(KEY, [...on].join(','));
      render(true);
    });
    render(true);
  });

  function row(r) {
    const st = stateId(r.state);
    return `<li data-row="${esc(r.id)}"><b style="color:${COLOUR[st] ?? '#ccc'}" title="the model's state">${esc(st.replace('_', '-').toUpperCase())}</b> `
      + `${words(r.text)}${r.confirmed ? '' : ' <i title="the level is Sherlock\'s suggestion (registry/book-floors.yaml)">suggested</i>'}</li>`;
  }

  function render(force = false) {
    if (!data) return;
    const key = `${level}|${[...on].sort().join(',')}`;
    if (!force && key === shown) return;
    shown = key;
    const ds = data.domains.filter(d => on.has(d.id));
    panelEl.hidden = ds.length === 0;
    if (!ds.length) { panelEl.innerHTML = ''; return; }
    const here = (data.layers[level] ?? {});
    const n = ds.reduce((s, d) => s + (here[d.id]?.length ?? 0), 0);
    let html = `<header>AT THIS LEVEL: <b>${esc(String(level ?? '').toUpperCase())}</b> · ${ds.length} DOMAIN${ds.length > 1 ? 'S' : ''} ON · ${n} CLAIM${n === 1 ? '' : 'S'}</header>`;
    for (const d of ds) {
      const rows = here[d.id] ?? [];
      html += `<section data-domain="${d.id}"><h4>${esc(d.label)} <small>${rows.length || 'silent here'}</small></h4>${rows.length ? `<ul>${rows.map(row).join('')}</ul>` : ''}</section>`;
    }
    const across = ds.flatMap(d => (data.across[d.id] ?? []).map(r => ({ ...r, domain: d.id })));
    if (across.length) html += `<details><summary>ACROSS THE LEVELS (${across.length})</summary><ul>${across.map(row).join('')}</ul></details>`;
    if (data.common?.length) html += `<details><summary>COMMON TO THE BOOKS (${data.common.length})</summary><ul>${data.common.map(row).join('')}</ul></details>`;
    html += '<footer>The physics is untouched: the domains add layers, never alter the view (Browser.non-interference). A bridge shows only with both its domains on.</footer>';
    panelEl.innerHTML = html;
  }

  return {
    /** Called each frame with the level in view; re-renders only when it or the switches change. */
    update(levelId) { if (levelId !== level) { level = levelId; render(); } },
    get on() { return [...on]; },
    set(ids) {
      on = new Set(ids); localStorage.setItem(KEY, ids.join(','));
      for (const el of switchesEl.querySelectorAll('input[data-domain]')) el.checked = on.has(el.dataset.domain);
      render(true);
    },
    shownDomains: () => [...panelEl.querySelectorAll('section[data-domain]')].map(s => s.dataset.domain),
    ready: () => data !== null,
  };
}
