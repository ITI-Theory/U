// orbits.js: Kepler's orbits for THE WORLDS (ISS-148): a body's position from its elements (registry/worlds.yaml,
// SpaceEngine's words), shared by small.html (the comet's distance from its star) and system.html (the bodies on their
// orbits). Units: AU, years, degrees in the spec; the star's mass in suns.

const RAD = Math.PI / 180;
export const GM_SUN = 1.32712440018e20;     // m³/s²
export const GM_EARTH = 3.986004418e14;
export const AU = 1.495978707e11;            // m
export const YEAR = 365.25 * 86400;          // s

/** Kepler's equation M = E - e sin E, solved for E by Newton's method. */
export function eccentricAnomaly(M, e) {
  M = ((M % (2 * Math.PI)) + 2 * Math.PI) % (2 * Math.PI);
  let E = e < 0.8 ? M : Math.PI;
  for (let i = 0; i < 30; i++) {
    const d = (E - e * Math.sin(E) - M) / (1 - e * Math.cos(E));
    E -= d;
    if (Math.abs(d) < 1e-12) break;
  }
  return E;
}

/** The state in the orbit's own plane at time t (years): distance r, true anomaly nu, and the plane's x, y (AU). */
export function inPlane(orbit, t) {
  const e = orbit.Eccentricity ?? 0, a = orbit.SemiMajorAxis;
  const M = (orbit.MeanAnomaly ?? 0) * RAD + 2 * Math.PI * t / orbit.Period;
  const E = eccentricAnomaly(M, e);
  const x = a * (Math.cos(E) - e), y = a * Math.sqrt(1 - e * e) * Math.sin(E);
  return { r: Math.hypot(x, y), nu: Math.atan2(y, x), x, y, E };
}

/** From the orbit's plane to the reference plane (x, y the ecliptic, z its pole): ω, then i, then Ω. */
export function toReference(orbit, x, y) {
  const w = (orbit.ArgOfPericenter ?? 0) * RAD, i = (orbit.Inclination ?? 0) * RAD, O = (orbit.AscendingNode ?? 0) * RAD;
  const cw = Math.cos(w), sw = Math.sin(w), ci = Math.cos(i), si = Math.sin(i), cO = Math.cos(O), sO = Math.sin(O);
  const x1 = cw * x - sw * y, y1 = sw * x + cw * y;          // ω in the plane
  const y2 = ci * y1, z2 = si * y1;                          // tilt by i about the node line
  return [cO * x1 - sO * y2, sO * x1 + cO * y2, z2];         // Ω about the pole
}

/** The position (AU) in the reference frame at time t. */
export function position(orbit, t) {
  const s = inPlane(orbit, t);
  return toReference(orbit, s.x, s.y);
}

/** The orbit's outline: n points round the ellipse (AU), evenly in the eccentric anomaly. */
export function outline(orbit, n = 256) {
  const e = orbit.Eccentricity ?? 0, a = orbit.SemiMajorAxis, b = a * Math.sqrt(1 - e * e), pts = [];
  for (let k = 0; k <= n; k++) {
    const E = 2 * Math.PI * k / n;
    pts.push(toReference(orbit, a * (Math.cos(E) - e), b * Math.sin(E)));
  }
  return pts;
}

/** Kepler's third law: the period (years) of an orbit of semi-major axis a (AU) round a mass of M suns. */
export const keplerPeriod = (a, Msun) => Math.sqrt(a ** 3 / Msun);

/** Vis-viva: the speed (km/s) at distance r (AU) on an orbit of semi-major axis a round M suns. */
export const visViva = (r, a, Msun) => Math.sqrt(GM_SUN * Msun * (2 / (r * AU) - 1 / (a * AU))) / 1000;
