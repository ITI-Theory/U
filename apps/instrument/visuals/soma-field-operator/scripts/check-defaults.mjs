// check-defaults.mjs: loaded before every check (package.json: `node --import ./scripts/check-defaults.mjs ...`).
// On a busy machine vite transforms main.js and its imports cold on a check's first page load, which can pass
// Playwright's 30 s navigation limit; every check then failed at its first goto, whatever it was testing (4 Dec: the
// settings, voyage and console checks, with or without the night's changes). Here every page any check opens waits
// up to CHECK_NAV_TIMEOUT ms (120 s by default) to navigate. One place, not thirty scripts.
import { chromium } from 'playwright';

const NAV = Number(process.env.CHECK_NAV_TIMEOUT) || 120000;
const launch = chromium.launch.bind(chromium);
const patchPage = page => { page.setDefaultNavigationTimeout(NAV); return page; };
const patchContext = ctx => {
  for (const p of ctx.pages()) patchPage(p);
  ctx.on('page', patchPage);
  ctx.setDefaultNavigationTimeout(NAV);
  return ctx;
};
chromium.launch = async (...args) => {
  const browser = await launch(...args);
  const newPage = browser.newPage.bind(browser), newContext = browser.newContext.bind(browser);
  browser.newPage = async (...a) => patchPage(await newPage(...a));
  browser.newContext = async (...a) => patchContext(await newContext(...a));
  return browser;
};
