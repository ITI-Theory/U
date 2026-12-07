// menu-pictures.mjs: the main menu's pictures (ISS-160, 7 Dec: "as well as pictures, text describing what there is"),
// taken from the app itself, so each tile shows what is really behind it: JOURNEY the cockpit among the neurons, FIELD
// ATLAS the nebula, ROOMS the library, and the vessel (WELCOME, and the background). Into public/menu/ (JPEG,
// 960 x 540). Usage: npm run menu-pictures (a browser on the NVIDIA card when CHECK_GPU=nvidia; else SwiftShader, slow).
import { mkdir } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { createServer } from 'vite';
import { chromium } from 'playwright';

const appDir = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const out = path.join(appDir, 'public', 'menu');
await mkdir(out, { recursive: true });
const server = await createServer({ root: appDir, logLevel: 'error', server: { host: '127.0.0.1', port: 0 } });
await server.listen();
const base = `http://127.0.0.1:${server.httpServer.address().port}`;
const browser = await chromium.launch({ channel: 'chromium', args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
const shots = [
  // [file, address, ready, settle ms, what to hide]
  ['journey.jpg', '/ship.html?view=cockpit&level=whole-brain-cemi', () => window.ship?.cockpit?.cockpit3d?.running, 9000, ''],
  ['atlas.jpg', '/deep.html?obj=d10', () => window.pagenav?.place, 6000, '.pagenav, #dp-title, #dp-hud, .dp-caption'],
  ['rooms.jpg', '/library.html', () => document.readyState === 'complete', 4000, '.pagenav'],
  ['vessel.jpg', '/ship.html', () => window.ship?.state, 7000, '.pagenav, .sh-panel, #sh-radar, .soma-idle-veil'],
];
try {
  for (const [file, url, ready, settle, hide] of shots) {
    const ctx = await browser.newContext({ viewport: { width: 960, height: 540 } });
    await ctx.addInitScript(() => { localStorage.setItem('soma-fx', 'none'); localStorage.setItem('soma-start', 'worlds'); localStorage.setItem('soma-idle-minutes', '0'); });
    const page = await ctx.newPage();
    await page.goto(base + url, { timeout: 120000 });
    await page.waitForFunction(ready, null, { timeout: 120000 }).catch(() => console.log(`  (${file}: not ready, taken as it is)`));
    await page.waitForTimeout(settle);
    if (hide) await page.addStyleTag({ content: `${hide} { visibility: hidden !important; }` });
    await page.screenshot({ path: path.join(out, file), type: 'jpeg', quality: 72 });
    console.log(`${file} <- ${url}`);
    await ctx.close();
  }
} finally {
  await browser.close();
  await server.close();
}
