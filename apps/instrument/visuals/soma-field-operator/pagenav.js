// pagenav.js: one strip on every standalone page (the author's UAT, 1 Dec, ISS-149: "no back button or other nav ...
// whereami? ... otherwise it's not part of anything"). ◂ THE SOMA MACHINE, where this page is (its group › the page),
// PAGES ▾, every page by its group, and ROOMS ▾, every room (ISS-153: the places' own, the nightclub, the observatory). Top centre by default; a page whose top centre is taken (the voyage's compass)
// says <meta name="pagenav" content="bottom">. Hidden in a frame, with ?ui=clean, and while the page is in its own
// clean or projecting mode (body.clean, body.show-mode).
import './idle.js';
import { GROUPS, ROOMS, THEMED } from './pages.js';
import { bindSwitches } from './theme.js';
import { startFxOverlay, fxSelect } from './fx-overlay.js';
import { beatSelect } from './beat.js';
import { backToMachine, homeHref } from './home.js';

const here = location.pathname.split('/').pop() || 'index.html';
// a page shown in several forms (?world=, ?preset=): its entry is the one whose query this address carries
const here_q = new URLSearchParams(location.search);
const matches = href => { const [p, q] = href.split('?'); if (p !== here) return false; if (!q) return true; return [...new URLSearchParams(q)].every(([k, v]) => !here_q.has(k) || here_q.get(k) === v); };
const found = GROUPS.flatMap(([g, pages]) => pages.map(([href, label]) => ({ g, href, label }))).find(x => matches(x.href));
const esc = s => String(s).replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c]);

// In a window inside the app (page-windows.js): a link to another page or to a place is the app's to open (a window of
// its own, a move); a link within this page stays here
if (window.top !== window) {
  document.addEventListener('click', event => {
    if (event.defaultPrevented || event.button !== 0 || event.ctrlKey || event.metaKey || event.shiftKey || event.altKey) return;
    const a = event.target.closest?.('a[href]');
    if (!a || a.target || a.hasAttribute('download')) return;
    let url;
    try { url = new URL(a.getAttribute('href'), location.href); } catch { return; }
    if (url.pathname === location.pathname) return;
    try { if (window.top.somaNavigate?.(url.href, a.textContent)) event.preventDefault(); } catch { /* not the app's frame */ }
  }, true);
}

// ◂ THE SOMA MACHINE: back to where the app was (page-windows.js remembers it), never a fresh start; a page popped out
// of the app goes back to the app's own window

