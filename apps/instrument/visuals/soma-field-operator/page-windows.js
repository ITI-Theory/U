// page-windows.js: THE PAGES AS WINDOWS (the author, 3 Dec: "clicking on rooms, library, in fact most things on the
// machine, brings me to either a maxed screen or a new view ... and if full page, normally takes me back to the start
// page ... we need some consistency"; his pick: a page opens as a window inside the app, which never leaves).
// In the main app, a link is read by where it goes:
//   a place or a room (index.html#voyage=...)   a move in this app: the address changes, TILE or MAX stays as it is
//   a window role (index.html?screen=engine)     that role in its own window (screens.js), this one stays
//   a page (library.html, sky.html ...)          the page as a window here, one per page, with _ ▢ ⇗ × (panels.js);
//                                                its own links to other pages open their windows here too (pagenav.js)
// Links that open elsewhere on purpose (a new tab, a download, the built editions under bld/ and dist/) are left alone.
import { LAST_VIEW } from './home.js';

// a room's keys: a link to another place leaves the current one's room behind, not stacked on top of it
const PLACE_KEYS = ['voyage', 'hall', 'choices', 'cave', 'caveout', 'palace', 'pf', 'golf', 'lfly', 'glass', 'kc'];

export function createPageWindows({ panelManager }) {
  const open = new Map();   // page file -> panel id

  function moveHere(url) {
    const now = new URLSearchParams(location.hash.slice(1));
    const want = new URLSearchParams(url.hash.slice(1));
    if (want.has('voyage')) for (const k of PLACE_KEYS) now.delete(k);
    for (const [k, v] of want) if (v) now.set(k, v); else now.delete(k);
    location.hash = now.toString();
  }

  function openPage(url, label) {
    const file = url.pathname.split('/').pop();
    const src = `./${file}${url.search}${url.hash}`;
    const name = (label || file.replace(/\.html$/, '')).replace(/^[›\s]+/, '').replace(/\s+/g, ' ').trim().toUpperCase();
    const id = open.get(file);
    if (id) {
      const el = document.querySelector(`[data-panel-id="${id}"]`);
      const f = el?.querySelector('iframe');
      if (f && f.getAttribute('src') !== src) f.src = src;
      el?.querySelector('.wm-titlebar__title')?.replaceChildren(document.createTextNode(name));
      panelManager.show(id);
      return;
    }
    const pid = `page-${file.replace(/\.html$/, '').replace(/[^\w-]/g, '')}`.slice(0, 40);
    const el = document.createElement('section');
    el.className = 'page-window';
    const f = document.createElement('iframe');
    f.src = src;
    f.title = name;
    el.append(f);
    // the first time: over the middle, under the top bar and above the bar (a saved place wins, panels.js)
    const top = Math.round(Math.max(0, ...[...document.querySelectorAll('.levels-bar, .explorer__bar')]
      .filter(b => b.getClientRects().length).map(b => b.getBoundingClientRect().bottom))) + 8;
    Object.assign(el.style, { left: `${Math.round(innerWidth * 0.06)}px`, top: `${top}px`, width: `${Math.round(innerWidth * 0.88)}px`,
      height: `${Math.max(240, innerHeight - top - 48)}px` });
    document.body.append(el);
    const close = () => { open.delete(file); panelManager.remove(pid); };
    panelManager.registerPanel(el, {
      id: pid, title: name, dockLabel: name.length > 14 ? `${name.slice(0, 13)}…` : name, minWidth: 360, minHeight: 240,
      onClose: close,
      onPopOut: () => { window.open(f.getAttribute('src'), `soma-page-${pid}`); close(); },
    });
    open.set(file, pid);
    panelManager.show(pid);
  }

  /** Where a link goes, done the app's way; false when it is not the app's to handle. */
  function navigate(href, label = '') {
    let url;
    try { url = new URL(href, location.href); } catch { return false; }
    if (url.origin !== location.origin || /\/(bld|dist)\//.test(url.pathname)) return false;
    const file = url.pathname.split('/').pop() || 'index.html';
    if (!file.endsWith('.html')) return false;
    if (file === 'index.html') {
      const role = url.searchParams.get('screen');
      if (role) { window.open(url.toString(), `soma-${role}`); return true; }
      if (url.search) return false;
      moveHere(url);
      return true;
    }
    openPage(url, label);
    return true;
  }

  document.addEventListener('click', event => {
    if (event.defaultPrevented || event.button !== 0 || event.ctrlKey || event.metaKey || event.shiftKey || event.altKey) return;
    const a = event.target.closest?.('a[href]');
    if (!a || a.target || a.hasAttribute('download')) return;
    if (navigate(a.getAttribute('href'), a.textContent)) event.preventDefault();
  }, true);
  // the pages inside the windows hand their links here (pagenav.js)
  window.somaNavigate = navigate;
  // a page's own ◂ back, inside its window, closes that window (home.js)
  window.somaClosePage = file => { const id = open.get(file); if (!id) return false; open.delete(file); panelManager.remove(id); return true; };
  // where the app was, for a page opened on its own: its ◂ comes back here, not to a fresh start (pagenav.js)
  const remember = () => { try { localStorage.setItem(LAST_VIEW, location.hash); } catch { /* private mode */ } };
  addEventListener('pagehide', remember);
  document.addEventListener('visibilitychange', () => { if (document.hidden) remember(); });
  addEventListener('hashchange', remember);
  return { navigate, openPage };
}
