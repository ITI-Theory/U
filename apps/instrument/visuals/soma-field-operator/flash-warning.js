// flash-warning.js: the flashing-light warning (registry/show.yaml `warning`), shown once in this browser
// before the first feature that flashes or strobes (SHOW, the LED film, the presets). It was ROOTED's gate; with
// ROOTED gone (ISS-095, 10 Dec) the warning stays, a safety notice and not a barrier: GO ON is remembered here.

import { showData } from './generated/app-data.js';

const KEY = 'soma-flash-ok';
const esc = t => String(t ?? '').replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c]);
const seen = () => { try { return localStorage.getItem(KEY) === '1'; } catch { return false; } };

/** Runs `go` at once if the warning was accepted in this browser; else shows it first, and `go` only on GO ON. */
export function confirmFlashing(go, { onDecline } = {}) {
  if (seen()) { go(); return; }
  const card = document.createElement('section');
  card.className = 'who-choice flash-warning';
  card.setAttribute('role', 'dialog');
  card.setAttribute('aria-label', 'Flashing light');
  card.innerHTML = `
    <div class="flash-warning__card">
      <p class="flash-warning__text">⚠ ${esc(showData?.warning ?? 'Flashing light, strobing colour and fast motion.')}</p>
      <nav><button type="button" data-flash="go">I UNDERSTAND · GO ON</button><button type="button" data-flash="no">NOT NOW</button></nav>
    </div>`;
  document.body.append(card);
  card.querySelector('[data-flash="no"]').focus();
  card.addEventListener('click', event => {
    const act = event.target.closest('[data-flash]')?.dataset.flash;
    if (!act) return;
    card.remove();
    if (act === 'go') {
      try { localStorage.setItem(KEY, '1'); } catch { /* private mode */ }
      go();
    } else onDecline?.();
  });
}
