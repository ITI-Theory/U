// layout-mode.js (ISS-132, the author: "when i open it on a phone ... do we check and change stuff?"; ISS-143). The
// machine's form factor as a setting (LAYOUT): AUTO (from the screen and the pointer), DESKTOP, TABLET or PHONE.
// DESKTOP and TABLET are the machine as it was. PHONE shows one thing at a time: the 3D view fills the screen, the
// top bar folds into MENU, and a tab bar along the bottom brings up one sheet (the stop's card, its controls, the
// levels, where you are, or any open panel), the others put away; every target at least 44 px.

export const LAYOUT_CHOICES = [
  { id: 'auto', label: 'AUTO (THIS SCREEN)' },
  { id: 'desktop', label: 'DESKTOP' },
  { id: 'tablet', label: 'TABLET' },
  { id: 'phone', label: 'PHONE: ONE THING AT A TIME' },
];

/** The form factor for a screen: a phone is narrow (its short side under 600 px, or under 700 px wide); a tablet
 *  is touch and under 1300 px wide; anything else a desktop. Pure, for the check. */
export function detectLayout({ width, height, coarse }) {
  if (Math.min(width, height) < 600 || width < 700) return 'phone';
  if (coarse && width < 1300) return 'tablet';
  return 'desktop';
}

/** The sheets a phone can bring up, besides the open panels (each `.wm-panel`, by its title). */
export const SHEETS = [
  { id: 'card', label: 'CARD', selector: '.explorer__card' },
  { id: 'deck', label: 'DO', selector: '.explorer__deck' },
  { id: 'levels', label: 'LEVELS', selector: '.explorer__zoom' },
  { id: 'where', label: 'WHERE', selector: '.whereami' },
];

export function createLayoutMode() {
  const tabs = document.createElement('nav');
  tabs.className = 'phone-tabs';
  tabs.setAttribute('aria-label', 'One thing at a time');
  tabs.hidden = true;
  document.body.append(tabs);
  let choice = 'auto';
  let active = 'card';
  let scan = 0;

  const resolved = () => choice === 'auto'
    ? detectLayout({ width: innerWidth, height: innerHeight, coarse: matchMedia('(pointer: coarse)').matches })
    : choice;

  // what can be brought up now: the fixed sheets that are on the page and the panels that are open
  function candidates() {
    const out = [];
    for (const s of SHEETS) {
      const els = [...document.querySelectorAll(s.selector)];
      els.forEach(el => { el.dataset.phoneSheet = s.id; });
      if (els.some(el => !el.closest('[hidden]'))) out.push({ id: s.id, label: s.label });
    }
    for (const el of document.querySelectorAll('.wm-panel[data-panel-id]')) {
      if (el.hidden || el.classList.contains('wm-minimized')) continue;
      const id = `wm-${el.dataset.panelId}`;
      el.dataset.phoneSheet = id;
      const title = el.querySelector('.wm-titlebar__title')?.textContent?.trim() || el.dataset.panelId;
      out.push({ id, label: title.replace(/^\[T\]-/, '').slice(0, 12).toUpperCase() });
    }
    return out;
  }

  function show(id) {
    active = id;
    document.body.dataset.phoneTab = id;
    for (const el of document.querySelectorAll('[data-phone-sheet]')) el.classList.toggle('is-phone-active', el.dataset.phoneSheet === id);
    tabs.querySelectorAll('button[data-sheet]').forEach(b => b.setAttribute('aria-pressed', String(b.dataset.sheet === id)));
  }

  function renderTabs() {
    const list = [{ id: 'view', label: 'VIEW' }, ...candidates()];
    const key = list.map(s => s.id).join();
    if (tabs.dataset.key !== key) {
      tabs.dataset.key = key;
      tabs.replaceChildren(...list.map(s => {
        const b = document.createElement('button');
        b.type = 'button';
        b.dataset.sheet = s.id;
        b.textContent = s.label;
        return b;
      }));
      const menu = document.createElement('button');
      menu.type = 'button';
      menu.className = 'phone-tabs__menu';
      menu.textContent = 'MENU';
      menu.setAttribute('aria-expanded', String(document.body.classList.contains('phone-menu-open')));
      tabs.prepend(menu);
    }
    if (!list.some(s => s.id === active)) active = list[1]?.id ?? 'view';
    show(active);
  }

  tabs.addEventListener('click', e => {
    const b = e.target.closest('button');
    if (!b) return;
    if (b.classList.contains('phone-tabs__menu')) {
      const open = document.body.classList.toggle('phone-menu-open');
      b.setAttribute('aria-expanded', String(open));
      return;
    }
    document.body.classList.remove('phone-menu-open');
    show(b.dataset.sheet);
  });

  function apply() {
    const form = resolved();
    for (const f of ['desktop', 'tablet', 'phone']) document.body.classList.toggle(`layout-${f}`, f === form);
    document.body.dataset.layout = form;
    tabs.hidden = form !== 'phone';
    clearInterval(scan);
    if (form === 'phone') {
      renderTabs();
      // panels open and close as one goes: keep the tabs in step
      scan = setInterval(renderTabs, 1500);
    } else {
      document.body.classList.remove('phone-menu-open');
      for (const el of document.querySelectorAll('.is-phone-active')) el.classList.remove('is-phone-active');
    }
  }
  addEventListener('resize', () => { if (choice === 'auto') apply(); });

  return {
    get form() { return resolved(); },
    set(next) {
      choice = LAYOUT_CHOICES.some(c => c.id === next) ? next : 'auto';
      apply();
    },
    show,
  };
}
