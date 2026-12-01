// usc-screen.js (ISS-132, the author, 28 Nov: "a neat standalone product, shipped with a gui (USM with some startup
// flag...)"): the Soma Machine as USC's GUI, `?screen=usc`. Every claim of the [T]-Theory model with the state the Lean
// kernel computed for it, the label its document gives it and the verdict, and what it rests on; filtered by state,
// by document, by words. Sherlock's and the other tools' findings above. Read from public/model/claims.json and
// usc.json (sherlock/usc.py app); nothing is computed here.

import { USC_STATES, renderUsc } from './screens.js';

/** A state's row in USC_STATES: "kernel-verified in [X]" is kernel-verified, "derived under assumptions: ..." derived. */
export function stateKey(state) {
  const s = String(state ?? '');
  if (s.startsWith('kernel-verified')) return 'kernel_verified';
  if (s.startsWith('derived')) return 'derived';
  if (s.startsWith('frontier')) return 'frontier';
  if (s.startsWith('refuted')) return 'refuted';
  if (s.startsWith('inconsistent')) return 'inconsistent';
  return 'open';
}

export function createUscScreen({ base = '' } = {}) {
  const root = document.createElement('section');
  root.className = 'usc-screen';
  root.innerHTML = `
    <header><p class="usc-screen__kicker">[T]-THEORY UNDER THE COMPILER</p><h1>USC</h1>
      <p class="usc-screen__hint">Every claim of the model with the state the Lean kernel computed for it, the label its document gives it, and the verdict. Nothing here is typed by hand.</p></header>
    <div class="usc-screen__state"></div>
    <div class="usc-screen__filters">
      <div class="usc-screen__states" role="group" aria-label="Filter by state"></div>
      <select class="usc-screen__doc" aria-label="Filter by document"><option value="">EVERY DOCUMENT</option></select>
      <input class="usc-screen__find" type="search" placeholder="words, an id, a name" aria-label="Find a claim" />
      <span class="usc-screen__count"></span>
    </div>
    <ol class="usc-screen__list"></ol>
    <aside class="usc-screen__detail" hidden aria-live="polite"></aside>`;
  document.body.append(root);
  renderUsc(root.querySelector('.usc-screen__state'), base);
  const statesEl = root.querySelector('.usc-screen__states');
  const docEl = root.querySelector('.usc-screen__doc');
  const findEl = root.querySelector('.usc-screen__find');
  const countEl = root.querySelector('.usc-screen__count');
  const list = root.querySelector('.usc-screen__list');
  const detail = root.querySelector('.usc-screen__detail');
  const on = new Set(USC_STATES.map(([k]) => k));
  let claims = [];
  let byName = new Map();

  // The SheerLuck view of one claim (ISS-127, the chats' usc-in-sm): the claim as a deduction, what it rests on (each
  // a step back), what rests on it (each a step on), its document's label and the verdict, where it is in the Lean.
  function show(c) {
    if (!c) { detail.hidden = true; return; }
    const colour = USC_STATES.find(([k]) => k === c.key)?.[2];
    const link = n => {
      const t = byName.get(n);
      return t ? `<button type="button" data-name="${n}" style="--state:${USC_STATES.find(([k]) => k === t.key)?.[2]}">${t.id}</button> <small>${t.state.split(/[:\[]/)[0].trim().replace(/\s+in$/, '')}</small>`
        : `<code>${n}</code> <small>(outside the model's claims: a definition or Mathlib)</small>`;
    };
    const above = claims.filter(x => x.rests_on?.includes(c.name));
    detail.style.setProperty('--state', colour);
    detail.innerHTML = `<header><span>SHERLOCK · THE DEDUCTION</span><button type="button" class="usc-screen__close" aria-label="Close">×</button></header>
      <h2></h2><p class="usc-screen__dstate"></p><p class="usc-screen__dtext"></p>
      <h3>RESTS ON</h3>${c.rests_on?.length ? `<ul>${c.rests_on.map(n => `<li>${link(n)}</li>`).join('')}</ul>` : '<p><small>nothing in the model: its own proof (or an open statement)</small></p>'}
      <h3>WHAT RESTS ON IT</h3>${above.length ? `<ul>${above.map(x => `<li>${link(x.name)}</li>`).join('')}</ul>` : '<p><small>nothing yet</small></p>'}
      <h3>WHERE</h3><p><code class="usc-screen__at"></code><br /><small class="usc-screen__name"></small></p>`;
    detail.querySelector('h2').textContent = c.id;
    detail.querySelector('.usc-screen__dstate').textContent = `${c.state}${c.labels.length ? ` · its document says ${c.labels.join(', ')}${c.verdict ? ` (${c.verdict})` : ''}` : ''}`;
    detail.querySelector('.usc-screen__dtext').textContent = c.text;
    detail.querySelector('.usc-screen__at').textContent = c.at || c.module;
    detail.querySelector('.usc-screen__name').textContent = `${c.name} · ${c.module}`;
    detail.hidden = false;
    detail.dataset.claim = c.id;
    const u = new URL(location.href); u.searchParams.set('claim', c.id); history.replaceState(null, '', u);
  }
  detail.addEventListener('click', e => {
    if (e.target.closest('.usc-screen__close')) { show(null); const u = new URL(location.href); u.searchParams.delete('claim'); history.replaceState(null, '', u); return; }
    const b = e.target.closest('button[data-name]');
    if (b) show(byName.get(b.dataset.name));
  });
  list.addEventListener('click', e => {
    const li = e.target.closest('li[data-id]');
    if (li) show(claims.find(c => c.id === li.dataset.id));
  });

  function render() {
    const words = findEl.value.trim().toLowerCase().split(/\s+/).filter(Boolean);
    const shown = claims.filter(c => on.has(c.key) && (!docEl.value || c.module === docEl.value)
      && words.every(w => c.hay.includes(w)));
    countEl.textContent = `${shown.length} of ${claims.length}`;
    list.replaceChildren(...shown.slice(0, 400).map(c => {
      const li = document.createElement('li');
      li.dataset.state = c.key;
      li.dataset.id = c.id;
      const colour = USC_STATES.find(([k]) => k === c.key)?.[2];
      li.style.setProperty('--state', colour);
      li.innerHTML = '<p class="usc-screen__head"><b></b> <span class="usc-screen__st"></span> <span class="usc-screen__label"></span></p><p class="usc-screen__text"></p>';
      li.querySelector('b').textContent = c.id;
      li.querySelector('.usc-screen__st').textContent = c.state.replace(/^[^:\[]+/, s => s.toUpperCase());  // the Lean names keep their case
      li.querySelector('.usc-screen__label').textContent = c.labels.length ? `labelled ${c.labels.join(', ')}${c.verdict ? `: ${c.verdict}` : ''}` : '';
      li.querySelector('.usc-screen__text').textContent = c.text;
      if (c.rests_on?.length) li.title = `rests on ${c.rests_on.join(', ')}`;
      return li;
    }));
    if (shown.length > 400) {
      const more = document.createElement('li');
      more.className = 'usc-screen__more';
      more.textContent = `${shown.length - 400} more: narrow by state, document or words`;
      list.append(more);
    }
  }

  fetch(`${base}model/claims.json`).then(r => (r.ok ? r.json() : null)).catch(() => null).then(data => {
    if (!data?.claims) {
      list.innerHTML = '<li class="usc-screen__more">The claims were not built here (<code>make -C sherlock usm-data</code>).</li>';
      return;
    }
    claims = data.claims.map(c => ({ ...c, key: stateKey(c.state), hay: `${c.id} ${c.name} ${c.text} ${c.labels.join(' ')}`.toLowerCase() }));
    byName = new Map(claims.map(c => [c.name, c]));
    const count = k => claims.filter(c => c.key === k).length;
    for (const [k, label, colour] of USC_STATES) {
      const b = document.createElement('button');
      b.type = 'button';
      b.dataset.state = k;
      b.setAttribute('aria-pressed', 'true');
      b.style.setProperty('--state', colour);
      b.textContent = `${label} ${count(k)}`;
      b.addEventListener('click', () => {
        if (on.has(k)) on.delete(k); else on.add(k);
        b.setAttribute('aria-pressed', String(on.has(k)));
        render();
      });
      statesEl.append(b);
    }
    for (const m of [...new Set(claims.map(c => c.module))].sort()) docEl.add(new Option(m.replace(/^TTheory\./, ''), m));
    render();
    const want = new URLSearchParams(location.search).get('claim');
    if (want) show(claims.find(c => c.id === want));
  });
  docEl.addEventListener('change', render);
  findEl.addEventListener('input', render);
  return { root, render, show: id => show(claims.find(c => c.id === id)) };
}
