// tiles.js (ISS-143): the PANELS renderer. The layout tree (layout-tree.js) drawn as tiles in one page,
// each a live Soma Machine view in a frame (same origin, so the frames keep in step through the
// screens' channel, as the overview's do), or a placeholder for an outside app. Gutters drag the
// borders; SPLIT on a tile divides it; × closes it; ADD puts a view in the row beneath the main tile.
// The tree is the page's address (?wm=...), so any layout is a link. The same tree opens AS WINDOWS
// (this browser's windows, placed on this screen) or TILE MY DESKTOP (the bridge places real windows,
// Ableton Live too: apps/instrument/mother/wm.py). A leaf `view@device` lives on another device (a tablet that
// joined the relay with ?device=<name>): here it is a placeholder, and the relay carries it there.
import { VIEWS, LAYOUTS, parse, print, tiles, borders, add, remove, resize, viewUrl, tileMessage } from './layout-tree.js';

const STORE = 'usm-wm';
const $ = sel => document.querySelector(sel);
const area = $('#wm-tiles');
const treeInput = $('#wm-tree');
const status = $('#wm-status');
const say = text => { status.textContent = text; };
const relay = () => { try { const r = JSON.parse(localStorage.getItem('soma-relay') || 'null'); return r?.url && r?.token ? r : null; } catch { return null; } };
const sent = new Map(); // tile id -> the message last sent, so a drag does not resend