if (window.top === window && new URLSearchParams(location.search).get('ui') !== 'clean') {
  const bottom = document.querySelector('meta[name="pagenav"]')?.content === 'bottom';
  const style = document.createElement('style');
  style.textContent = `
    .pagenav { position: fixed; left: 50%; transform: translateX(-50%); ${bottom ? 'bottom: 6px' : 'top: 4px'}; z-index: 2000;
      display: flex; gap: 8px; align-items: center; padding: 3px 10px; font: 11px/1.3 'Space Mono', Consolas, monospace;
      color: #c9d4f2; background: rgba(5,7,14,.78); border: 1px solid rgba(94,231,255,.35); border-radius: 3px; }
    .pagenav a, .pagenav button { color: #5ee7ff; text-decoration: none; background: none; border: 0; font: inherit; cursor: pointer; padding: 0; }
    .pagenav b { color: #ffd166; font-weight: 700; }
    .pagenav__menu { position: absolute; ${bottom ? 'bottom: 100%' : 'top: 100%'}; right: 0; display: none; grid-template-columns: repeat(4, auto);
      gap: 4px 18px; padding: 8px 12px; background: rgba(5,7,14,.95); border: 1px solid rgba(94,231,255,.35); white-space: nowrap; }
    .pagenav[data-open="pages"] .pagenav__pages, .pagenav[data-open="rooms"] .pagenav__rooms { display: grid; }
    .pagenav__rooms { grid-template-columns: repeat(3, auto); }
    .pagenav__menu small { display: block; color: #8a93ad; margin-bottom: 2px; }
    .pagenav__menu h6 { margin: 0 0 2px; font: 700 10px 'Space Mono', monospace; color: #9fb4ff; letter-spacing: .08em; }
    .pagenav__menu a { display: block; padding: 1px 0; }
    .pagenav__menu a.here { color: #ffd166; }
    .pagenav__look { grid-column: 1 / -1; display: flex; gap: 14px; align-items: center; border-top: 1px solid rgba(94,231,255,.2); padding-top: 6px; }
    .pagenav__look h6 { margin: 0; }
    .pagenav__fx { font: inherit; background: #05070e; color: #5ee7ff; border: 1px solid rgba(94,231,255,.35); padding: 1px 4px; }
    .pagenav__look label { display: flex; gap: 4px; align-items: center; cursor: pointer; }
    body.clean .pagenav, body.show-mode .pagenav, body.ui-clean .pagenav { display: none; }`;
  document.head.append(style);
  const nav = document.createElement('nav');
  nav.className = 'pagenav';
  nav.setAttribute('aria-label', 'The Soma Machine: where this page is, and the others');
  nav.innerHTML = `<a href="${esc(homeHref())}" class="pagenav__back">◂ THE SOMA MACHINE</a><span>${found ? `${esc(found.g)} › <b>${esc(found.label.replace(/^› /, ''))}</b>` : `<b>${esc(document.title.split('·')[0].trim())}</b>`}</span>
    <button type="button" class="ui-own" data-menu="pages" aria-expanded="false">PAGES ▾</button>
    <button type="button" class="ui-own" data-menu="rooms" aria-expanded="false">ROOMS ▾</button>
    <div class="pagenav__menu pagenav__rooms"><div><h6>THE PLACES' ROOMS</h6>${ROOMS.map(([href, label, where]) =>
      `<a href="./${href}" title="in ${esc(where)}">${esc(label)}</a>`).join('')}</div>${THEMED.map(r => `<div><h6>${esc(r.name)}</h6><small>${esc(r.note)}</small>${r.doors.map(([href, label]) =>
      `<a href="./${href}"${found?.href === href ? ' class="here"' : ''}>${esc(label)}</a>`).join('')}</div>`).join('')}</div>
    <div class="pagenav__menu pagenav__pages">${GROUPS.map(([g, pages]) => `<div><h6>${esc(g)}</h6>${pages.map(([href, label]) =>
      `<a href="./${href}"${found?.href === href ? ' class="here"' : ''}>${esc(label)}</a>`).join('')}</div>`).join('')}
      <div class="pagenav__look"><h6>THE LOOK</h6><label><input type="checkbox" data-look-switch="native" /> NATIVE</label>
        <label><input type="checkbox" data-look-switch="sections" /> ACCENT PER SECTION</label></div></div>`;
  nav.querySelector('.pagenav__back').addEventListener('click', event => { event.preventDefault(); backToMachine(); });
  bindSwitches(nav);
  nav.querySelector('.pagenav__look').append(fxSelect('pagenav__fx'), beatSelect('pagenav__fx'));
  startFxOverlay();
  const buttons = [...nav.querySelectorAll('button[data-menu]')];
  const show = menu => {
    if (menu) nav.dataset.open = menu; else delete nav.dataset.open;
    for (const b of buttons) b.setAttribute('aria-expanded', String(b.dataset.menu === menu));
  };
  for (const b of buttons) b.addEventListener('click', e => { e.stopPropagation(); show(nav.dataset.open === b.dataset.menu ? null : b.dataset.menu); });
  addEventListener('click', e => { if (!nav.contains(e.target)) show(null); });
  addEventListener('keydown', e => { if (e.key === 'Escape') show(null); });
  document.body.append(nav);
  window.pagenav = { here: found ?? null };
}
