#!/usr/bin/env node
// Automated Field Atlas capture: plates (canvas only) per level x lens, and
// console screenshots (full UI) per path x level. Writes manifest.json and a
// contact sheet (index.html) for review.
//
//   npm run capture                       # full matrix
//   npm run capture -- --only plates      # plates | console | print | questions | atlas-plates | voyage
//   npm run capture -- --only voyage      # atlas.yaml's app plates: sector worlds, The Voyage Inside
//   npm run capture -- --only gallery --scale 2 --out ../../../../bld/gallery/hires   # registry/gallery.yaml's captures
//                                         # (figures/app/voyage/<id>.png; --plates human,cave-inside)
//   npm run capture -- --clean            # add ui=clean&labels=off to every URL
//   npm run capture -- --only atlas-plates --portrait --width 1200 --height 2160
//                                         # upright captures for the triptych panels
//                                         # (written to atlas-plates-portrait/)
//   npm run capture -- --levels quantum-foam,human-vertebrate --settle 3000
//   npm run capture -- --out <dir> --width 1920 --height 1080 --scale 2
//   npm run capture -- --only audit --levels human-vertebrate --out ../../../../bld/app-audit
//                                         # USC's visual audit (ISS-127): per level x 4D/8D/11D, the
//                                         # screenshot, the DOM's visible text with boxes and the render

import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { mkdir, rm, writeFile } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { createServer } from 'vite';
import { chromium } from 'playwright';

const appDir = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const repoRoot = path.resolve(appDir, '../../../..');

function parseArgs(argv) {
  const args = {
    out: path.join(repoRoot, 'Part2/book/field-atlas/figures/app'),
    only: 'all',
    levels: null,
    paths: null,
    plates: null,
    settle: 2000,
    width: 1920,
    height: 1080,
    scale: 1,
    reader: 'general',
    clean: false,
    portrait: false,
  };
  for (let i = 0; i < argv.length; i += 1) {
    const key = argv[i].replace(/^--/, '');
    if (key === 'clean') {
      args.clean = true;
      continue;
    }
    if (key === 'portrait') {
      args.portrait = true;
      continue;
    }
    const value = argv[i + 1];
    if (!(key in args)) throw new Error(`Unknown option --${key}`);
    i += 1;
    if (['settle', 'width', 'height', 'scale'].includes(key)) args[key] = Number(value);
    else if (key === 'levels' || key === 'paths' || key === 'plates') args[key] = new Set(value.split(','));
    else args[key] = key === 'out' ? path.resolve(value) : value;
  }
  if (!['all', 'plates', 'console', 'print', 'questions', 'atlas-plates', 'voyage', 'gallery', 'rooted', 'audit'].includes(args.only)) throw new Error('--only must be all, plates, console, print, questions, atlas-plates, voyage, or gallery');
  return args;
}

const sha256 = buffer => createHash('sha256').update(buffer).digest('hex');
const escapeHtml = text => String(text).replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));