/** Send a device's tile through the relay (the same relay the screens use). */
async function sendTile(t, { force = false } = {}) {
  const m = tileMessage(t);
  const r = relay();
  if (!m || !r) return null;
  const key = JSON.stringify(m);
  if (!force && sent.get(t.id) === key) return null;
  sent.set(t.id, key);
  try {
    const response = await fetch(`${r.url}/send?token=${encodeURIComponent(r.token)}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: key });
    const body = await response.json();
    return response.ok ? body.delivered : null;
  } catch { sent.delete(t.id); return null; }
}

const bridge = () => { try { return (localStorage.getItem('mother-bridge-url') || 'http://127.0.0.1:8765').replace(/\/$/, ''); } catch { return 'http://127.0.0.1:8765'; } };

function initialTree() {
  const q = new URLSearchParams(location.search);
  const named = LAYOUTS[q.get('layout')]?.tree;
  for (const text of [q.get('wm'), named, localStorage.getItem(STORE), LAYOUTS.desk4k.tree]) {
    if (!text) continue;
    try { return parse(text); } catch { /* the next */ }
  }
  return parse(LAYOUTS.desk4k.tree);
}

let tree = initialTree();
const frames = new Map(); // tile id -> element, kept across layouts so a moved tile never reloads
let nextLoad = 0;

function save() {
  const text = tree ? print(tree) : '';
  treeInput.value = text;
  treeInput.removeAttribute('aria-invalid');
  const url = new URL(location.href);
  url.searchParams.delete('layout');
  if (text) url.searchParams.set('wm', text); else url.searchParams.delete('wm');
  history.replaceState(null, '', url);
  try { localStorage.setItem(STORE, text); } catch { /* private mode */ }
  const named = Object.entries(LAYOUTS).find(([, l]) => print(parse(l.tree)) === text);
  $('#wm-layout').value = named ? named[0] : '';
}

function tileElement(t) {
  const v = VIEWS[t.view];
  const el = document.createElement('section');
  el.className = 'wm-tile';
  el.dataset.tile = t.id;
  el.innerHTML = `<div class="wm-tile__frame"><div class="wm-tile__head"><span></span>
    <button type="button" data-act="split" title="Split this tile: the VIEW chosen above goes here">SPLIT</button>
    <button type="button" data-act="close" title="Close this tile">×</button></div></div>`;
  el.querySelector('span').textContent = `${v?.title ?? t.view.toUpperCase()} · ${t.id}`;
  const frame = el.querySelector('.wm-tile__frame');
  const url = t.device ? null : viewUrl(location.href, t);
  if (t.device) {
    const away = document.createElement('div');
    away.className = 'wm-tile__app wm-tile__away';
    away.innerHTML = `<strong></strong><p></p><button type="button" data-act="send">SEND AGAIN</button>`;
    away.querySelector('strong').textContent = `${v?.title ?? t.view.toUpperCase()} on ${t.device.toUpperCase()}`;
    away.querySelector('p').textContent = relay()
      ? `Sent through the relay to the device that joined as ${t.device} (open the Soma Machine there with ?device=${t.device}).`
      : `No relay yet: set one in the Engine Room (python apps/instrument/mother/relay.py --lan), then open the Soma Machine on the device with ?device=${t.device}.`;
    frame.append(away);
  } else if (url) {
    const iframe = document.createElement('iframe');
    iframe.title = v.title;
    iframe.allow = 'fullscreen; autoplay; midi';
    // one machine at a time: several starting at once stutter (the overview's lesson)
    const delay = Math.max(0, nextLoad - Date.now());
    nextLoad = Date.now() + delay + 1200;
    setTimeout(() => { iframe.src = url; }, delay);
    frame.append(iframe);
  } else {
    const app = document.createElement('div');
    app.className = 'wm-tile__app';
    app.innerHTML = v
      ? `<strong></strong><p>An outside app. In the page it keeps its place; TILE MY DESKTOP (the bridge) opens it and puts its window here.</p>`
      : `<strong></strong><p>Not a view this machine knows. The views: ${Object.keys(VIEWS).join(', ')}.</p>`;
    app.querySelector('strong').textContent = v?.title ?? t.view;
    frame.append(app);
  }
  return el;
}

function render() {
  const ts = tree ? tiles(tree) : [];
  const ids = new Set(ts.map(t => t.id));
  for (const [id, el] of frames) if (!ids.has(id)) { el.remove(); frames.delete(id); }
  for (const t of ts) {
    let el = frames.get(t.id);
    const where = `${t.view}{${t.inside ?? ''}}@${t.device ?? ''}`;
    if (el && el.dataset.view !== where) { el.remove(); el = null; }
    if (!el) { el = tileElement(t); el.dataset.view = where; frames.set(t.id, el); area.append(el); }
    if (t.device) sendTile(t).then(n => { if (n != null) say(`${t.id} sent to ${t.device} (${n} listening).`); });
    el.dataset.path = t.path.join('.');
    Object.assign(el.style, { left: `${t.x * 100}%`, top: `${t.y * 100}%`, width: `${t.w * 100}%`, height: `${t.h * 100}%` });
  }
  // gutters are kept while their number holds (a drag re-renders on every move, and the gutter being
  // dragged holds the pointer, so it must not be replaced)
  const bs = tree ? borders(tree) : [];
  let gutters = [...area.querySelectorAll('.wm-gutter')];
  if (gutters.length !== bs.length) {
    gutters.forEach(g => g.remove());
    gutters = bs.map(() => {
      const g = document.createElement('div');
      g.addEventListener('pointerdown', e => drag(e, g, g.border));
      area.append(g);
      return g;
    });
  }
  bs.forEach((b, k) => {
    const g = gutters[k];
    g.border = b;
    g.className = `wm-gutter wm-gutter--${b.split}${g.classList.contains('is-dragging') ? ' is-dragging' : ''}`;
    g.removeAttribute('style');
    Object.assign(g.style, b.split === 'h'
      ? { left: `${b.at * 100}%`, top: `${b.box.y * 100}%`, height: `${b.box.h * 100}%` }
      : { top: `${b.at * 100}%`, left: `${b.box.x * 100}%`, width: `${b.box.w * 100}%` });
  });
  if (!ts.length) say('No tiles: ADD a view, or choose a LAYOUT.');
}

function drag(event, gutter, border) {
  event.preventDefault();
  gutter.setPointerCapture(event.pointerId);
  gutter.classList.add('is-dragging');
  document.body.classList.add('wm-dragging');
  const r = area.getBoundingClientRect();
  const span = border.split === 'h' ? border.box.w * r.width : border.box.h * r.height;
  let last = border.split === 'h' ? event.clientX : event.clientY;
  const move = e => {
    const now = border.split === 'h' ? e.clientX : e.clientY;
    tree = resize(tree, border.path, border.index, (now - last) / span);
    last = now;
    render();
  };
  const up = () => {
    gutter.removeEventListener('pointermove', move);
    gutter.classList.remove('is-dragging');
    document.body.classList.remove('wm-dragging');
    save();
  };
  gutter.addEventListener('pointermove', move);
  gutter.addEventListener('pointerup', up, { once: true });
  gutter.addEventListener('lostpointercapture', up, { once: true });
}

function apply(next, note) {
  tree = next;
  save();
  render();
  if (note) say(note);
}

area.addEventListener('click', e => {
  const button = e.target.closest('button[data-act]');
  if (!button) return;
  const el = button.closest('.wm-tile');
  const path = el.dataset.path ? el.dataset.path.split('.').map(Number) : [];
  if (button.dataset.act === 'close') apply(remove(tree, path), `Closed ${el.dataset.tile}.`);
  if (button.dataset.act === 'send') {
    const t = tiles(tree).find(x => x.id === el.dataset.tile);
    sendTile(t, { force: true }).then(n => say(n == null ? 'Not sent: no relay (the Engine Room sets one).' : `${t.id} sent to ${t.device} (${n} listening).`));
  }
  if (button.dataset.act === 'split') {
    const view = $('#wm-view').value;
    apply(add(tree, view, { rule: 'split', target: path, aspect: area.clientWidth / Math.max(1, area.clientHeight) }), `Split ${el.dataset.tile}: ${view}.`);
  }
});

// A tour step may switch the layout (`layout: desk`, ISS-143): the step reaches this page as it reaches every
// screen, through the screens' channel and, from another machine, the relay.
function onScreenMessage(data) {
  if (data?.type !== 'step' || !data.layout) return;
  const l = LAYOUTS[data.layout];
  if (l && (!tree || print(tree) !== print(parse(l.tree)))) apply(parse(l.tree), `The tour: ${l.title}.`);
}
if ('BroadcastChannel' in globalThis) new BroadcastChannel('soma-screens').addEventListener('message', e => onScreenMessage(e.data));
{
  const r = relay();
  if (r && 'EventSource' in globalThis) {
    new EventSource(`${r.url}/events?token=${encodeURIComponent(r.token)}`).addEventListener('message', e => {
      try { onScreenMessage(JSON.parse(e.data)); } catch { /* not ours */ }
    });
  }
}

$('#wm-add').addEventListener('click', () => {
  const view = $('#wm-view').value;
  apply(tree ? add(tree, view) : parse(view), `Added ${view}.`);
});

$('#wm-layout').addEventListener('change', e => {
  const l = LAYOUTS[e.target.value];
  if (l) apply(parse(l.tree), l.title);
});

treeInput.addEventListener('change', () => {
  try { apply(parse(treeInput.value), 'The tree applied.'); } catch (error) {
    treeInput.setAttribute('aria-invalid', 'true');
    say(error.message);
  }
});

// The screen this page is on, in CSS pixels (Chrome's Window Management API when allowed).
async function screenBox() {
  try {
    const details = await globalThis.getScreenDetails?.();
    const s = details?.currentScreen;
    if (s) return { x: s.availLeft, y: s.availTop, w: s.availWidth, h: s.availHeight };
  } catch { /* not allowed */ }
  return { x: screen.availLeft ?? 0, y: screen.availTop ?? 0, w: screen.availWidth, h: screen.availHeight };
}

$('#wm-windows').addEventListener('click', async () => {
  if (!tree) return;
  const box = await screenBox();
  let opened = 0;
  const apps = [];
  for (const t of tiles(tree, box)) {
    if (t.device) continue; // the relay carries it to its device
    const url = viewUrl(location.href, t);
    if (!url) { apps.push(VIEWS[t.view]?.title ?? t.view); continue; }
    const w = window.open(url, `usm-tile-${t.id}`,
      `popup,left=${Math.round(t.x)},top=${Math.round(t.y)},width=${Math.round(t.w)},height=${Math.round(t.h)}`);
    if (w) opened++;
  }
  say(`${opened} windows opened${apps.length ? `; ${apps.join(', ')}: an outside app, TILE MY DESKTOP places it` : ''}.`);
});

$('#wm-desktop').addEventListener('click', async () => {
  if (!tree) return;
  const dpr = devicePixelRatio || 1;
  const body = {
    // the monitor this page is on: the bridge takes the one nearest this point (physical pixels)
    point: { x: Math.round((screenX + outerWidth / 2) * dpr), y: Math.round((screenY + outerHeight / 2) * dpr) },
    tree: print(tree), // i3 on Linux tiles the tree itself (mother/wm_linux.py)
    tiles: tiles(tree).filter(t => !t.device).map(t => ({ id: t.id, view: t.view, x: t.x, y: t.y, w: t.w, h: t.h,
      url: viewUrl(location.href, t), app: VIEWS[t.view]?.app ?? null, inside: t.inside ?? null })),
  };
  say('The bridge is placing the windows…');
  try {
    const r = await fetch(`${bridge()}/wm`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(body) });
    const j = await r.json();
    say(j.error ? `Bridge: ${j.error}` : `Placed ${j.placed?.length ?? 0} of ${body.tiles.length}${j.missing?.length ? `; not found: ${j.missing.join(', ')}` : ''}.`);
  } catch {
    say('No bridge: start MOTHER\'s bridge (apps/instrument/mother: .\\run_bridge.ps1), or use AS WINDOWS.');
  }
});

for (const [id, l] of [['', { title: '(your own)' }], ...Object.entries(LAYOUTS)]) {
  $('#wm-layout').append(new Option(l.title, id));
}
for (const [id, v] of Object.entries(VIEWS)) $('#wm-view').append(new Option(v.title, id));
$('#wm-view').value = 'thought';
save();
render();
