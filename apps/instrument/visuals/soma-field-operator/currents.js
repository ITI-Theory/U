// currents.js: the currents at every floor (ISS-127; the author, 1 Dec: "gliders like to see thermals ... in a pulsar
// it would be winds ... laminar air flow"). A layer over the Soma Machine's view (CURRENTS, beside CONTOURS): streaks
// follow the floor's own real flow (registry/currents.yaml, through generated/app-data.js `currents`): the probability
// current round an atom, ion currents along an axon, the circulation, mantle and stellar convection, the winds' bands,
// the solar and pulsar winds, a disc's rotation, infall, streaming along filaments, the Hubble flow. The flow is
// SOURCED; the drawing is a schematic of its pattern, not to scale and not a simulation. Drawn in screen space, so it
// sits over every floor's renderer whatever its scale. Pure velocity fields (`velocity`) are exported for the check.

const TAU = Math.PI * 2;

/** The velocity at (x, y) (screen units: the shorter side is -1..1, y up) for a pattern at time t. */
export function velocity(pattern, x, y, t, opts = {}) {
  const r = Math.hypot(x, y) || 1e-6, ux = x / r, uy = y / r;
  switch (pattern) {
    case 'circulate': { const s = 0.55 / Math.max(0.18, r); return [-uy * s, ux * s]; }
    case 'diffuse': return [(Math.random() - 0.5) * 2.4, (Math.random() - 0.5) * 2.4];
    case 'channel': {
      // the axon along x (|y| < 0.12); inside, current runs ahead of the moving spike; outside, ions cross at the spike
      const spike = ((t * 0.35) % 2.4) - 1.2, near = Math.exp(-(((x - spike) / 0.25) ** 2));
      if (Math.abs(y) < 0.12) return [0.25 + 1.4 * near, 0];
      return [0.05, -Math.sign(y) * 1.2 * near];
    }
    case 'dipole': {
      // a current dipole: out of the source above, round through the tissue, into the sink below
      const a = [x, y - 0.18], b = [x, y + 0.18], ra = a[0] ** 2 + a[1] ** 2 + 0.004, rb = b[0] ** 2 + b[1] ** 2 + 0.004;
      return [0.09 * (a[0] / ra - b[0] / rb), 0.09 * (a[1] / ra - b[1] / rb)];
    }
    case 'loop': {
      // round a closed circuit (an ellipse), the speed surging with each beat
      const beat = 1 + 0.9 * Math.max(0, Math.sin(TAU * 1.1 * t)) ** 3;
      return [y / 0.36 * 0.5 * beat, -x / 1.0 * 0.5 * beat];
    }
    case 'stream': {
      // laminar, with a turning wave travelling through it
      const wave = Math.exp(-(((x - (((t * 0.5) % 3) - 1.5)) / 0.3) ** 2));
      return [0.8, 0.22 * Math.sin(2.2 * x + 3 * y + t) + 0.9 * wave];
    }
    case 'convection': {
      // rolls between a hot floor (y = -1) and a cool lid (y = 1): up in some columns, down in the next
      // the stream function psi = sin(kx) sin(pi h), h = (y + 1) / 2: (u, v) = (dpsi/dy, -dpsi/dx), so nothing piles up
      const k = Math.PI * 2.2, h = (y + 1) / 2, c = 0.12;
      return [Math.sin(k * x) * Math.cos(Math.PI * h) * (Math.PI / 2) * c, -k * Math.cos(k * x) * Math.sin(Math.PI * h) * c];
    }
    case 'bands': {
      // the bands by latitude: easterly trades, westerlies, polar easterlies (and the same in the south)
      const lat = Math.abs(y);
      const u = lat < 0.33 ? -1 : lat < 0.66 ? 1 : -0.7;
      const edge = Math.sin(lat * Math.PI * 3);
      return [u * 0.9, 0.12 * edge * Math.sign(y)];
    }
    case 'outflow': {
      if (opts.jets && Math.abs(ux) < 0.25) return [ux * 2.6, uy * 2.6];
      return [ux * 0.9, uy * 0.9];
    }
    case 'swirl': return [-uy * 0.75 - ux * 0.04, ux * 0.75 - uy * 0.04];
    case 'inflow': return [-ux * (0.25 + 0.6 * r), -uy * (0.25 + 0.6 * r)];
    case 'filaments': {
      // five filaments into a node at the centre; off them, matter drains towards the nearest
      let best = null;
      for (let i = 0; i < 5; i++) {
        const a = i / 5 * TAU + 0.4, dx = Math.cos(a), dy = Math.sin(a), along = x * dx + y * dy;
        const off = [x - along * dx, y - along * dy], d = Math.hypot(off[0], off[1]);
        if (!best || d < best.d) best = { d, dx, dy, off, along };
      }
      const onto = best.d > 0.03 ? [-best.off[0] / best.d * 0.35, -best.off[1] / best.d * 0.35] : [0, 0];
      const inward = Math.max(0, best.along) > 0.02 ? -0.8 : 0;
      return [onto[0] + best.dx * inward, onto[1] + best.dy * inward];
    }
    case 'expansion': return [x * 0.9, y * 0.9]; // the Hubble law: speed in proportion to distance
    default: return [0, 0];
  }
}

