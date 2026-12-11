import { defineConfig } from "vite";
import { fileURLToPath } from "node:url";
import { createReadStream, existsSync, statSync } from "node:fs";
import path from "node:path";

// THE LIBRARY (ISS-152): the HTML editions and the PDFs are served from where they are built, U/bld and Dist, never
// copied into the app; read-only, files only, nothing outside the two shelves
const SHELVES = { "/bld/": fileURLToPath(new URL("../../../../bld/", import.meta.url)), "/dist/": fileURLToPath(new URL("../../../../../Dist/", import.meta.url)) };
const TYPES = { ".html": "text/html; charset=utf-8", ".pdf": "application/pdf", ".css": "text/css", ".js": "text/javascript", ".svg": "image/svg+xml",
  ".png": "image/png", ".jpg": "image/jpeg", ".woff2": "font/woff2", ".json": "application/json" };
function shelf(req, res, next) {
  const url = decodeURIComponent((req.url ?? "").split("?")[0]);
  const pre = Object.keys(SHELVES).find(p => url.startsWith(p));
  if (!pre) return next();
  const root = SHELVES[pre];
  const file = path.resolve(root, "." + url.slice(pre.length - 1));
  // a shelf answers for itself: what is not built is a 404, never the app's page in its place
  if (!file.startsWith(root) || !existsSync(file) || !statSync(file).isFile()) { res.statusCode = 404; res.end("not built"); return; }
  res.setHeader("Content-Type", TYPES[path.extname(file)] ?? "application/octet-stream");
  createReadStream(file).pipe(res);
}
const shelves = { name: "soma-shelves", configureServer: s => { s.middlewares.use(shelf); }, configurePreviewServer: s => { s.middlewares.use(shelf); } };

// Two pages: the Soma Machine and the overview of how its screens fit together (ISS-100).
export default defineConfig({
  plugins: [shelves],
  // the main app and the cockpit transformed as the server starts, not on their first load: a check's first page
  // otherwise waits on main.js's whole import graph, cold (4 Dec: over 30 s, even 120 s, on a busy machine)
  server: { warmup: { clientFiles: ["./main.js", "./ship.js", "./explorer.js", "./cockpit3d.js"] } },
  build: {
    outDir: "../../../../bld/app",
    emptyOutDir: true,
    rollupOptions: {
      input: {
        main: fileURLToPath(new URL("./index.html", import.meta.url)),
        overview: fileURLToPath(new URL("./overview.html", import.meta.url)),
        // a Morris-Thorne wormhole, ray-traced (ISS-095), from the compact-object level
        wormhole: fileURLToPath(new URL("./wormhole.html", import.meta.url)),
        // the layout tree as tiles (ISS-143)
        tiles: fileURLToPath(new URL("./tiles.html", import.meta.url)),
        // the voyage through the body's vessels into the capillaries and a cell (ISS-127)
        voyage: fileURLToPath(new URL("./voyage.html", import.meta.url)),
        // the development graph: the chats' threads and what became of them (ISS-136)
        graph: fileURLToPath(new URL("./graph.html", import.meta.url)),
        // the Soma Machine as a vessel, phase 1: the ship and its skins (ISS-145)
        ship: fileURLToPath(new URL("./ship.html", import.meta.url)),
        hangar: fileURLToPath(new URL("./hangar.html", import.meta.url)),
        // the main menu, JOURNEY and the FIELD ATLAS (ISS-160, 7 Dec: HANGAR split in two, a menu before them)
        menu: fileURLToPath(new URL("./menu.html", import.meta.url)),
        journey: fileURLToPath(new URL("./journey.html", import.meta.url)),
        atlas: fileURLToPath(new URL("./atlas.html", import.meta.url)),
        // the body map: a person's body scan, the journey inside, the SOMABUOYs (ISS-146)
        bodymap: fileURLToPath(new URL("./bodymap.html", import.meta.url)),
        // the chats' threads as points of light in the real brain (ISS-136)
        thoughts: fileURLToPath(new URL("./thoughts.html", import.meta.url)),
        // the glass cockpit's keys on a tablet, sent to usc-vim through the bridge (ISS-144)
        keys: fileURLToPath(new URL("./keys.html", import.meta.url)),
        // the body map as a field of light round the body (ISS-127, emf-projection)
        aura: fileURLToPath(new URL("./aura.html", import.meta.url)),
        // two places, or one place at two times, like a DJ's two decks (ISS-121)
        sideways: fileURLToPath(new URL("./sideways.html", import.meta.url)),
        chart: fileURLToPath(new URL("./chart.html", import.meta.url)),
        // the kanban of the issues, paired with usc-vim through the bridge (ISS-144)
        board: fileURLToPath(new URL("./board.html", import.meta.url)),
        terrain: fileURLToPath(new URL("./terrain.html", import.meta.url)),
        moon: fileURLToPath(new URL("./moon.html", import.meta.url)),
        planet: fileURLToPath(new URL("./planet.html", import.meta.url)),
        small: fileURLToPath(new URL("./small.html", import.meta.url)),
        sim: fileURLToPath(new URL("./sim.html", import.meta.url)),
        system: fileURLToPath(new URL("./system.html", import.meta.url)),
        deep: fileURLToPath(new URL("./deep.html", import.meta.url)),
        sky: fileURLToPath(new URL("./sky.html", import.meta.url)),
        cymatics: fileURLToPath(new URL("./cymatics.html", import.meta.url)),
        // the library: every book and paper, read here (ISS-152)
        library: fileURLToPath(new URL("./library.html", import.meta.url)),
        // the outside works and their credits, from CREDITS.md (ISS-140: the licences' credits in the work)
        credits: fileURLToPath(new URL("./credits.html", import.meta.url)),
        efb: fileURLToPath(new URL("./efb.html", import.meta.url)),
        filaments: fileURLToPath(new URL("./filaments.html", import.meta.url)),
        changing: fileURLToPath(new URL("./changing.html", import.meta.url)),
      },
    },
  },
});