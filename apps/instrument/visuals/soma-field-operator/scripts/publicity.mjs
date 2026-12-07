// publicity.mjs: the publicity shots (the author, 30 Nov: "a screenshot of the standard view of the cockpit, with a nice
// view ... a publicity shot, you have one image to sell everything"). The Soma Machine's cockpit (ship.html, aboard)
// with the canopy onto a few of its levels, and the vessel at the dock; each framed at 1920 by 1080, the panels' own
// state, nothing staged that the app does not show. Usage: npm run publicity [-- NAME ...] -> bld/publicity/*.png.
// The author's one image (30 Nov): cockpit-stellar-labels (the star cut open through the canopy; L fades the hint).
import { chromium } from 'playwright';
import { createServer } from 'vite';
import { fileURLToPath } from 'node:url';
import { mkdirSync } from 'node:fs';

const root = fileURLToPath(new URL('..', import.meta.url));
const out = fileURLToPath(new URL('../../../../../bld/publicity/', import.meta.url));
mkdirSync(out, { recursive: true });
const SHOTS = [
  ['cockpit-stellar', '/ship.html?view=cockpit&level=stellar'],
  ['cockpit-galaxy', '/ship.html?view=cockpit&level=galactic-disc'],
  ['cockpit-web', '/ship.html?view=cockpit&level=cosmic-web'],
  ['cockpit-brain', '/ship.html?view=cockpit&level=whole-brain-cemi'],
  ['cockpit-human', '/ship.html?view=cockpit&level=human-vertebrate'],
  ['cockpit-foam', '/ship.html?view=cockpit&level=quantum-foam'],
  ['cockpit-stellar-labels', '/ship.html?view=cockpit&level=stellar', 'l'],
  ['cockpit-stellar-panels', '/ship.html?view=cockpit&level=stellar', 'h'],
  ['dock-field', '/ship.html?skin=field'],
  ['dock-silver', '/ship.html?skin=silver'],
];
const only = process.argv.slice(2);
const server = await createServer({ root, server: { host: '127.0.0.1', port: 0 }, logLevel: 'error' });
await server.listen();
const base = `http://127.0.0.1:${server.httpServer.address().port}`;
const browser = await chromium.launch({ channel: 'chromium', args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
for (const [name, url, key] of SHOTS.filter(([n]) => !only.length || only.includes(n))) {
  const page = await browser.newPage({ viewport: { width: 1920, height: 1080 }, deviceScaleFactor: 1 });
  await page.addInitScript(() => sessionStorage.setItem('zusf-abstract-acknowledged', 'true'));
  await page.goto(`${base}${url}`, { waitUntil: 'domcontentloaded', timeout: 120000 });
  // the canopy is the Soma Machine itself in a frame: give it time to draw its level
  await page.waitForTimeout(url.includes('cockpit') ? 25000 : 8000);
  // a key pressed in the canopy (the Soma Machine in its frame): L its labels, H its panels
  if (key) {
    const canopy = page.frames().find(f => f.url().includes('tile=canopy'));
    if (canopy) { await canopy.locator('body').press(key); await page.waitForTimeout(4000); }
  }
  await page.screenshot({ path: `${out}${name}.png` });
  console.log(`publicity: ${name}`);
  await page.close();
}
await browser.close();
await server.close();
