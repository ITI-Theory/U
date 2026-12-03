import { defineConfig } from "vite";
import { fileURLToPath } from "node:url";

// Two pages: the Soma Machine and the overview of how its screens fit together (ISS-100).
export default defineConfig({
  build: {
    outDir: "../../../../bld/app",
    emptyOutDir: true,
    rollupOptions: {
      input: {
        main: fileURLToPath(new URL("./index.html", import.meta.url)),
        overview: fileURLToPath(new URL("./overview.html", import.meta.url)),
        // a Morris-Thorne wormhole, ray-traced (ISS-095), from the compact-object floor
        wormhole: fileURLToPath(new URL("./wormhole.html", import.meta.url)),
        // the layout tree as tiles (ISS-143)
        tiles: fileURLToPath(new URL("./tiles.html", import.meta.url)),
        // the voyage through the body's vessels into the capillaries and a cell (ISS-127)
        voyage: fileURLToPath(new URL("./voyage.html", import.meta.url)),
        // the development graph: the chats' threads and what became of them (ISS-136)
        graph: fileURLToPath(new URL("./graph.html", import.meta.url)),
        // the Soma Machine as a vessel, phase 1: the ship and its skins (ISS-145)
        ship: fileURLToPath(new URL("./ship.html", import.meta.url)),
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
        changing: fileURLToPath(new URL("./changing.html", import.meta.url)),
      },
    },
  },
});