function captureHash(hash, clean) {
  if (!clean) return hash;
  const params = new URLSearchParams(hash.replace(/^#/, ''));
  params.set('ui', 'clean');
  params.set('labels', 'off');
  return params.toString();
}

// Box of the rendered subject in CSS px: cells of the canvas that hold several pixels
// brighter than the background (median + 8). Isolated stars do not count; thin, faint
// rings (the human halo) do, which needs a fine probe: coarse downscaling averages
// one-pixel lines away.
async function contentBox(page) {
  return page.evaluate(() => {
    const source = document.querySelector('canvas');
    const probe = document.createElement('canvas');
    probe.width = 960;
    probe.height = Math.round(source.height * 960 / source.width);
    const context = probe.getContext('2d', { willReadFrequently: true });
    context.drawImage(source, 0, 0, probe.width, probe.height);
    const { data } = context.getImageData(0, 0, probe.width, probe.height);
    const cell = 24;
    const histogram = new Array(256).fill(0);
    for (let offset = 0; offset < data.length; offset += 4) histogram[Math.max(data[offset], data[offset + 1], data[offset + 2])] += 1;
    let median = 0;
    for (let seen = 0; seen < data.length / 8; median += 1) seen += histogram[median];
    const threshold = median + 8;
    const cols = Math.ceil(probe.width / cell);
    const rows = Math.ceil(probe.height / cell);
    const counts = new Array(cols * rows).fill(0);
    for (let y = 0; y < probe.height; y += 1) {
      for (let x = 0; x < probe.width; x += 1) {
        const offset = (y * probe.width + x) * 4;
        if (Math.max(data[offset], data[offset + 1], data[offset + 2]) > threshold) counts[Math.floor(y / cell) * cols + Math.floor(x / cell)] += 1;
      }
    }
    let left = Infinity;
    let right = -Infinity;
    let top = Infinity;
    let bottom = -Infinity;
    let mass = 0;
    let weightedY = 0;
    counts.forEach((count, index) => {
      if (count < 12) return;
      const cx = index % cols;
      const cy = Math.floor(index / cols);
      left = Math.min(left, cx);
      right = Math.max(right, cx + 1);
      top = Math.min(top, cy);
      bottom = Math.max(bottom, cy + 1);
      mass += count;
      weightedY += count * (cy + 0.5);
    });
    if (!mass) return null;
    const css = source.clientWidth / probe.width * cell;
    return { left: left * css, top: top * css, right: right * css, bottom: bottom * css, centreY: weightedY / mass * css, width: source.clientWidth, height: source.clientHeight };
  });
}

// One frame for all dimensions of a level: the union of their subject boxes, padded,
// grown to the viewport aspect, centred vertically on the bright mass (faint rings and
// grid lines otherwise pull a small subject off centre).
function subjectFrame(boxes) {
  const found = boxes.filter(Boolean);
  if (!found.length) return null;
  const { width, height } = found[0];
  const left = Math.min(...found.map(box => box.left));
  const right = Math.max(...found.map(box => box.right));
  const top = Math.min(...found.map(box => box.top));
  const bottom = Math.max(...found.map(box => box.bottom));
  const pad = 0.08 * Math.max(right - left, bottom - top);
  const aspect = width / height;
  const centreY = found.reduce((sum, box) => sum + box.centreY, 0) / found.length;
  const halfHeight = Math.max(centreY - top, bottom - centreY) + pad;
  // Zoom in at most 3x; zoom out at most to 1.15x the view (background glow can fill it).
  const w = Math.min(Math.max(right - left + 2 * pad, 2 * halfHeight * aspect, width / 3), width * 1.15);
  const h = w / aspect;
  return { left: (left + right) / 2 - w / 2, top: centreY - h / 2, width: w, height: h };
}

async function setFrame(page, rect) {
  await page.evaluate(value => window.__somaFrame?.(value), rect);
  await page.evaluate(() => new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve))));
}

