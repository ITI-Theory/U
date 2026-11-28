// two-screens.js (ISS-127, the philosophy ideas, (3) "neutral monism as one state, two screens"): the level's
// one state read twice, side by side: on the left in physics' words (the physical row), on the right in the
// mind's (the mind row), each with its evidence label. A display option: ONE (as before) or TWO.

export const TWO_SCREENS_CHOICES = [
  { id: 'one', label: 'ONE (THE LENS CHOSEN)' },
  { id: 'two', label: 'TWO: PHYSICS | MIND, ONE STATE' },
];

/** The two-screen panel, created once; `render` fills it for a level, `show` hides or shows it. */
export function createTwoScreens() {
  const panel = document.createElement('section');
  panel.className = 'two-screens';
  panel.setAttribute('aria-label', 'One state, two screens: physics and mind');
  panel.innerHTML = '<div class="two-screens__side"><h3>PHYSICS</h3><p></p><small></small></div>'
    + '<div class="two-screens__side"><h3>MIND</h3><p></p><small></small></div>';
  panel.hidden = true;
  document.body.append(panel);
  const [left, right] = panel.querySelectorAll('.two-screens__side');
  return {
    panel,
    show(on) { panel.hidden = !on; },
    render({ label, physical, mind, physicalBadge, mindBadge }) {
      left.querySelector('p').textContent = physical || 'No physical reading for this level.';
      right.querySelector('p').textContent = mind || 'No mind reading for this level.';
      left.querySelector('small').textContent = `${label} · ${physicalBadge ?? ''}`;
      right.querySelector('small').textContent = `${label} · ${mindBadge ?? ''}`;
    },
  };
}