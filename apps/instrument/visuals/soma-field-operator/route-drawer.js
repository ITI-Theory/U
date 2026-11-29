// route-drawer.js (ISS-127, "the HUD's other blocks: ... the route drawer"; Pilot2ATC's flight plan): the path the
// machine steps through (PLAY PATH: the model's levels, in order) as a flight plan in a drawer on the right edge,
// each level a waypoint with its length and its "now", the current one lit and the next marked; a waypoint goes
// there. The tab folds it to a strip. A display option: it moves through the levels as the path's own buttons do and
// never changes what a level shows. SETTINGS ▸ DRAWER (#drawer=route).

import { sayTime } from './eye.js';

export const DRAWER_CHOICES = [
  { id: 'off', label: 'OFF' },
  { id: 'route', label: 'ROUTE (THE PATH AS A FLIGHT PLAN)' },
];

export function createRouteDrawer({ zoom, levelOf, current, playing, go }) {
  const el = document.createElement('aside');
  el.className = 'route-drawer';
  el.hidden = true;
  el.setAttribute('aria-label', 'The route');
  el.innerHTML = `
    <button class="route-drawer__tab" type="button" aria-expanded="true" title="Fold or open the route">ROUTE</button>
    <div class="route-drawer__body">
      <p class="route-drawer__head"></p>
      <ol class="route-drawer__list"></ol>
    </div>`;
  document.body.append(el);
  const tab = el.querySelector('.route-drawer__tab');
  const head = el.querySelector('.route-drawer__head');
  const list = el.querySelector('.route-drawer__list');
  let mode = 'off';
  let key = '';
  tab.addEventListener('click', () => {
    const open = el.classList.toggle('route-drawer--folded') === false;
    tab.setAttribute('aria-expanded', String(open));
  });
  list.addEventListener('click', event => {
    const item = event.target.closest('[data-step]');
    if (item) go(Number(item.dataset.step));
  });

  function update() {
    if (mode === 'off') return;
    const z = zoom();
    const at = z.scales.indexOf(current());
    const k = `${z.label}|${z.scales.join()}|${at}|${playing()}`;
    if (k === key) return;
    key = k;
    const next = at >= 0 && at < z.scales.length - 1 ? levelOf(z.scales[at + 1]) : null;
    head.textContent = `${z.label} · STEP ${at + 1} OF ${z.scales.length} · ${playing() ? 'PLAYING' : 'STOPPED'}`
      + (next ? ` · NEXT ${String(next.label).toUpperCase()}` : ' · LAST');
    list.replaceChildren(...z.scales.map((id, i) => {
      const l = levelOf(id) ?? { label: id };
      const li = document.createElement('li');
      li.dataset.step = String(i);
      li.className = i === at ? 'is-current' : i === at + 1 ? 'is-next' : i < at ? 'is-past' : '';
      li.innerHTML = '<b></b><span class="route-drawer__name"></span><small></small>';
      li.querySelector('b').textContent = String(i + 1).padStart(2, '0');
      li.querySelector('.route-drawer__name').textContent = l.label;
      li.querySelector('small').textContent = `ℓ ${l.length_scale ?? '?'} · now ${sayTime(l.response_time)}`;
      li.title = `Go to ${l.label}`;
      return li;
    }));
    list.querySelector('.is-current')?.scrollIntoView?.({ block: 'nearest' });
  }

  function set(next) {
    mode = DRAWER_CHOICES.some(choice => choice.id === next) ? next : 'off';
    el.hidden = mode === 'off';
    key = '';
    update();
  }

  return { el, set, update };
}