async function main() {
  const args = parseArgs(process.argv.slice(2));
  const forceClean = args.clean || args.only === 'atlas-plates';
  const data = await import(pathToFileURL(path.join(appDir, 'generated/app-data.js')).href);
  const levelById = new Map(data.levels.map(level => [level.id, level]));
  const implemented = new Set(data.coverage.available_renderer_ids);
  const modelForPath = id => data.models.find(model => model.paths.includes(id))?.id;

  // Only a full run starts from an empty folder; filtered runs update in place.
  if (!args.levels && !args.paths && args.only === 'all') await rm(args.out, { recursive: true, force: true });
  await mkdir(path.join(args.out, 'plates'), { recursive: true });

  const server = await createServer({ root: appDir, logLevel: 'error', server: { host: '127.0.0.1', port: 0 } });
  await server.listen();
  const { port } = server.httpServer.address();
  const base = `http://127.0.0.1:${port}/`;

  const browser = await chromium.launch({ channel: 'chromium', args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
  const context = await browser.newContext({ viewport: { width: args.width, height: args.height }, deviceScaleFactor: args.scale });
  await context.addInitScript(() => sessionStorage.setItem('zusf-abstract-acknowledged', 'true'));
  const page = await context.newPage();
  const pageErrors = [];
  page.on('pageerror', error => pageErrors.push({ hash: page.url().split('#')[1] ?? '', error: String(error) }));

  const manifest = { generated: new Date().toISOString(), viewport: { width: args.width, height: args.height, scale: args.scale }, settle_ms: args.settle, reader: args.reader, plates: [], atlas_plates: [], console: [], questions: [], errors: pageErrors };

  await page.goto(`${base}#${captureHash(`level=quantum-foam&reader=${args.reader}`, forceClean)}`, { waitUntil: 'domcontentloaded', timeout: 120000 });
  await page.waitForSelector('canvas');
  await page.waitForTimeout(args.settle);

  async function show(hash) {
    const next = captureHash(hash, forceClean);
    await page.evaluate(value => { location.hash = value; }, next);
    const params = new URLSearchParams(next);
    const expectedLevel = params.get('level');
    const expectedDim = Number(params.get('dim') ?? (params.get('lens') === 'off' ? 4 : 11));
    if (expectedLevel) {
      // Where 11D is not available (quantum scales), the app shows 8D instead.
      await page.waitForFunction(({ level, dim }) => {
        const rendered = window.__somaLastRender;
        const shown = dim === 11 && window.__somaElevenAvailable && !window.__somaElevenAvailable(level) ? 8 : dim;
        return rendered?.level === level && (!dim || rendered.dimension === shown);
      }, { level: expectedLevel, dim: expectedDim }, { timeout: 120000 });
      await page.evaluate(() => new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve))));
    }
    await page.waitForTimeout(args.settle);
  }

  const record = (level, extra) => {
    const rendererImplemented = implemented.has(level.renderer?.id) || level.id === 'human-vertebrate';
    return {
      level: level.id,
      label: level.label,
      renderer: level.renderer?.id ?? null,
      renderer_status: rendererImplemented ? 'implemented' : 'placeholder',
      ...extra,
    };
  };

  if (args.only === 'all' || args.only === 'plates') {
    for (const level of data.levels) {
      if (args.levels && !args.levels.has(level.id)) continue;
      for (const lens of ['off', 'on']) {
        await show(`level=${level.id}&lens=${lens}&reader=${args.reader}`);
        const dataUrl = await page.evaluate(() => document.querySelector('canvas').toDataURL('image/png'));
        const buffer = Buffer.from(dataUrl.split(',')[1], 'base64');
        const file = `plates/${level.id}--lens-${lens}.png`;
        await writeFile(path.join(args.out, file), buffer);
        manifest.plates.push(record(level, { lens, file, sha256: sha256(buffer) }));
        process.stdout.write(`plate   ${file}\n`);
      }
    }
  }

  if (args.only === 'atlas-plates') {
    const plateDir = args.portrait ? 'atlas-plates-portrait' : 'atlas-plates';
    await mkdir(path.join(args.out, plateDir), { recursive: true });
    const order = data.paths.find(route => route.id === 'full-atlas')?.nodes ?? [];
    const ladder = [...order, ...data.levels.map(level => level.id).filter(id => !order.includes(id))];
    const dimensions = [
      { id: '4d', dim: 4, lens: 'off', label: '4D / BODY' },
      { id: '8d', dim: 8, lens: 'on', label: '8D / FEELING' },
      { id: '11d', dim: 11, lens: 'on', label: '11D / MIND' },
    ];
    for (const [index, levelId] of ladder.entries()) {
      if (args.levels && !args.levels.has(levelId)) continue;
      const level = levelById.get(levelId);
      const plateHash = dimension => `level=${levelId}&lens=${dimension.lens}&dim=${dimension.dim}&reader=${args.reader}&styleoff=motion.rhyme&atlas=1`;
      let frame = null;
      if (args.portrait) {
        const boxes = [];
        await setFrame(page, null);
        for (const dimension of dimensions) {
          await show(plateHash(dimension));
          await page.evaluate(() => window.__somaBackdrop?.(false));
          await page.evaluate(() => new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve))));
          boxes.push(await contentBox(page));
          await page.evaluate(() => window.__somaBackdrop?.(true));
        }
        frame = subjectFrame(boxes);
      }
      for (const dimension of dimensions) {
        await show(plateHash(dimension));
        if (frame) await setFrame(page, frame);
        const anchors = await page.evaluate(() => window.__somaAnchors?.() ?? null);
        const dataUrl = await page.evaluate(() => document.querySelector('canvas').toDataURL('image/png'));
        const buffer = Buffer.from(dataUrl.split(',')[1], 'base64');
        const stem = `${plateDir}/${String(index + 1).padStart(2, '0')}-${levelId}--${dimension.id}`;
        const file = `${stem}.png`;
        const anchorsFile = `${stem}.anchors.json`;
        await writeFile(path.join(args.out, file), buffer);
        await writeFile(path.join(args.out, anchorsFile), `${JSON.stringify(anchors, null, 2)}\n`);
        manifest.atlas_plates.push(record(level, { dimension: dimension.id, dimension_label: dimension.label, lens: dimension.lens, file, anchors_file: anchorsFile, position: index, sha256: sha256(buffer) }));
        process.stdout.write(`atlas   ${file}\n`);
      }
    }
  }

  if (args.only === 'print') {
    // Print set: full console, lens on and the 4D|T compare view, one per level, in ladder order.
    await mkdir(path.join(args.out, 'print'), { recursive: true });
    const order = data.paths.find(route => route.id === 'full-atlas')?.nodes ?? [];
    const ladder = [...order, ...data.levels.map(level => level.id).filter(id => !order.includes(id))];
    for (const [index, levelId] of ladder.entries()) {
      if (args.levels && !args.levels.has(levelId)) continue;
      const level = levelById.get(levelId);
      for (const [view, suffix] of [['lens-on', '&lens=on'], ['compare', '&lens=on&compare=1']]) {
        await show(`level=${levelId}${suffix}&reader=${args.reader}`);
        const buffer = await page.screenshot({ type: 'png', timeout: 180000 });
        const file = `print/${String(index + 1).padStart(2, '0')}-${levelId}--${view}.png`;
        await writeFile(path.join(args.out, file), buffer);
        manifest.console.push(record(level, { view, file, position: index, sha256: sha256(buffer) }));
        process.stdout.write(`print   ${file}\n`);
      }
    }
  }


  if (args.only === 'audit') {
    // USC's visual audit (ISS-127, the author's design of 26 Nov): the black box (the screenshot, read by
    // OCR in sherlock/appaudit.py) and the white box (the DOM's visible text with boxes, the render state).
    await mkdir(path.join(args.out, 'audit'), { recursive: true });
    manifest.audit = [];
    const ids = args.levels ? [...args.levels] : data.levels.map(level => level.id);
    for (const levelId of ids) {
      const level = levelById.get(levelId);
      if (!level) continue;
      for (const dim of [4, 8, 11]) {
        await show(`level=${levelId}&dim=${dim}&reader=${args.reader}`);
        const buffer = await page.screenshot({ type: 'png', timeout: 180000 });
        const stem = `audit/${levelId}--${dim}D`;
        await writeFile(path.join(args.out, `${stem}.png`), buffer);
        const dom = await page.evaluate(() => {
          const out = [];
          const seen = new Set();
          for (const el of document.querySelectorAll('body *')) {
            if (el.closest('script,style,noscript')) continue;
            const own = [...el.childNodes].filter(n => n.nodeType === 3).map(n => n.textContent).join(' ').replace(/\s+/g, ' ').trim();
            if (!own) continue;
            const r = el.getBoundingClientRect();
            const cs = getComputedStyle(el);
            const visible = r.width > 0 && r.height > 0 && cs.visibility !== 'hidden' && cs.display !== 'none' && Number(cs.opacity) > 0.05
              && r.bottom > 0 && r.right > 0 && r.top < innerHeight && r.left < innerWidth && !el.closest('[hidden]');
            if (!visible) continue;
            // on screen, not only in the page: clipped by every scrolling or clipping ancestor (a panel's rows below its
            // fold are in the DOM but not seen; ISS-127)
            let clip = { l: Math.max(0, r.left), t: Math.max(0, r.top), r: Math.min(innerWidth, r.right), b: Math.min(innerHeight, r.bottom) };
            for (let a = el.parentElement; a && clip.r - clip.l > 1 && clip.b - clip.t > 1; a = a.parentElement) {
              const ac = getComputedStyle(a);
              if (ac.overflowX === 'visible' && ac.overflowY === 'visible') continue;
              const ar = a.getBoundingClientRect();
              clip = { l: Math.max(clip.l, ar.left), t: Math.max(clip.t, ar.top), r: Math.min(clip.r, ar.right), b: Math.min(clip.b, ar.bottom) };
            }
            if (clip.r - clip.l <= 1 || clip.b - clip.t <= 1) continue;
            const key = `${own}@${Math.round(r.x)},${Math.round(r.y)}`;
            if (seen.has(key)) continue;
            seen.add(key);
            out.push({ text: own, tag: el.tagName.toLowerCase(), id: el.id || null, cls: el.className && typeof el.className === 'string' ? el.className.split(' ')[0] : null,
              box: [Math.round(r.x), Math.round(r.y), Math.round(r.width), Math.round(r.height)] });
          }
          return { render: window.__somaLastRender ?? null, tTheory: document.querySelector('#t-theory-toggle')?.getAttribute('aria-pressed') ?? null,
            viewport: { width: innerWidth, height: innerHeight }, items: out };
        });
        await writeFile(path.join(args.out, `${stem}.dom.json`), JSON.stringify(dom, null, 1));
        manifest.audit.push(record(level, { dim, file: `${stem}.png`, dom: `${stem}.dom.json`, rendered: dom.render, sha256: sha256(buffer) }));
        process.stdout.write(`audit   ${stem} (${dom.items.length} text items, rendered ${dom.render?.dimension ?? '?'}D)\n`);
      }
    }
  }

  if (args.only === 'questions') {
    await mkdir(path.join(args.out, 'questions'), { recursive: true });
    for (const question of data.questions ?? []) {
      await show(`q=${question.id}&reader=${args.reader}`);
      const buffer = await page.screenshot({ type: 'png', timeout: 120000 });
      const file = `questions/${question.id}.png`;
      await writeFile(path.join(args.out, file), buffer);
      const level = levelById.get(question.level) ?? { id: question.level, label: question.level };
      manifest.questions.push(record(level, { question: question.id, file, sha256: sha256(buffer) }));
      process.stdout.write(`question ${file}\n`);
    }
  }

  if (args.only === 'voyage' || args.only === 'gallery' || args.only === 'rooted') {
    // The Voyage Inside (ISS-087): each plate from a fresh page (no state carried over), the
    // view's address plus atlas=1 (no controls), the acts pressed in order, then a screenshot.
    // --only gallery takes the views of registry/gallery.yaml's `captures` (A Gallery of
    // Thoughts, ISS-097: the fractal worlds, the score's Mandelbulb at moments of the film).
    const readYaml = file => JSON.parse(execFileSync('python', ['-c', 'import json,sys,yaml; print(json.dumps(yaml.safe_load(open(sys.argv[1], encoding="utf-8"))))', file], { encoding: 'utf8' }));
    await mkdir(path.join(args.out, 'voyage'), { recursive: true });
    manifest.voyage = [];
    let n = 0;
    let groups;
    if (args.only === 'gallery') {
      groups = [{ plates: readYaml(path.join(repoRoot, 'registry/gallery.yaml')).captures ?? [] }];
    } else if (args.only === 'rooted') {
      // the rooted Atlas's spreads (ISS-095): registry/rooted.yaml `atlas`
      groups = [{ plates: readYaml(path.join(repoRoot, 'registry/rooted.yaml')).atlas ?? [] }];
    } else {
      const atlas = readYaml(path.join(repoRoot, 'Part2/book/field-atlas/atlas.yaml'));
      // each sector's world (its opening FLY view), the mind palace's halls, the voyage's stops
      groups = [{ plates: (atlas.sectors ?? []).map(sector => sector.world).filter(Boolean) }, atlas.palace ?? {}, atlas.code_city ?? {}, ...(atlas.voyage?.stops ?? [])];
    }
    for (const stop of groups) {
      for (const plate of stop.plates ?? []) {
        if (args.plates && !args.plates.has(plate.id)) continue;
        n += 1;
        await page.goto(`${base}?plate=${n}#${plate.view}&atlas=1`, { waitUntil: 'domcontentloaded', timeout: 120000 });
        await page.waitForSelector('canvas');
        await page.waitForTimeout(Math.max(args.settle, 4000));
        // wait: before the acts (a ride to a palace floor asked for in the address)
        await page.waitForTimeout(plate.wait ?? 0);
        for (const act of plate.acts ?? []) {
          const found = await page.evaluate(name => {
            const button = document.querySelector(`[data-act="${name}"]`);
            if (button) button.click();
            return Boolean(button);
          }, act);
          if (!found) throw new Error(`voyage plate ${plate.id}: no button ${act}`);
          await page.waitForTimeout(plate.act_wait ?? 3000);
        }
        await page.waitForTimeout(plate.settle ?? 1500);
        // frames: a burst from one session, a pause (ms) before each (a bubble growing, then
        // popping, is chance; the burst gives a choice). Files <id>-1.png, <id>-2.png, ...
        const shots = plate.frames ? plate.frames.map((pause, k) => ({ pause, file: `voyage/${plate.id}-${k + 1}.png` })) : [{ pause: 0, file: `voyage/${plate.id}.png` }];
        for (const shot of shots) {
          await page.waitForTimeout(shot.pause);
          const buffer = await page.screenshot({ type: 'png', timeout: 180000 });
          await writeFile(path.join(args.out, shot.file), buffer);
          manifest.voyage.push({ plate: plate.id, view: plate.view, acts: plate.acts ?? [], file: shot.file, sha256: sha256(buffer) });
          process.stdout.write(`voyage  ${shot.file}\n`);
        }
      }
    }
  }

  if (args.only !== 'plates' && args.only !== 'print' && args.only !== 'questions' && args.only !== 'atlas-plates' && args.only !== 'voyage' && args.only !== 'gallery' && args.only !== 'rooted' && args.only !== 'audit') {
    for (const route of data.paths) {
      if (args.paths && !args.paths.has(route.id)) continue;
      await mkdir(path.join(args.out, 'console', route.id), { recursive: true });
      const model = modelForPath(route.id);
      for (const [index, levelId] of route.nodes.entries()) {
        if (args.levels && !args.levels.has(levelId)) continue;
        const level = levelById.get(levelId);
        const modelPart = model ? `&model=${model}` : '';
        await show(`level=${levelId}&path=${route.id}${modelPart}&lens=on&reader=${args.reader}`);
        const buffer = await page.screenshot({ type: 'png', timeout: 120000 });
        const file = `console/${route.id}/${String(index).padStart(2, '0')}-${levelId}.png`;
        await writeFile(path.join(args.out, file), buffer);
        manifest.console.push(record(level, { path: route.id, path_label: route.label, model, position: index, file, sha256: sha256(buffer) }));
        process.stdout.write(`console ${file}\n`);
      }
    }
  }

  await browser.close();
  await server.close();

  if (args.only === 'voyage' || args.only === 'gallery' || args.only === 'rooted') {
    // its own manifest: the level captures' manifest and contact sheet stay as they were
    await writeFile(path.join(args.out, 'voyage/manifest.json'), `${JSON.stringify({ generated: manifest.generated, viewport: manifest.viewport, voyage: manifest.voyage, errors: pageErrors }, null, 2)}\n`);
    console.log(`\n${manifest.voyage.length} voyage plates -> ${path.join(args.out, 'voyage')}`);
    // the overview, the desk with its four screens (ISS-100), for the Atlas front matter and the Gallery
    if (args.only === 'voyage') {
      const { spawnSync } = await import('node:child_process');
      const overview = spawnSync(process.execPath, [fileURLToPath(new URL('./capture-overview.mjs', import.meta.url)), '--out', path.join(args.out, 'overview.png')], { stdio: 'inherit' });
      if (overview.status !== 0) process.exitCode = 1;
    }
    if (pageErrors.length) process.exitCode = 1;
    process.exit();
  }
  await writeFile(path.join(args.out, 'manifest.json'), `${JSON.stringify(manifest, null, 2)}\n`);
  await writeFile(path.join(args.out, 'index.html'), contactSheet(manifest));

  const placeholders = new Set(manifest.plates.concat(manifest.atlas_plates, manifest.console).filter(entry => entry.renderer_status === 'placeholder').map(entry => entry.level));
  console.log(`\n${manifest.plates.length} plates, ${manifest.atlas_plates.length} atlas plates, ${manifest.console.length} console shots, ${manifest.questions.length} question shots -> ${args.out}`);
  console.log(`${placeholders.size} levels still use placeholder renderers.`);
  if (pageErrors.length) {
    console.error(`${pageErrors.length} page errors (see manifest.json):`);
    for (const entry of pageErrors.slice(0, 10)) console.error(`  #${entry.hash}: ${entry.error}`);
    process.exitCode = 1;
  }
}

