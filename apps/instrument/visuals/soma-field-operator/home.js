// home.js: the way back to the Soma Machine from a page, the same everywhere (the author, 3 Dec: "if full page, normally
// takes me back to the start page"). A page in a window inside the app: that window closes (page-windows.js). A page
// popped out of the app: the app's own window comes forward. A page on its own: the app where it was (page-windows.js
// remembers the address), never a fresh start.
export const LAST_VIEW = 'soma-last-view';

export function lastView() {
  try { return localStorage.getItem(LAST_VIEW) || ''; } catch { return ''; }
}

export function homeHref() {
  return `./index.html${lastView()}`;
}

export function backToMachine() {
  const file = location.pathname.split('/').pop();
  if (window.top !== window) {
    try { if (window.top.somaClosePage?.(file)) return; } catch { /* not the app's frame */ }
  }
  try {
    if (window.opener && !window.opener.closed && window.opener.location.origin === location.origin) { window.opener.focus(); return; }
  } catch { /* another origin */ }
  location.href = homeHref();
}