const COLOURS = { circulate: '#8fd8ff', diffuse: '#cfd8ff', channel: '#ffd166', dipole: '#b388ff', loop: '#ff6b6b', stream: '#56f0a2',
  convection: '#ff9f43', bands: '#9fe7ff', outflow: '#ffe7a3', swirl: '#c9b8ff', inflow: '#9fb4ff', filaments: '#b8c7ff', expansion: '#ffffff' };

/** The layer: a canvas placed right after `anchor` (the view's canvas), so it lies over the scene and under the panels
 *  that follow it. update(levelId | null, time) each frame. */
export function createCurrents(anchor, data) {
  const canvas = document.createElement('canvas');
  canvas.className = 'currents-layer';
  Object.assign(canvas.style, { position: 'fixed', inset: '0', width: '100vw', height: '100vh', pointerEvents: 'none', zIndex: '0' });
  anchor.after(canvas);
  const ctx = canvas.getContext('2d');
  const N = 900, parts = [];
  let on = null, flow = null, last = 0;
  const seed = p => {
    const P = flow?.pattern;
    if (P === 'outflow' || P === 'expansion') { const a = Math.random() * TAU, r = Math.random() * 0.25; p.x = Math.cos(a) * r; p.y = Math.sin(a) * r; }
    else if (P === 'circulate') { const a = Math.random() * TAU, r = 0.2 + Math.random() * 0.75; p.x = Math.cos(a) * r; p.y = Math.sin(a) * r; }
    else if (P === 'channel' && Math.random() < 0.5) { p.x = (Math.random() * 2 - 1) * 1.3; p.y = (Math.random() * 2 - 1) * 0.1; }
    else { p.x = (Math.random() * 2 - 1) * 1.8; p.y = Math.random() * 2 - 1; }
    p.life = 1 + Math.random() * 3;
  };
  for (let i = 0; i < N; i++) { const p = {}; parts.push(p); }
  function resize() {
    const w = innerWidth, h = innerHeight, dpr = Math.min(2, devicePixelRatio || 1);
    if (canvas.width !== Math.round(w * dpr) || canvas.height !== Math.round(h * dpr)) { canvas.width = Math.round(w * dpr); canvas.height = Math.round(h * dpr); }
  }
  function label(text, sub) {
    const w = canvas.width, s = Math.max(1, canvas.width / 1600), top = canvas.height - 150 * s; // above the question bar
    ctx.save();
    ctx.font = `${Math.round(13 * s)}px "Space Mono", Consolas, monospace`;
    const tw = Math.max(ctx.measureText(text).width, ctx.measureText(sub).width) + 24 * s;
    ctx.fillStyle = 'rgba(5,7,14,0.72)'; ctx.fillRect((w - tw) / 2, top, tw, 46 * s);
    ctx.fillStyle = '#eaf5ff'; ctx.textAlign = 'center';
    ctx.fillText(text, w / 2, top + 18 * s);
    ctx.fillStyle = 'rgba(234,245,255,0.7)'; ctx.font = `${Math.round(11 * s)}px "Space Mono", Consolas, monospace`;
    ctx.fillText(sub, w / 2, top + 36 * s);
    ctx.restore();
  }
  function update(levelId, time) {
    resize();
    if (levelId !== on) {
      on = levelId;
      flow = levelId ? data.flows?.[levelId] ?? null : null;
      ctx.clearRect(0, 0, canvas.width, canvas.height);
      parts.forEach(seed);
      last = time;
    }
    if (!on) return;
    const dt = Math.min(0.05, Math.max(0, time - last)); last = time;
    const w = canvas.width, h = canvas.height, unit = Math.min(w, h) / 2, cx = w / 2, cy = h / 2;
    // fade the old streaks (the canvas stays transparent)
    ctx.save(); ctx.globalCompositeOperation = 'destination-out'; ctx.fillStyle = 'rgba(0,0,0,0.12)'; ctx.fillRect(0, 0, w, h); ctx.restore();
    if (!flow) { label(`CURRENTS · ${data.none?.[on] ?? 'No flow is drawn for this floor yet.'}`, ''); return; }
    ctx.strokeStyle = COLOURS[flow.pattern] ?? '#ffffff';
    ctx.globalAlpha = 0.75; ctx.lineWidth = Math.max(1, unit / 400);
    ctx.beginPath();
    for (const p of parts) {
      if (p.x === undefined) seed(p);
      const [vx, vy] = velocity(flow.pattern, p.x, p.y, time, flow);
      const nx = p.x + vx * dt * 0.35, ny = p.y + vy * dt * 0.35;
      ctx.moveTo(cx + p.x * unit, cy - p.y * unit); ctx.lineTo(cx + nx * unit, cy - ny * unit);
      p.x = nx; p.y = ny; p.life -= dt;
      if (p.life <= 0 || Math.abs(p.x) > w / unit / 2 + 0.1 || Math.abs(p.y) > 1.1) seed(p);
    }
    ctx.stroke(); ctx.globalAlpha = 1;
    label(`CURRENTS · ${flow.flow.toUpperCase()}`, `SOURCED: ${flow.source} · a schematic of the pattern, not to scale`);
  }
  return {
    canvas, update,
    get flow() { return flow ? { level: on, ...flow } : (on ? { level: on, none: data.none?.[on] ?? null } : null); },
    dispose() { canvas.remove(); },
  };
}