function contactSheet(manifest) {
  const badge = entry => `<span class="${entry.renderer_status}">${escapeHtml(entry.renderer ?? 'none')} / ${entry.renderer_status}</span>`;
  const byLevel = new Map();
  for (const plate of manifest.plates) {
    if (!byLevel.has(plate.level)) byLevel.set(plate.level, []);
    byLevel.get(plate.level).push(plate);
  }
  const plateRows = [...byLevel.values()].map(plates => `
    <section><h3>${escapeHtml(plates[0].label)} <code>${escapeHtml(plates[0].level)}</code> ${badge(plates[0])}</h3>
    <div class="row">${plates.map(p => `<figure><a href="${p.file}"><img loading="lazy" src="${p.file}"></a><figcaption>T-Theory ${p.lens.toUpperCase()}</figcaption></figure>`).join('')}</div></section>`).join('');
  const atlasByLevel = new Map();
  for (const plate of manifest.atlas_plates ?? []) {
    if (!atlasByLevel.has(plate.level)) atlasByLevel.set(plate.level, []);
    atlasByLevel.get(plate.level).push(plate);
  }
  const atlasRows = [...atlasByLevel.values()].map(plates => `
    <section><h3>${escapeHtml(plates[0].label)} <code>${escapeHtml(plates[0].level)}</code> ${badge(plates[0])}</h3>
    <div class="row">${plates.map(p => `<figure><a href="${p.file}"><img loading="lazy" src="${p.file}"></a><figcaption>${escapeHtml(p.dimension_label)} / ${p.lens.toUpperCase()}</figcaption></figure>`).join('')}</div></section>`).join('');
  const byPath = new Map();
  for (const shot of manifest.console) {
    if (!byPath.has(shot.path)) byPath.set(shot.path, []);
    byPath.get(shot.path).push(shot);
  }
  const consoleRows = [...byPath.values()].map(shots => `
    <section><h3>${escapeHtml(shots[0].path_label)} <code>${escapeHtml(shots[0].path)}</code></h3>
    <div class="row">${shots.map(s => `<figure><a href="${s.file}"><img loading="lazy" src="${s.file}"></a><figcaption>${s.position}. ${escapeHtml(s.label)} ${badge(s)}</figcaption></figure>`).join('')}</div></section>`).join('');
  return `<!doctype html><meta charset="utf-8"><title>Field Atlas captures</title>
<style>body{background:#05060d;color:#e8e2cf;font:14px/1.4 monospace;margin:2rem}h2{color:#6fe3ff}code{color:#c88}
.row{display:flex;flex-wrap:wrap;gap:12px}figure{margin:0;width:460px}img{width:100%;border:1px solid #333}
.placeholder{color:#ff7a7a}.implemented{color:#7dff9a}.errors{color:#ff7a7a}</style>
<h1>Field Atlas captures</h1><p>${escapeHtml(manifest.generated)} &middot; ${manifest.plates.length} plates &middot; ${(manifest.atlas_plates ?? []).length} atlas plates &middot; ${manifest.console.length} console shots &middot; reader ${escapeHtml(manifest.reader)}</p>
${manifest.errors.length ? `<p class="errors">${manifest.errors.length} page errors; see manifest.json</p>` : ''}
<h2>Atlas plates: 4D | 8D | 11D clean captures</h2>${atlasRows}
<h2>Plates: level &times; lens (canvas only)</h2>${plateRows}
<h2>Console: path &times; level (lens on)</h2>${consoleRows}
`;
}

main().catch(error => {
  console.error(error);
  process.exit(1);
});
