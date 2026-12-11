import { parse, tiles } from './layout-tree.js';

const STORAGE_KEY = 'soma-machine-panel-layout-v1';
const MIN_SIZE = { width: 220, height: 120 };

function readLayout() {
  try {
    return JSON.parse(localStorage.getItem(STORAGE_KEY) ?? '{}') ?? {};
  } catch {
    return {};
  }
}

function writeLayout(layout) {
  try {
    localStorage.setItem(STORAGE_KEY, JSON.stringify(layout));
  } catch {
    // localStorage can be disabled in capture or privacy modes.
  }
}

function clamp(value, min, max) {
  return Math.max(min, Math.min(max, value));
}

function isTypingTarget(target) {
  return target?.closest?.('input, textarea, select, [contenteditable="true"]');
}

function hashWithClean(clean) {
  const params = new URLSearchParams(location.hash.slice(1));
  if (clean) params.set('ui', 'clean');
  else params.delete('ui');
  return `#${params.toString()}`;
}

// The dock's place (ISS-127, "the HUD's other blocks: the left rail"; SpaceEngine's and Pilot2ATC v2's): BOTTOM, as
// before, the minimised panels along the bottom; RAIL, every panel a button down the left edge, lit while open, a
// click opening or minimising it, the panels kept clear of it. A display option: what a level shows never changes.
export const DOCK_CHOICES = [
  { id: 'bottom', label: 'BOTTOM (THE MINIMISED)' },
  { id: 'rail', label: 'RAIL (LEFT, EVERY PANEL)' },
];
const RAIL_WIDTH = 40;

// A panel's buttons (the author, 3 Dec: "on the panel control, min, X, sometimes max, and now a pop out, move to a new
// window ... in multi-window mode we only need one T-elevator, likely in its own window"): _ MIN to the bar, ▢ MAX over
// the place (a double-click on the title too), ⇗ POP OUT into its own window, × CLOSE. A popped-out panel is the app
// with `?solo=<ids>`: only those panels, filling the window, in step through the windows' channel (screens.js); while
// it is open (a heartbeat), every other window leaves those panels out, so there is one of each. `popGroups` pops
// panels out together (the two lifts: one LIFT window).
const SOLO = (new URLSearchParams(location.search).get('solo') ?? '').split(',').filter(id => /^[\w:-]{1,40}$/.test(id));
export const soloWindow = SOLO.length > 0;

