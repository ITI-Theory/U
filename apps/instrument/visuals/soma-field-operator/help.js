// help.js: HELP EVERYWHERE (ISS-168; the author, 10 Dec: "help is a gift", Microsoft Flight Simulator's style). A panel's
// "?" (panels.js) dims the panel and draws a numbered box over each control it shows, with the key under it: each
// number, the control's name and what it does. The words are the panel's entry in registry/help.yaml
// (public/model/help.json, scripts/generate.py) where it has its own for that control, else the control's hover text
// (`data-help`, `title`, `aria-label`, its own or its group's): one source, never typed twice. Under the key: what the
// panel is for, READ (the papers and books behind it, each at its anchor in THE LIBRARY, HTML or PDF as SETTINGS ›
// DOCUMENTS says) and ASK MORE (MOTHER, her `ask`). A page in a window is helped the same way, its controls read in
// its frame. No bridge needed: everything is in the app's own data (Steam-ready).
import { libraryHref } from './library-link.js';

const CONTROL = 'button, select, input:not([type="hidden"]), textarea, a[href], summary, [role="button"], [data-help]';
const MAX_BOXES = 40;
let data = null;
const load = () => (data ??= fetch('./model/help.json').then(r => (r.ok ? r.json() : { panels: {} })).catch(() => ({ panels: {} })));
const esc = s => String(s ?? '').replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c]);
const tidy = s => String(s ?? '').replace(/\s+/g, ' ').trim();
const own = el => tidy(el.dataset?.help || el.getAttribute('title') || el.getAttribute('aria-label'));

/** A control's name: its label, its text, or its value. */
function nameOf(el) {
  const doc = el.ownerDocument;
  if (el.id) { const l = doc.querySelector(`label[for="${CSS.escape(el.id)}"]`); if (l) return tidy(l.textContent); }
  const lab = el.closest('label');
  if (lab && lab !== el) return tidy([...lab.childNodes].filter(n => n.nodeType === 3 || !n.matches?.(CONTROL)).map(n => n.textContent).join(' '));
  return tidy(el.textContent || el.value || el.getAttribute('placeholder')).slice(0, 40);
}

/** What a control does: the entry's own words for it, else its hover text, else its label's or its group's (a
    `.control`, a labelled group, a fieldset: never a wider box, whose words are about something else). */
function textOf(el, keys, root) {
  const key = keys.find(k => { try { return el.matches(k.sel); } catch { return false; } });
  if (key) return key.text;
  if (own(el)) return own(el);
  for (let n = el.parentElement; n && n !== root; n = n.parentElement) {
    if (n.matches('label, .control, [role="group"], fieldset') && own(n)) return own(n);
  }
  return '';
}

/** A label that says what it does (three words or more) is its own help. */
const selfSaid = name => name.split(/\s+/).filter(Boolean).length >= 3;

/** The key's words, without the name said twice ("HOW TO OPERATE HOW TO OPERATE: ..."). */
function keyText(c) {
  if (!c.text) return '';
  const n = c.name.toUpperCase();
  return n && c.text.toUpperCase().startsWith(n) ? c.text.slice(c.name.length).replace(/^[\s:·.-]+/, '') : c.text;
}

/** The controls a panel shows now, with their boxes in the page's coordinates (a page's frame read the same way). */
export function controlsOf(panel, keys = []) {
  const out = [];
  const frames = [{ root: panel, dx: 0, dy: 0, clip: panel.getBoundingClientRect() }];
  for (const f of panel.querySelectorAll('iframe')) {
    try { if (f.contentDocument?.body) { const r = f.getBoundingClientRect(); frames.push({ root: f.contentDocument.body, dx: r.left, dy: r.top, clip: r }); } } catch { /* another origin: not read */ }
  }
  for (const { root, dx, dy, clip } of frames) {
    for (const el of root.querySelectorAll(CONTROL)) {
      if (el.closest('.wm-titlebar, .wm-resize, .help-overlay')) continue;
      if (el.matches('[data-help]') && !el.matches(CONTROL.replace(', [data-help]', '')) && el.querySelector(CONTROL)) continue;
      const r = el.getBoundingClientRect();
      if (r.width < 2 || r.height < 2) continue;
      const box = { left: r.left + dx, top: r.top + dy, right: r.right + dx, bottom: r.bottom + dy };
      if (box.right <= clip.left || box.left >= clip.right || box.bottom <= clip.top || box.top >= clip.bottom) continue;
      const view = el.ownerDocument.defaultView;
      if (view.getComputedStyle(el).visibility === 'hidden') continue;
      out.push({ el, box, name: nameOf(el), text: textOf(el, keys, root) });
      if (out.length >= MAX_BOXES) return out;
    }
  }
  return out;
}

