// fx-check.mjs: THE FILTERS' feedback (ISS-160, the FX renderer; fx-overlay.js, fx-modes.js): SUBTLE the default of a
// fresh browser, a stray value (the deck's old number) read as the default; on a page the overlay draws the feedback,
// not black; the score's modes, heard on the channel from another window, lead it (fear: cold, hard, fast; grief: the
// colour out, slow); PSYTRANCE deeper and its hue turning; NONE draws nothing. Screenshots to bld/fx/.
// Usage: npm run check:fx. Exit 1 on any failure or page error.
import { mkdir } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { createServer } from 'vite';
import { chromium } from 'playwright';

const appDir = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const out = path.resolve(appDir, '../../../../bld/fx');
await mkdir(out, { recursive: true });
let failed = 0;
const ok = (cond, what) => { console.log(`${cond ? 'ok  ' : 'FAIL'} ${what}`); if (!cond) failed++; };

const server = await createServer({ root: appDir, logLevel: 'error', server: { host: '127.0.0.1', port: 0 } });
await server.listen();
const base = `http://127.0.0.1:${server.httpServer.address().port}`;
const browser = await chromium.launch({ channel: 'chromium', args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
const context = await browser.newContext({ viewport: { width: 1280, height: 800 } });
const page = await context.newPage();
const errors = [];
page.on('pageerror', e => errors.push(`${page.url().split('/').pop()}: ${e.message}`));
const fx = () => page.evaluate(() => window.somaFx ?? null);
const settle = async (test, what) => { await page.waitForFunction(test, null, { timeout: 90000 }).catch(() => console.log(`  (waited for ${what})`)); };
// the middle of the screen, not black: the mean of a screenshot's centre, from its PNG drawn on a canvas
const brightness = async () => {
  const png = (await page.screenshot({ clip: { x: 440, y: 250, width: 400, height: 300 } })).toString('base64');
  return page.evaluate(async src => {
    const img = new Image(); img.src = `data:image/png;base64,${src}`; await img.decode();
    const c = document.createElement('canvas'); c.width = img.width; c.height = img.height;
    const x = c.getContext('2d'); x.drawImage(img, 0, 0);
    const d = x.getImageData(0, 0, c.width, c.height).data; let s = 0;
    for (let i = 0; i < d.length; i += 4) s += (d[i] + d[i + 1] + d[i + 2]) / 3;
    return s / (d.length / 4);
  }, png);
};
try {
  await page.goto(`${base}/planet.html?world=t3`);
  const defaults = await page.evaluate(async () => {
    const m = await import('/fx-overlay.js');
    const was = localStorage.getItem('soma-fx');
    localStorage.removeItem('soma-fx'); const fresh = m.readFx();
    localStorage.setItem('soma-fx', '0.5'); const stray = m.readFx();
    if (was === null) localStorage.removeItem('soma-fx'); else localStorage.setItem('soma-fx', was);
    return { fresh, stray };
  });
  ok(defaults.fresh === 'subtle' && defaults.stray === 'subtle', `a fresh browser: SUBTLE; a stray value read as it (${defaults.fresh}, ${defaults.stray})`);

  await page.goto(`${base}/planet.html?world=t3&fx=subtle`);
  await settle(() => window.somaFx?.mode === 'subtle', 'SUBTLE drawn');
  const subtle = await fx();
  ok(subtle?.mode === 'subtle' && Math.abs(subtle.feedback.sat - 1.06) < 1e-6 && subtle.modes === null, `SUBTLE: the feedback drawn, at rest with no score (${JSON.stringify(subtle?.feedback ?? null)})`);
  await page.waitForTimeout(3000);
  const lit = await brightness();
  ok(lit > 4, `SUBTLE: the view seen through it, not black (mean ${lit.toFixed(1)} of 255)`);
  await page.screenshot({ path: path.join(out, 'subtle.png') });

  // the score's modes from another window of the machine: fear, then grief
  const score = await context.newPage();
  await score.goto(`${base}/hangar.html`);
  const send = modes => score.evaluate(async m => {
    const { publishModes } = await import('/fx-modes.js');
    window.__fxSend && clearInterval(window.__fxSend);
    publishModes(m); window.__fxSend = setInterval(() => publishModes(m), 250);
  }, modes);
  await send({ F: 1 });
  await settle(() => window.somaFx?.modes?.F === 1, 'fear heard');
  const fear = await fx();
  ok(fear?.modes?.F === 1 && fear.feedback.contrast > 1.3 && fear.feedback.warm < -0.6, `FEAR from another window: harder and colder (contrast ${fear?.feedback.contrast.toFixed(2)}, warmth ${fear?.feedback.warm.toFixed(2)})`);
  await send({ G: 1 });
  await settle(() => window.somaFx?.modes?.G === 1, 'grief heard');
  const grief = await fx();
  ok(grief?.feedback.sat < 0.4, `GRIEF: the colour out (saturation ${grief?.feedback.sat.toFixed(2)})`);
  await score.evaluate(() => clearInterval(window.__fxSend));
  await score.close();

  await page.goto(`${base}/planet.html?world=t3&fx=psytrance`);
  await settle(() => window.somaFx?.mode === 'psytrance', 'PSYTRANCE drawn');
  await page.waitForTimeout(3000);
  const psy = await fx();
  ok(psy?.mode === 'psytrance' && psy.feedback.hue > 0 && psy.feedback.sat > 1.2, `PSYTRANCE: deeper, its hue turning (hue ${psy?.feedback.hue.toFixed(4)} a frame)`);
  await page.screenshot({ path: path.join(out, 'psytrance.png') });

  await page.goto(`${base}/planet.html?world=t3&fx=none`);
  await page.waitForTimeout(3000);
  ok(await page.evaluate(() => !document.querySelector('.soma-fx-overlay')?.isConnected), 'NONE: no overlay');
  // a view whose canvas does not keep its picture (the cockpit): the filter stands aside, never paints it black (7 Dec)
  await page.goto(`${base}/ship.html?view=cockpit&fx=subtle`);
  await page.waitForFunction(() => window.ship?.cockpit?.cockpit3d?.running, null, { timeout: 90000 }).catch(() => {});
  await settle(() => window.somaFx?.standing, 'the filter standing aside');
  ok(await page.evaluate(() => Boolean(window.somaFx?.standing) && !document.querySelector('.soma-fx-overlay')?.isConnected), 'THE COCKPIT under SUBTLE: the filter stands aside (its canvas cannot be read), the view not blacked out');
  ok(errors.length === 0, `no page errors${errors.length ? `: ${errors.slice(0, 3).join(' | ')}` : ''}`);
} catch (e) {
  ok(false, `the check ran: ${e.message}`);
} finally {
  await browser.close();
  await server.close();
}
console.log(failed ? `${failed} failed` : 'all ok');
process.exit(failed ? 1 : 0);
