// pagenav.js: one strip on every standalone page (the author's UAT, 1 Dec, ISS-149: "no back button or other nav ...
// whereami? ... otherwise it's not part of anything"). ◂ THE SOMA MACHINE, where this page is (its group › the page),
// and PAGES ▾, every page by its group. Top centre by default; a page whose top centre is taken (the voyage's compass)
// says <meta name="pagenav" content="bottom">. Hidden in a frame, with ?ui=clean, and while the page is in its own
// clean or projecting mode (body.clean, body.show-mode).
import { GROUPS } from './pages.js';
import { bindSwitches } from './theme.js';
import { startFxOverlay, fxSelect } from './fx-overlay.js';

const here = location.pathname.split('/').pop() || 'index.html';
const world = new URLSearchParams(location.search).get('world');
const matches = href => { const [p, q] = href.split('?'); return p === here && (!q || !world || q === `world=${world}`); };
const found = GROUPS.flatMap(([g, pages]) => pages.map(([href, label]) => ({ g, href, label }))).find(x => matches(x.href));
const esc = s => String(s).replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c]);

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
    .pagenav.open .pagenav__menu { display: grid; }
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
  nav.innerHTML = `<a href="./index.html">◂ THE SOMA MACHINE</a><span>${found ? `${esc(found.g)} › <b>${esc(found.label)}</b>` : `<b>${esc(document.title.split('·')[0].trim())}</b>`}</span>
    <button type="button" class="ui-own" aria-expanded="false">PAGES ▾</button>
    <div class="pagenav__menu">${GROUPS.map(([g, pages]) => `<div><h6>${esc(g)}</h6>${pages.map(([href, label]) =>
      `<a href="./${href}"${found?.href === href ? ' class="here"' : ''}>${esc(label)}</a>`).join('')}</div>`).join('')}
      <div class="pagenav__look"><h6>THE LOOK</h6><label><input type="checkbox" data-look-switch="native" /> NATIVE</label>
        <label><input type="checkbox" data-look-switch="sections" /> ACCENT PER SECTION</label></div></div>`;
  bindSwitches(nav);
  nav.querySelector('.pagenav__look').append(fxSelect('pagenav__fx'));
  startFxOverlay();
  const button = nav.querySelector('button');
  button.addEventListener('click', e => { e.stopPropagation(); const open = nav.classList.toggle('open'); button.setAttribute('aria-expanded', String(open)); });
  addEventListener('click', e => { if (!nav.contains(e.target)) { nav.classList.remove('open'); button.setAttribute('aria-expanded', 'false'); } });
  addEventListener('keydown', e => { if (e.key === 'Escape') nav.classList.remove('open'); });
  document.body.append(nav);
  window.pagenav = { here: found ?? null };
}
