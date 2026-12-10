// w8.js (ISS-127, the visualisation contract): W8, the eight mechanisms' couplings, shown from the model.
//
// The numbers are not typed here: TTLib.Core.W8q (proved equal, entry by entry, to the programme's
// W8ℝ) is written by `lake env lean TTLib/Tools/Export.lean` and copied into public/model/core.json by
// `make -C sherlock usm-data`. Two ways to see it, a setting (the author, 28 Nov: "where you have some
// choices, implement both with option in settings"): GRID, an 8×8 table in the BRECVEMA inspector, each
// cell coloured by its sign and strength; CHORDS, lines between the mechanism nodes of the 11D layer, as
// thick as the coupling, teal where it reinforces and red where it opposes; BOTH; OFF.

export const W8_CHOICES = [
  { id: 'grid', label: 'GRID (IN THE INSPECTOR)' },
  { id: 'chords', label: 'CHORDS (BETWEEN THE NODES)' },
  { id: 'both', label: 'GRID + CHORDS' },
  { id: 'off', label: 'OFF' },
];

const NAMES = {
  BS: 'Brainstem reflex', RE: 'Rhythmic entrainment', EC: 'Evaluative conditioning', CO: 'Emotional contagion',
  VI: 'Visual imagery', EM: 'Episodic memory', ME: 'Musical expectancy', AJ: 'Aesthetic judgement',
};

/** The model's core data (W8 and the mechanisms), or null when it is not there. */
export async function loadCore(base = '') {
  try {
    const response = await fetch(`${base}model/core.json`);
    return response.ok ? await response.json() : null;
  } catch {
    return null;
  }
}

/** W8's entry as a number, and as the model wrote it (an exact fraction). */
export function entry(core, i, j) {
  const [num, den] = core.w8[i][j];
  return { value: num / den, text: den === 1 ? String(num) : `${num}/${den}` };
}

/** GRID: the 8×8 table, into `container`. */
export function renderGrid(container, core) {
  container.replaceChildren();
  if (!core) {
    container.textContent = 'W8 not loaded (make -C sherlock usm-data)';
    return;
  }
  const table = document.createElement('table');
  table.className = 'w8-table';
  const head = table.insertRow();
  head.insertCell().textContent = '';
  for (const m of core.mechanisms) {
    const th = document.createElement('th');
    th.textContent = m;
    th.title = NAMES[m] ?? m;
    head.appendChild(th);
  }
  core.mechanisms.forEach((rowName, i) => {
    const row = table.insertRow();
    const th = document.createElement('th');
    th.textContent = rowName;
    th.title = NAMES[rowName] ?? rowName;
    row.appendChild(th);
    core.mechanisms.forEach((colName, j) => {
      const { value, text } = entry(core, i, j);
      const cell = row.insertCell();
      cell.textContent = i === j ? '' : value === 0 ? '' : text;
      const strength = Math.min(Math.abs(value) / 0.7, 1);
      cell.style.background = i === j ? 'rgba(160,160,180,0.25)'
        : value > 0 ? `rgba(0,229,204,${0.12 + 0.6 * strength})`
          : value < 0 ? `rgba(255,59,92,${0.12 + 0.6 * strength})` : 'transparent';
      cell.title = `${NAMES[rowName]} × ${NAMES[colName]}: ${text}`;
    });
  });
  container.appendChild(table);
}

/** CHORDS: a group of lines between the node anchors, one per nonzero off-diagonal coupling. */
export function createChords(THREE, anchors, core) {
  const group = new THREE.Group();
  group.name = 'w8-chords';
  if (!core) return group;
  for (let i = 0; i < 8; i += 1) {
    for (let j = i + 1; j < 8; j += 1) {
      const { value } = entry(core, i, j);
      if (value === 0) continue;
      const a = new THREE.Vector3(...anchors[i]);
      const b = new THREE.Vector3(...anchors[j]);
      // a slight bow outwards, so chords between neighbours do not hide the radial channels
      const mid = a.clone().add(b).multiplyScalar(0.5).add(new THREE.Vector3(0, 0, 0.35 * Math.abs(value)));
      const curve = new THREE.QuadraticBezierCurve3(a, mid, b);
      const tube = new THREE.Mesh(
        new THREE.TubeGeometry(curve, 24, 0.008 + 0.03 * Math.abs(value), 6, false),
        new THREE.MeshBasicMaterial({ color: value > 0 ? 0x00e5cc : 0xff3b5c, transparent: true, opacity: 0.85 }),
      );
      tube.userData = { i, j, value };
      group.add(tube);
    }
  }
  return group;
}