export function createHelp({ askMother = null } = {}) {
  let overlay = null;
  const state = { open: null, boxes: 0, missing: [], docs: 0 };
  const close = () => { overlay?.remove(); overlay = null; state.open = null; };

  async function open(id, panel, title = '') {
    close();
    const entry = (await load()).panels?.[id] ?? null;
    if (!panel || panel.hidden) return;
    const keys = entry?.keys ?? [];
    const controls = controlsOf(panel, keys);
    const pr = panel.getBoundingClientRect();
    overlay = document.createElement('div');
    overlay.className = 'help-overlay';
    overlay.innerHTML = `<div class="help-overlay__dim" style="left:${pr.left}px;top:${pr.top}px;width:${pr.width}px;height:${pr.height}px"></div>`
      + controls.map((c, i) => `<div class="help-overlay__box" style="left:${c.box.left - 2}px;top:${c.box.top - 2}px;width:${c.box.right - c.box.left + 4}px;height:${c.box.bottom - c.box.top + 4}px"><b>${i + 1}</b></div>`).join('');
    const card = document.createElement('aside');
    card.className = 'help-overlay__card';
    card.setAttribute('role', 'dialog');
    card.setAttribute('aria-label', `Help: ${title || id}`);
    const docs = entry?.docs ?? [];
    card.innerHTML = `<p class="help-overlay__kicker">? HELP</p><h2>${esc(title || id)}</h2>`
      + `<p class="help-overlay__what">${esc(entry?.what || 'This panel\'s controls, numbered; each one\'s words are its own hover text.')}</p>`
      + (controls.length ? `<ol class="help-overlay__keys">${controls.map(c => `<li><b>${esc(c.name || '·')}</b>${keyText(c) ? ` ${esc(keyText(c))}` : ''}</li>`).join('')}</ol>` : '<p>No controls showing: open a section to see its own.</p>')
      + (docs.length ? `<p class="help-overlay__read">READ: ${docs.map(d => `<a href="${esc(libraryHref(d.id, { anchor: d.anchor ?? '' }))}" title="${esc(d.title)}${d.anchor ? ` at ${esc(d.anchor)}` : ''}">${esc(d.id.replace(/^C2-book-0?/, 'Book '))}</a>`).join(' · ')}</p>` : '')
      + `<p class="help-overlay__acts">${askMother ? '<button type="button" data-help-ask>ASK MOTHER MORE</button> ' : ''}<button type="button" data-help-close>CLOSE (ESC)</button></p>`;
    overlay.append(card);
    document.body.append(overlay);
    // the key beside the panel where there is room, else below it, else over its lower half
    const cw = Math.min(380, innerWidth - 16);
    card.style.width = `${cw}px`;
    const ch = Math.min(card.scrollHeight, innerHeight * 0.8);
    let x = pr.right + 10, y = pr.top;
    if (x + cw > innerWidth - 8) x = pr.left - cw - 10;
    if (x < 8) { x = Math.max(8, Math.min(pr.left, innerWidth - cw - 8)); y = pr.bottom + 10 + ch < innerHeight ? pr.bottom + 10 : Math.max(8, innerHeight - ch - 8); }
    Object.assign(card.style, { left: `${Math.round(x)}px`, top: `${Math.round(Math.max(8, Math.min(y, innerHeight - ch - 8)))}px`, maxHeight: `${Math.round(innerHeight * 0.8)}px` });
    overlay.addEventListener('click', e => {
      if (e.target.closest('[data-help-ask]')) { askMother?.(entry?.ask || `Explain the ${title || id} panel.`, id); close(); return; }
      if (e.target.closest('[data-help-close]') || !e.target.closest('.help-overlay__card')) close();
    });
    Object.assign(state, { open: id, boxes: controls.length, missing: controls.filter(c => !c.text && !selfSaid(c.name)).map(c => c.name || c.el.outerHTML.slice(0, 60)), docs: docs.length });
  }

  document.addEventListener('wm-help', e => open(e.detail.id, e.detail.element, e.detail.title));
  addEventListener('keydown', e => { if (e.key === 'Escape' && overlay) close(); });
  addEventListener('resize', close);
  const api = { open, close, state, entry: async id => (await load()).panels?.[id] ?? null };
  window.somaHelp = api;
  return api;
}
