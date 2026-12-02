// pager.js: THE PAGER (ISS-150; the author, 1 Dec: "in X i recall virtual window managers, with a nice UI so for each
// virtual window you saw what was on the actual screen ... i think this is just a virtual version of my 3 tabs"). Four
// desks on THE BAR, as an X pager's (fvwm's, awesomeWM's tags): HERE and the three tablets' TAB 1 to TAB 3. Each desk
// keeps its own view (the address) and its own panels (where each is, open or minimised); each is drawn on its button
// as a small screen: the last picture of it and its panels as outlines, the desk you are on live. A click, or
// Ctrl+Alt+1 to 4, moves you to a desk. The tablets (later, ISS-150): a TAB desk is what that tablet will show.
// USC (the author, 2 Dec): its own desk, the second, its windows tiled (usc-desk.js)
const KEY = 'soma-desks-v2';
const NAMES = ['HERE', 'USC', 'TAB 1', 'TAB 2', 'TAB 3'];
const USC = 1;
const TW = 64, TH = 36;

function read() {
  try { const d = JSON.parse(localStorage.getItem(KEY) || 'null'); if (d && Array.isArray(d.desks) && d.desks.length === NAMES.length) return d; } catch { /* private mode */ }
  return { current: 0, desks: NAMES.map(() => ({ hash: '', panels: null, thumb: '' })) };
}
function write(d) { try { localStorage.setItem(KEY, JSON.stringify(d)); } catch { /* full or private */ } }

export function createPager({ panelManager, canvases = () => [], uscDesk = null }) {
  const state = read();
  const box = document.createElement('span');
  box.className = 'wm-pager';
  box.setAttribute('role', 'group');
  box.setAttribute('aria-label', 'The pager: four desks');
  const buttons = NAMES.map((name, i) => {
    const b = document.createElement('button');
    b.type = 'button';
    b.className = 'wm-pager__desk ui-own';
    b.dataset.desk = String(i);
    b.dataset.help = `${name}: a desk, its own view and panels${i === USC ? ': USC\'s windows (the board, the claims, the graph, the mind models), tiled' : i ? `, what tablet ${i - 1} will show` : ', this screen'}; click or Ctrl+Alt+${i + 1} to go there`;
    b.innerHTML = `<canvas width="${TW * 2}" height="${TH * 2}"></canvas><span>${i + 1} ${name}</span>`;
    b.addEventListener('click', () => go(i));
    box.append(b);
    return b;
  });

  // the picture of the screen now, small: the scene's canvases, then the panels as outlines
  function picture() {
    const c = document.createElement('canvas');
    c.width = TW * 2; c.height = TH * 2;
    const g = c.getContext('2d');
    g.fillStyle = '#05070e'; g.fillRect(0, 0, c.width, c.height);
    for (const cv of canvases()) {
      if (!cv || !cv.width || cv.closest('[hidden]') || getComputedStyle(cv).visibility === 'hidden' || getComputedStyle(cv).display === 'none') continue;
      const r = cv.getBoundingClientRect();
      try { g.drawImage(cv, r.left / innerWidth * c.width, r.top / innerHeight * c.height, r.width / innerWidth * c.width, r.height / innerHeight * c.height); } catch { /* tainted */ }
    }
    return c;
  }
  function outlines(g, panels) {
    if (!panels) return;
    g.lineWidth = 1;
    for (const p of Object.values(panels)) {
      if (p.hidden || p.minimized || !p.width) continue;
      const x = p.x / innerWidth * g.canvas.width, y = p.y / innerHeight * g.canvas.height, w = p.width / innerWidth * g.canvas.width, h = p.height / innerHeight * g.canvas.height;
      g.fillStyle = 'rgba(16,7,30,.72)'; g.fillRect(x, y, w, h);
      g.strokeStyle = 'rgba(200,205,215,.9)'; g.strokeRect(x + 0.5, y + 0.5, w - 1, h - 1);
      g.fillStyle = 'rgba(200,205,215,.9)'; g.fillRect(x, y, w, Math.min(3, h));
    }
  }
  function draw(i, live) {
    const g = buttons[i].querySelector('canvas').getContext('2d');
    const d = state.desks[i];
    g.clearRect(0, 0, TW * 2, TH * 2);
    if (live) { g.drawImage(picture(), 0, 0); outlines(g, panelManager.snapshot()); return; }
    g.fillStyle = '#05070e'; g.fillRect(0, 0, TW * 2, TH * 2);
    if (d.thumb) {
      const img = new Image();
      img.onload = () => { g.drawImage(img, 0, 0, TW * 2, TH * 2); outlines(g, d.panels); };
      img.src = d.thumb;
    } else {
      g.fillStyle = 'rgba(200,205,215,.35)'; g.font = '700 18px "Space Mono", monospace'; g.textAlign = 'center'; g.fillText('EMPTY', TW, TH + 6);
      outlines(g, d.panels);
    }
  }
  function keep() {
    const d = state.desks[state.current];
    d.hash = location.hash;
    d.panels = panelManager.snapshot();
    try { d.thumb = picture().toDataURL('image/jpeg', 0.6); } catch { d.thumb = ''; }
  }
  function sync() {
    buttons.forEach((b, i) => { b.classList.toggle('is-here', i === state.current); b.setAttribute('aria-pressed', String(i === state.current)); draw(i, i === state.current); });
  }
  function go(i) {
    if (i === state.current || i < 0 || i >= NAMES.length) return;
    keep();
    const next = state.desks[i];
    const firstUsc = i === USC && !next.panels;
    // a new desk starts as a copy of this one (the USC desk as its own windows): then it is yours to change
    if (!next.hash && !next.panels && i !== USC) { next.hash = location.hash; next.panels = panelManager.snapshot(); next.thumb = state.desks[state.current].thumb; }
    if (state.current === USC) uscDesk?.leave();
    state.current = i;
    write(state);
    if (i === USC && uscDesk) {
      // the Soma Machine's own panels shut on this desk; USC's open
      for (const [id, s] of Object.entries(panelManager.snapshot())) if (!uscDesk.windows.includes(id) && !s.hidden) document.querySelector(`[data-panel-id="${id}"]`)?.setAttribute('hidden', '');
      uscDesk.enter(firstUsc);
      if (!firstUsc) panelManager.restore(next.panels);
      if (!next.hash) next.hash = location.hash;
    } else panelManager.restore(next.panels);
    if (next.hash && next.hash !== location.hash) location.hash = next.hash;
    dispatchEvent(new CustomEvent('soma-desk', { detail: { desk: i, name: NAMES[i] } }));
    sync();
  }
  addEventListener('keydown', e => {
    if (!(e.ctrlKey && e.altKey) || e.metaKey) return;
    const n = Number(e.key);
    if (n >= 1 && n <= NAMES.length) { e.preventDefault(); go(n - 1); }
  });
  // the desk you are on, live; and kept when you leave the page
  setInterval(() => draw(state.current, true), 2000);
  addEventListener('pagehide', () => { keep(); write(state); });
  sync();
  return { element: box, go, get current() { return state.current; }, get desks() { return state.desks.map((d, i) => ({ name: NAMES[i], hash: d.hash, panels: d.panels ? Object.keys(d.panels).length : 0, thumb: Boolean(d.thumb) })); } };
}
