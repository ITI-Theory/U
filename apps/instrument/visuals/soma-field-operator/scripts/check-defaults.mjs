// check-defaults.mjs: loaded before every check (package.json: `node --import ./scripts/check-defaults.mjs ...`).
// On a busy machine vite transforms main.js and its imports cold on a check's first page load, which can pass
// Playwright's 30 s navigation limit; every check then failed at its first goto, whatever it was testing (4 Dec: the
// settings, voyage and console checks, with or without the night's changes). Here every page any check opens waits
// up to CHECK_NAV_TIMEOUT ms (120 s by default) to navigate. One place, not thirty scripts.
import { chromium } from 'playwright';

const NAV = Number(process.env.CHECK_NAV_TIMEOUT) || 120000;
// and every action (a screenshot waits for a frame: a raymarched world on SwiftShader takes seconds a frame; 5 Dec,
// the buttons sweep lost four views to 30 s)
const ACT = Number(process.env.CHECK_ACTION_TIMEOUT) || 90000;
const launch = chromium.launch.bind(chromium);
// CHECK_GPU=nvidia (7 Dec; the laptop's NVIDIA T550): the checks drawn on the graphics card instead of SwiftShader, the CPU
// renderer they use by default. --force_high_performance_gpu picks the NVIDIA card (without it ANGLE takes the Intel Iris
// Xe). Opt-in: SwiftShader stays the baseline, the same on every machine.
const GPU_ARGS = ['--use-angle=d3d11', '--enable-gpu', '--ignore-gpu-blocklist', '--force_high_performance_gpu'];
const onGpu = (opts = {}) => {
  if (process.env.CHECK_GPU !== 'nvidia') return opts;
  const args = (opts.args ?? []).filter(a => !/^--use-angle=|^--enable-unsafe-swiftshader$|^--enable-gpu$|^--ignore-gpu-blocklist$/.test(a));
  return { ...opts, args: [...args, ...GPU_ARGS] };
};
// and START: a fresh browser now starts at the MAIN MENU (ISS-160, 7 Dec), so a check that opens a bare index.html would be sent
// there; every check's pages start in THE WORLDS unless the check sets START itself (its own init script wins: this one
// only fills an empty choice). The MAIN MENU default is checked on its own (check:ship's START, check:journey).
// the FILTER too: a fresh browser now has SUBTLE's feedback (ISS-160, 7 Dec); the checks read pixels, so their pages draw
// with none unless the check chooses (its own init script, or `?fx=`).
const START = () => {
  try {
    if (localStorage.getItem('soma-start') === null) localStorage.setItem('soma-start', 'worlds');
    if (localStorage.getItem('soma-fx') === null) localStorage.setItem('soma-fx', 'none');
  } catch { /* no storage */ }
};
const patchPage = page => { page.setDefaultNavigationTimeout(NAV); page.setDefaultTimeout(ACT); page.addInitScript(START).catch(() => {}); return page; };
const patchContext = ctx => {
  for (const p of ctx.pages()) patchPage(p);
  ctx.on('page', patchPage);
  ctx.setDefaultNavigationTimeout(NAV); ctx.setDefaultTimeout(ACT);
  ctx.addInitScript(START).catch(() => {});
  return ctx;
};
chromium.launch = async (opts, ...rest) => {
  const browser = await launch(onGpu(opts), ...rest);
  const newPage = browser.newPage.bind(browser), newContext = browser.newContext.bind(browser);
  browser.newPage = async (...a) => patchPage(await newPage(...a));
  browser.newContext = async (...a) => patchContext(await newContext(...a));
  return browser;
};