export function createPanelManager({ clean = false, onCleanChange = () => {}, popGroups = {} } = {}) {
  const panels = new Map();
  const layout = readLayout();
  let topZ = 80;
  let cleanMode = Boolean(clean);
  let dockMode = 'bottom';

  const dock = document.createElement('nav');
  dock.className = 'wm-dock';
  dock.setAttribute('aria-label', 'Panel dock');
  document.body.append(dock);

  const hint = document.createElement('div');
  hint.className = 'wm-clean-hint';
  hint.textContent = 'H: show panels / L: labels';
  document.body.append(hint);

  const reset = document.createElement('button');
  reset.type = 'button';
  reset.className = 'wm-dock__reset';
  reset.textContent = 'RESET LAYOUT';
  reset.addEventListener('click', () => resetLayout());
  dock.append(reset);

  // THE BAR (ISS-150; the author, 1 Dec: "bottom of screen ... this is a taskbar ... make sure minimised panels are
  // different to other icons ... another widget would be context help: move the mouse over, you get the help"): the dock
  // along the whole bottom edge, as awesomeWM's wibar: the system buttons, then the minimised panels as window chips,
  // then the help for whatever the mouse is over. The panels keep clear of it.
  const BAR = 30;
  const help = document.createElement('output');
  help.className = 'wm-dock__help';
  const HELP_IDLE = 'move the mouse over anything: its help here';
  help.textContent = HELP_IDLE;
  dock.append(help);
  let helpFor = null;
  document.addEventListener('mouseover', event => {
    const el = event.target.closest?.('[data-help], [title], [aria-label]');
    if (el === helpFor) return;
    helpFor = el;
    const text = el ? (el.dataset.help || el.getAttribute('title') || el.getAttribute('aria-label') || '').trim() : '';
    const name = el?.matches('button, a, label, summary') ? el.textContent.replace(/^[^\p{L}\p{N}]+/u, '').trim().replace(/\s+/g, ' ') : '';
    help.textContent = text ? (name && name.length < 32 && !text.toUpperCase().startsWith(name.toUpperCase()) ? `${name}: ${text}` : text) : HELP_IDLE;
  }, true);
  const barOn = () => dockMode === 'bottom' && !cleanMode;
  // a panel whose bottom is under the bar moves up above it, and one whose top is under the top bar moves down below it
  // (the author, 2 Dec: "the MOTHER panel pops up at top, it is stuck under the top bar"); not saved: the reader's own
  // placing stays as it was
  function topLimit() {
    const tb = document.querySelector('.levels-bar');
    if (!tb || getComputedStyle(tb).display === 'none') return 0;
    return Math.round(tb.getBoundingClientRect().bottom);
  }
  function keepAboveBar(entry) {
    if (!barOn() || !isOpen(entry) || entry.element.classList.contains('wm-docked')) return;   // a tile is the layout's
    const el = entry.element, r = el.getBoundingClientRect(), limit = innerHeight - BAR, top = topLimit();
    if (!r.height) return;
    let y = r.top;
    if (r.bottom > limit + 1 && r.height < limit - top) y = limit - r.height;
    if (y < top - 1 && r.height < limit - top) y = top;
    if (Math.abs(y - r.top) < 1) return;
    el.style.left = `${Math.round(r.left)}px`;
    el.style.top = `${Math.round(y)}px`;
    el.style.right = 'auto';
    el.style.bottom = 'auto';
    el.style.transform = 'none';
  }
  const keepAllAboveBar = () => { for (const entry of panels.values()) keepAboveBar(entry); };
  addEventListener('resize', () => requestAnimationFrame(keepAllAboveBar));
  // a system button for the bar, after RESET LAYOUT (MOTHER's command line, main.js)
  function addSystem(button) {
    button.classList.add('wm-dock__system');
    const systems = dock.querySelectorAll('.wm-dock__system');
    (systems.length ? systems[systems.length - 1] : reset).after(button);
  }

  function save(id) {
    const entry = panels.get(id);
    if (!entry) return;
    const rect = entry.element.getBoundingClientRect();
    layout[id] = {
      x: Math.round(rect.left),
      y: Math.round(rect.top),
      width: Math.round(rect.width),
      height: Math.round(rect.height),
      minimized: entry.element.classList.contains('wm-minimized'),
      z: Number(entry.element.style.zIndex || 0),
    };
    writeLayout(layout);
  }

  function clampPanel(element) {
    const rect = element.getBoundingClientRect();
    if (!rect.width || !rect.height) return;
    const minX = dockMode === 'rail' && !element.classList.contains('wm-docked') ? RAIL_WIDTH : 0;
    const x = clamp(rect.left, minX, Math.max(minX, innerWidth - rect.width));
    const y = clamp(rect.top, 0, Math.max(0, innerHeight - rect.height));
    element.style.left = `${Math.round(x)}px`;
    element.style.top = `${Math.round(y)}px`;
    element.style.right = 'auto';
    element.style.bottom = 'auto';
    element.style.transform = 'none';
  }

  function bringToFront(id) {
    const entry = panels.get(id);
    if (!entry) return;
    for (const panel of panels.values()) panel.element.classList.toggle('wm-front', panel.id === id);
    topZ += 1;
    entry.element.style.zIndex = String(topZ);
    save(id);
  }

  function dispatchResize(entry) {
    const detail = { id: entry.id, element: entry.element, panel: entry.element };
    entry.element.dispatchEvent(new CustomEvent('panel-resize', { bubbles: true, detail }));
    dispatchEvent(new CustomEvent('panel-resize', { detail }));
  }

  const isOpen = entry => !entry.element.hidden && !entry.element.classList.contains('wm-minimized');

  /** A panel's dock button: on the bottom dock while minimised; on the rail whenever the panel is in use, lit if open. */
  function syncButton(entry) {
    const minimised = entry.element.classList.contains('wm-minimized');
    const docked = entry.element.classList.contains('wm-docked');
    entry.dockButton.hidden = dockMode === 'rail' ? docked || (entry.element.hidden && !minimised) : !minimised;
    entry.dockButton.setAttribute('aria-pressed', String(dockMode === 'rail' && isOpen(entry)));
  }

  function setMinimized(id, minimized) {
    const entry = panels.get(id);
    if (!entry) return;
    entry.element.classList.toggle('wm-minimized', minimized);
    syncButton(entry);
    save(id);
    dispatchResize(entry);
    if (!minimized) requestAnimationFrame(() => keepAboveBar(entry));
  }

  function addTitleBar(entry, title, closeable) {
    if (entry.element.querySelector(':scope > .wm-titlebar')) return;
    const closes = Boolean(entry.onClose);
    const bar = document.createElement('div');
    bar.className = 'wm-titlebar';
    bar.innerHTML = `
      <span class="wm-titlebar__grip" aria-hidden="true"></span>
      <strong class="wm-titlebar__title"></strong>
      <button class="wm-titlebar__button wm-titlebar__button--help" type="button" aria-label="Help for this panel" data-help="?: this panel's help: its controls numbered, what each does, what to read (help.js)">?</button>
      <button class="wm-titlebar__button wm-titlebar__button--min" type="button" aria-label="Minimise panel" data-help="MIN: down to the bar">_</button>
      <button class="wm-titlebar__button wm-titlebar__button--max" type="button" aria-label="Maximise panel" data-help="MAX: over the whole place, again to restore (or double-click the title)">▢</button>
      <button class="wm-titlebar__button wm-titlebar__button--pop" type="button" aria-label="Pop out into its own window" data-help="POP OUT: into its own window, kept in step; the other windows leave it out while it is open">⇗</button>
      ${closeable ? `<button class="wm-titlebar__button wm-titlebar__button--dock" type="button" aria-label="Close panel" data-help="${closes ? 'CLOSE' : 'CLOSE: kept on the bar, to bring back'}">×</button>` : ''}
    `;
    bar.querySelector('.wm-titlebar__title').textContent = title;
    entry.element.prepend(bar);
    bar.querySelector('.wm-titlebar__button--min')?.addEventListener('click', event => {
      event.stopPropagation();
      setMinimized(entry.id, true);
    });
    bar.querySelector('.wm-titlebar__button--dock')?.addEventListener('click', event => {
      event.stopPropagation();
      if (closes) entry.onClose(); else setMinimized(entry.id, true);
    });
    // HELP (ISS-168): the panel says it wants its help; help.js draws it
    bar.querySelector('.wm-titlebar__button--help').addEventListener('click', event => {
      event.stopPropagation();
      document.dispatchEvent(new CustomEvent('wm-help', { detail: { id: entry.id, element: entry.element, title } }));
    });
    bar.querySelector('.wm-titlebar__button--max').addEventListener('click', event => { event.stopPropagation(); toggleMax(entry); });
    bar.querySelector('.wm-titlebar__button--pop').addEventListener('click', event => { event.stopPropagation(); popOut(entry); });
    bar.addEventListener('dblclick', event => { if (!event.target.closest('button')) toggleMax(entry); });

    let drag = null;
    bar.addEventListener('pointerdown', event => {
      if (event.target.closest('button')) return;
      event.preventDefault();
      bringToFront(entry.id);
      const rect = entry.element.getBoundingClientRect();
      drag = { pointerId: event.pointerId, startX: event.clientX, startY: event.clientY, left: rect.left, top: rect.top, width: rect.width, height: rect.height };
      bar.setPointerCapture(event.pointerId);
    });
    bar.addEventListener('pointermove', event => {
      if (!drag || drag.pointerId !== event.pointerId) return;
      const left = clamp(drag.left + event.clientX - drag.startX, 0, Math.max(0, innerWidth - drag.width));
      const top = clamp(drag.top + event.clientY - drag.startY, 0, Math.max(0, innerHeight - drag.height));
      Object.assign(entry.element.style, { left: `${Math.round(left)}px`, top: `${Math.round(top)}px`, right: 'auto', bottom: 'auto', transform: 'none' });
    });
    const stopDrag = event => {
      if (!drag || drag.pointerId !== event.pointerId) return;
      drag = null;
      save(entry.id);
    };
    bar.addEventListener('pointerup', stopDrag);
    bar.addEventListener('pointercancel', stopDrag);
  }

  function addResizeHandle(entry) {
    if (entry.element.querySelector(':scope > .wm-resize')) return;
    const handle = document.createElement('div');
    handle.className = 'wm-resize';
    handle.setAttribute('aria-hidden', 'true');
    entry.element.append(handle);
    let resize = null;
    handle.addEventListener('pointerdown', event => {
      event.preventDefault();
      bringToFront(entry.id);
      const rect = entry.element.getBoundingClientRect();
      resize = { pointerId: event.pointerId, startX: event.clientX, startY: event.clientY, width: rect.width, height: rect.height };
      handle.setPointerCapture(event.pointerId);
    });
    handle.addEventListener('pointermove', event => {
      if (!resize || resize.pointerId !== event.pointerId) return;
      const width = Math.max(entry.minWidth, resize.width + event.clientX - resize.startX);
      const height = Math.max(entry.minHeight, resize.height + event.clientY - resize.startY);
      entry.element.style.width = `${Math.round(Math.min(width, innerWidth - 8))}px`;
      entry.element.style.height = `${Math.round(Math.min(height, innerHeight - 8))}px`;
      dispatchResize(entry);
    });
    const stopResize = event => {
      if (!resize || resize.pointerId !== event.pointerId) return;
      resize = null;
      clampPanel(entry.element);
      save(entry.id);
      dispatchResize(entry);
    };
    handle.addEventListener('pointerup', stopResize);
    handle.addEventListener('pointercancel', stopResize);
  }

  function applySaved(entry) {
    const saved = layout[entry.id];
    if (!saved) return;
    if (Number.isFinite(saved.width)) entry.element.style.width = `${Math.max(entry.minWidth, saved.width)}px`;
    if (Number.isFinite(saved.height)) entry.element.style.height = `${Math.max(entry.minHeight, saved.height)}px`;
    if (Number.isFinite(saved.x)) entry.element.style.left = `${saved.x}px`;
    if (Number.isFinite(saved.y)) entry.element.style.top = `${saved.y}px`;
    if (Number.isFinite(saved.x) || Number.isFinite(saved.y)) {
      entry.element.style.right = 'auto';
      entry.element.style.bottom = 'auto';
      entry.element.style.transform = 'none';
    }
    if (Number.isFinite(saved.z)) {
      topZ = Math.max(topZ, saved.z);
      entry.element.style.zIndex = String(saved.z);
    }
    setMinimized(entry.id, Boolean(saved.minimized));
    requestAnimationFrame(() => clampPanel(entry.element));
  }

  function registerPanel(element, options) {
    if (!element || panels.has(options.id)) return null;
    const entry = {
      id: options.id,
      element,
      minWidth: options.minWidth ?? MIN_SIZE.width,
      minHeight: options.minHeight ?? MIN_SIZE.height,
      dockButton: document.createElement('button'),
      onClose: options.onClose ?? null,
      onPopOut: options.onPopOut ?? null,
    };
    panels.set(entry.id, entry);
    element.dataset.panelId = entry.id;
    element.classList.add('wm-panel');
    element.addEventListener('pointerdown', () => bringToFront(entry.id));
    new MutationObserver(() => {
      if (!element.hidden && !element.classList.contains('wm-minimized')) { bringToFront(entry.id); requestAnimationFrame(() => keepAboveBar(entry)); }
      syncButton(entry);
    }).observe(element, { attributes: true, attributeFilter: ['hidden'] });
    // a panel that grows after it is placed (its content loading) is lifted above the bar too
    if ('ResizeObserver' in globalThis) new ResizeObserver(() => keepAboveBar(entry)).observe(element);
    addTitleBar(entry, options.title, options.closeable !== false);
    if (options.resizable !== false) addResizeHandle(entry);
    entry.dockButton.type = 'button';
    // a window chip, not a button like the others: ⧉ and a dashed outline (ui-own: the look's button style passes it by)
    entry.dockButton.className = 'wm-dock__button ui-own';
    entry.dockButton.textContent = `⧉ ${options.dockLabel ?? options.title}`;
    entry.dockButton.dataset.help = `${options.title ?? options.dockLabel}: a minimised panel; click to bring it back`;
    entry.dockButton.hidden = true;
    entry.dockButton.addEventListener('click', () => {
      if (dockMode === 'rail' && isOpen(entry)) return setMinimized(entry.id, true);
      setMinimized(entry.id, false);
      bringToFront(entry.id);
      if (element.hidden) element.hidden = false;
    });
    dock.append(entry.dockButton);
    applySaved(entry);
    syncButton(entry);
    if (SOLO.includes(entry.id)) { element.classList.add('wm-solo'); element.classList.remove('wm-minimized'); element.hidden = false; }
    element.classList.toggle('wm-elsewhere', elsewhere.has(entry.id));
    if (dockMode === 'rail') requestAnimationFrame(() => clampPanel(element));
    else setTimeout(() => keepAboveBar(entry), 600);
    return entry;
  }

  // MAX: between the top bar and the bar, the whole width; again (or a double-click) back where it was
  function toggleMax(entry) {
    const el = entry.element;
    if (el.classList.contains('wm-max')) {
      el.classList.remove('wm-max');
      Object.assign(el.style, entry.beforeMax ?? {});
      entry.beforeMax = null;
    } else {
      entry.beforeMax = Object.fromEntries(['left', 'top', 'right', 'bottom', 'width', 'height', 'transform'].map(k => [k, el.style[k]]));
      const top = Math.round(Math.max(0, ...[...document.querySelectorAll('.levels-bar, .explorer__bar')]
        .filter(b => b.offsetParent).map(b => b.getBoundingClientRect().bottom))) + 6;
      const bottom = Math.round(dock.offsetParent ? dock.getBoundingClientRect().top : innerHeight) - 6;
      Object.assign(el.style, { left: '6px', top: `${top}px`, width: `${innerWidth - 12}px`, height: `${Math.max(160, bottom - top)}px`, right: 'auto', bottom: 'auto', transform: 'none' });
      el.classList.add('wm-max');
    }
    bringToFront(entry.id);
    dispatchResize(entry);
  }

  // POP OUT: the page windows open their page (onPopOut); a panel opens the app with only it (and its group)
  function popOut(entry) {
    if (entry.onPopOut) { entry.onPopOut(); return; }
    const ids = popGroups[entry.id] ?? [entry.id];
    const url = new URL('./index.html', location.href);
    url.searchParams.set('solo', ids.join(','));
    url.hash = location.hash;
    const w = window.open(url.toString(), `soma-solo-${ids.join('-')}`, `popup,width=${Math.min(screen.availWidth, 440 * ids.length)},height=${Math.min(screen.availHeight, 820)}`);
    if (!w) return;
    for (const id of ids) { elsewhere.set(id, performance.now()); panels.get(id)?.element.classList.add('wm-elsewhere'); }
  }
  const channel = 'BroadcastChannel' in globalThis ? new BroadcastChannel('soma-panels') : null;
  const elsewhere = new Map();
  if (soloWindow) {
    document.body.classList.add('wm-solo-window');
    const beat = () => channel?.postMessage({ type: 'out', ids: SOLO });
    beat();
    setInterval(beat, 1500);
    addEventListener('pagehide', () => channel?.postMessage({ type: 'home', ids: SOLO }));
  } else {
    channel?.addEventListener('message', ({ data }) => {
      if (!Array.isArray(data?.ids)) return;
      for (const id of data.ids) {
        if (data.type === 'out') elsewhere.set(id, performance.now()); else elsewhere.delete(id);
        panels.get(id)?.element.classList.toggle('wm-elsewhere', data.type === 'out');
      }
    });
    // a pop-out closed without a word (the browser killed it): its panels come home after a few silent seconds
    setInterval(() => {
      for (const [id, t] of elsewhere) if (performance.now() - t > 5000) { elsewhere.delete(id); panels.get(id)?.element.classList.remove('wm-elsewhere'); }
    }, 1000);
  }

  /** Show a panel (open, not minimised, in front). */
  function show(id) {
    const entry = panels.get(id);
    if (!entry) return;
    entry.element.hidden = false;
    setMinimized(id, false);
    bringToFront(id);
  }
  /** Take a panel away for good (a page window closed): its element and its chip. */
  function remove(id) {
    const entry = panels.get(id);
    if (!entry) return;
    panels.delete(id);
    entry.dockButton.remove();
    entry.element.remove();
  }

  function resetLayout() {
    for (const entry of panels.values()) {
      delete layout[entry.id];
      entry.element.classList.remove('wm-minimized');
      entry.element.classList.remove('wm-front');
      for (const prop of ['left', 'top', 'right', 'bottom', 'width', 'height', 'transform', 'zIndex']) entry.element.style[prop] = '';
      syncButton(entry);
      dispatchResize(entry);
    }
    writeLayout(layout);
    if (dockMode === 'rail') requestAnimationFrame(() => { for (const entry of panels.values()) clampPanel(entry.element); });
    else requestAnimationFrame(keepAllAboveBar);
  }

  function setCleanMode(on, { writeHash = true } = {}) {
    cleanMode = Boolean(on);
    document.body.classList.toggle('ui-clean', cleanMode);
    if (writeHash) {
      const nextHash = hashWithClean(cleanMode);
      if (location.hash !== nextHash) history.replaceState(null, '', nextHash);
      onCleanChange(cleanMode);
    }
    dispatchEvent(new CustomEvent('clean-mode-change', { detail: { clean: cleanMode } }));
  }

  document.addEventListener('keydown', event => {
    if (event.defaultPrevented) return;
    if (event.key === 'Escape' && cleanMode) {
      event.preventDefault();
      setCleanMode(false);
    } else if (event.key.toLowerCase() === 'h' && !isTypingTarget(event.target)) {
      event.preventDefault();
      setCleanMode(!cleanMode);
    }
  });

  addEventListener('resize', () => {
    for (const entry of panels.values()) clampPanel(entry.element);
  });

  setCleanMode(cleanMode, { writeHash: false });

  function visiblePanelRects() {
    if (cleanMode) return [];
    return [...panels.values()]
      .filter(entry => !entry.element.hidden && !entry.element.classList.contains('wm-minimized'))
      .map(entry => entry.element.getBoundingClientRect())
      .filter(rect => rect.width > 0 && rect.height > 0)
      .map(rect => ({ left: rect.left, top: rect.top, right: rect.right, bottom: rect.bottom, width: rect.width, height: rect.height }));
  }

  // Tiling inside the window (ISS-143): `?inside=h(field*2,v(controls,sherlock))`, the layout language, its leaves
  // this window's panel ids; a leaf that is not a panel (`field`) is left clear, so the canvas shows there. Docked
  // panels fill their tiles and follow the window's size; the rest float as before.
  let docked = null;
  function layoutDocked() {
    if (!docked) return;
    // the tiles fill the window above the bottom bar when it shows (they were laid to the full height and the bar's
    // rule then pushed the lowest up over its neighbour, 30 px: check:tiles, known since 3 Dec)
    for (const t of tiles(docked, { x: 0, y: 0, w: innerWidth, h: innerHeight - (barOn() ? BAR : 0) })) {
      const entry = panels.get(t.id);
      if (!entry) continue;
      const el = entry.element;
      el.hidden = false;
      el.classList.remove('wm-minimized');
      el.classList.add('wm-docked');
      syncButton(entry);
      Object.assign(el.style, { left: `${Math.round(t.x)}px`, top: `${Math.round(t.y)}px`, width: `${Math.round(t.w)}px`,
        height: `${Math.round(t.h)}px`, right: 'auto', bottom: 'auto', transform: 'none' });
      dispatchResize(entry);
    }
  }
  function dockInside(text) {
    docked = parse(text);
    layoutDocked();
    const ids = tiles(docked).map(t => t.id);
    return { docked: ids.filter(id => panels.has(id)), clear: ids.filter(id => !panels.has(id)) };
  }
  addEventListener('resize', () => layoutDocked());

  function setDockMode(mode) {
    dockMode = DOCK_CHOICES.some(choice => choice.id === mode) ? mode : 'bottom';
    dock.classList.toggle('wm-dock--rail', dockMode === 'rail');
    document.body.classList.toggle('wm-rail', dockMode === 'rail');
    for (const entry of panels.values()) {
      syncButton(entry);
      clampPanel(entry.element);
    }
  }

  /** Minimise an open panel (or restore one), for this page only: true when it changed. For layout rules that clear
      the view (compare mode). */
  function minimise(id, on) {
    const entry = panels.get(id);
    if (!entry || (on && !isOpen(entry)) || (!on && !entry.element.classList.contains('wm-minimized'))) return false;
    // not saved: a layout rule's minimising lasts while the rule holds, the reader's own layout stays as it was
    entry.element.classList.toggle('wm-minimized', on);
    syncButton(entry);
    dispatchResize(entry);
    return true;
  }

  // a desk's arrangement (pager.js): where each panel is, and whether it is open, minimised or shut
  function snapshot() {
    const out = {};
    for (const entry of panels.values()) {
      const el = entry.element, r = el.getBoundingClientRect();
      out[entry.id] = { x: Math.round(r.left), y: Math.round(r.top), width: Math.round(r.width), height: Math.round(r.height),
        minimized: el.classList.contains('wm-minimized'), hidden: el.hidden, z: Number(el.style.zIndex || 0) };
    }
    return out;
  }
  function restore(snap) {
    if (!snap) return;
    for (const entry of panels.values()) {
      const s = snap[entry.id];
      if (!s) continue;
      const el = entry.element;
      el.hidden = Boolean(s.hidden);
      if (!s.hidden && s.width > 0) {
        el.style.left = `${s.x}px`; el.style.top = `${s.y}px`; el.style.width = `${Math.max(entry.minWidth, s.width)}px`; el.style.height = `${Math.max(entry.minHeight, s.height)}px`;
        el.style.right = 'auto'; el.style.bottom = 'auto'; el.style.transform = 'none';
        if (s.z) el.style.zIndex = String(s.z);
      }
      setMinimized(entry.id, Boolean(s.minimized));
    }
  }
  return { ids: () => [...panels.keys()], registerPanel, show, remove, toggleMax, popOut, setCleanMode, resetLayout, visiblePanelRects, dockInside, setDockMode, minimise, addSystem, snapshot, restore, isClean: () => cleanMode };
}
