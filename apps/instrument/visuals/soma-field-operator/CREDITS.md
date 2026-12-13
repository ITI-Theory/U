# Credits: sound, pictures and code from outside the programme

Everything the Soma Machine plays or shows that the programme did not make is listed here,
with its licence, before it is used; the app shows this table on its CREDITS page (credits.html, from the main
menu and the splash), so the credits the licences ask for are in the work itself (ISS-073; one file for all media since 13 Oct, ISS-086). Today the music is generated from the score
(`explorer-music.js`) and the MIDI goes to the author's own instruments: nothing here yet.

## Rules for a fixed piece of music

1. The composition in the public domain (the composer died over 70 years ago, e.g. Satie,
   1925) **and** the recording itself free: CC0 or public domain (e.g. Musopen's own
   recordings marked so). A free composition in a copyrighted recording is not free.
2. The source page and its licence statement saved with the entry (date checked).
3. No AI-generated songs (licences and training data unclear; ISS-066's lesson).
4. No SpaceEngine music: its licence excludes the soundtrack (SpaceEngine PRO Licence
   Agreement v1.8, sections 3.1.1 and 4.2), and effects added in Ableton would make a
   derivative of it.

## Rules for SpaceEngine pictures

Screenshots, video, textures and models rendered with the author's SpaceEngine PRO licence
may be used, commercially too, with this credit in the work and here:

> Produced in part with SpaceEngine PRO © Cosmographic Software LLC

Check the current licence before each release.

## Entries

| Use | Work | Author / performer | Licence | Source (checked) |
|---|---|---|---|---|
| Arterial way-in anatomy (schematic, no copied images) | Anatomy and Physiology 2e | OpenStax | CC BY 4.0 | Anatomy after OpenStax, Anatomy and Physiology 2e, CC BY 4.0 |
| The body's real shapes: the skin, the skeleton, the organs, the brain's parts, the great arteries (public/anatomy/body.glb; the body map's 3D body, the voyage's outside view; ISS-146) | BodyParts3D 4.0 (PART-OF tree, polygon reduction 99%), modified: organs selected and merged, metres, simplified (`make anatomy`, lib/anatomy/bp3d.py) | The Database Center for Life Science (DBCLS) | CC BY 4.0 | "BodyParts3D, © The Database Center for Life Science licensed under CC Attribution 4.0 International"; https://dbarchive.biosciencedbc.jp/en/bodyparts3d/lic.html (updated 2025-02-27, checked 30 Nov 2026); downloaded 30 Nov 2026 from the DBCLS archive only |
| The cortex the working model runs on (public/anatomy/cortex.*, cortex-modes.*; cortex-field.js, cortex-modes.js; ISS-180) | ICBM 2009c Nonlinear Asymmetric template, FreeSurfer's labels on it (TemplateFlow tpl-MNI152NLin2009cAsym, res-01 seg-aseg), modified: the left mid-thickness surface extracted, remeshed, its modes computed (books/T-Theory/neuroscience/cortex_export.py, modes_export.py) | Louis Collins, McConnell Brain Imaging Centre, Montreal Neurological Institute, McGill University | MNI licence (use, copy, modify, distribute for any purpose, the notice in all copies) | "Copyright (C) 1993-2004 Louis Collins, McConnell Brain Imaging Centre, Montreal Neurological Institute, McGill University"; the full notice in public/anatomy/ATTRIBUTION.txt; TemplateFlow's LICENSE checked 13 Dec 2026; downloaded 13 Dec 2026 |
| The terrain's heights: the Tectonic Arena Sardona (public/terrain/sardona.bin, sardona.json; terrain.html; ISS-127) | Copernicus DEM GLO-30 (2021 release), modified: cut to the arena and resampled to about 52 m (`npm run terrain`, scripts/terrain-prep.py) | DLR e.V. and Airbus Defence and Space GmbH, under COPERNICUS by the European Union and ESA | the Copernicus DEM licence (free, with this credit) | "Produced using Copernicus WorldDEM-30 © DLR e.V. 2010-2014 and © Airbus Defence and Space GmbH 2014-2018 provided under COPERNICUS by the European Union and ESA; all rights reserved"; https://registry.opendata.aws/copernicus-dem (downloaded 1 Dec 2026) |
| The terrain's labels: the summits, passes, glaciers, aretes and the Martinsloch (in public/terrain/sardona.json; each kept only where the heights agree) | OpenStreetMap (Overpass API) | OpenStreetMap contributors | ODbL 1.0 | "© OpenStreetMap contributors"; https://www.openstreetmap.org/copyright (queried 1 Dec 2026) |
| The sky over Glarus: each observer's real horizon and the towns' glow (public/terrain/sky.json; sky.html; ISS-148) | Copernicus DEM GLO-30 (2021 release), modified: the mountains' elevation angle in every direction to 60 km, with the Earth's curvature and refraction (`python scripts/sky-prep.py`); the two named observers from the OpenStreetMap labels above; the towns within 100 km as rounded positions and populations only (facts, unnamed); their glow by Walker 1977 (PASP 89, 405) | DLR e.V. and Airbus Defence and Space GmbH, under COPERNICUS by the European Union and ESA; OpenStreetMap contributors | the Copernicus DEM licence (free, with this credit); ODbL 1.0 | "Produced using Copernicus WorldDEM-30 © DLR e.V. 2010-2014 and © Airbus Defence and Space GmbH 2014-2018 provided under COPERNICUS by the European Union and ESA; all rights reserved"; "© OpenStreetMap contributors" |
| The words and classes the machine shows, and Sherlock's answers (public/model/words-shown.json, anymap.json; sherlock-ask.js) | NextKB, modified: read into Lean and selected (sherlock/Tools/Lexicon.lean, sherlock/Tools/AnyMap.lean) | The Qualitative Reasoning Group, Northwestern University; contributors to Cycorp's OpenCyc, Berkeley's FrameNet, VerbNet and Princeton's WordNet | CC BY 4.0 | "This work includes data from NextKB, which was compiled by the Qualitative Reasoning Group at Northwestern University. NextKB is freely available under the Creative Commons Attribution 4.0 license from http://qrg.northwestern.edu/nextkb/index.html. The included data was created by contributors to the Qualitative Reasoning Group, contributors to Cycorp's OpenCyc, University of California at Berkeley's FrameNet project, the VerbNet project, and Princeton University's WordNet project. For details of attributions, please see http://www.qrg.northwestern.edu/nextkb/license.html" (the credit NextKB's licence asks for, verbatim) |
| The geological time scale (public/model/geotime.json; geotime.js) | International Chronostratigraphic Chart, modified: its tiling checked in Lean and its slips corrected (`make -C sherlock geotime`, sherlock/GeoTimeQueries.lean) | International Commission on Stratigraphy | CC BY 4.0 | "International Chronostratigraphic Chart, International Commission on Stratigraphy, CC BY 4.0"; https://github.com/i-c-stratigraphy/chart |
| Code: 3D rendering | three.js | three.js authors | MIT | https://threejs.org (package.json) |
| Code: the development graph (graph.html) | Cytoscape.js | The Cytoscape Consortium | MIT | https://js.cytoscape.org (package.json) |
| Code: the chats as a network (graph.html?view=network) | cytoscape-fcose | iVis-at-Bilkent | MIT | https://github.com/iVis-at-Bilkent/cytoscape.js-fcose (package.json) |
| Code: terminal | xterm.js | The xterm.js authors | MIT | https://xtermjs.org (package.json) |
| Code: text editor (SCRIBE) | CodeMirror 6 (codemirror, @codemirror/*, @lezer/*) | Marijn Haverbeke and contributors | MIT | https://codemirror.net (package.json) |
| Code: Vim keys in the editor | codemirror-vim (@replit/codemirror-vim) | Replit and contributors | MIT | https://github.com/replit/codemirror-vim (package.json) |
| Code: dev server and build | Vite | VoidZero Inc. and Vite contributors | MIT | https://vite.dev (package.json) |
| Code: print captures (dev only) | Playwright | Microsoft Corporation | Apache-2.0 | https://playwright.dev (package.json) |
| Visual thought (public/art/aic-8991.jpg) | Improvisation No. 30 (Cannons) (1913) | Vasily Kandinsky; Art Institute of Chicago | CC0 (public domain) | https://www.artic.edu/artworks/8991 (13 Oct 2026) |
| Visual thought (public/art/aic-8980.jpg) | Landscape with Two Poplars (1912) | Vasily Kandinsky; Art Institute of Chicago | CC0 (public domain) | https://www.artic.edu/artworks/8980 (13 Oct 2026) |
| Visual thought (public/art/aic-8987.jpg) | Painting with Green Center (1913) | Vasily Kandinsky; Art Institute of Chicago | CC0 (public domain) | https://www.artic.edu/artworks/8987 (13 Oct 2026) |
| Visual thought (public/art/aic-8983.jpg) | Painting with Troika (January 18, 1911) | Vasily Kandinsky; Art Institute of Chicago | CC0 (public domain) | https://www.artic.edu/artworks/8983 (13 Oct 2026) |
| Visual thought (public/art/aic-129849.jpg) | Houses at Murnau (1909) | Vasily Kandinsky; Art Institute of Chicago | CC0 (public domain) | https://www.artic.edu/artworks/129849 (13 Oct 2026) |
| Visual thought (public/art/aic-150806.jpg) | Untitled (September 1, 1916) | Vasily Kandinsky; Art Institute of Chicago | CC0 (public domain) | https://www.artic.edu/artworks/150806 (13 Oct 2026) |
| Visual thought (public/art/cma-137078.jpg) | With the Dot (1916) | Paul Klee; Cleveland Museum of Art | CC0 (public domain) | https://clevelandart.org/art/1961.50 (13 Oct 2026) |
| Visual thought (public/art/cma-151945.jpg) | Small World (1914) | Paul Klee; Cleveland Museum of Art | CC0 (public domain) | https://clevelandart.org/art/1984.227 (13 Oct 2026) |
| Visual thought (public/art/cma-136592.jpg) | Tightrope Walker (1923) | Paul Klee; Cleveland Museum of Art | CC0 (public domain) | https://clevelandart.org/art/1961.154 (13 Oct 2026) |
| Visual thought (public/art/cma-144705.jpg) | Carnival in the Snow (1923) | Paul Klee; Cleveland Museum of Art | CC0 (public domain) | https://clevelandart.org/art/1969.46 (13 Oct 2026) |
| Visual thought (public/art/cma-149352.jpg) | The Calculating Old Man (1929) | Paul Klee; Cleveland Museum of Art | CC0 (public domain) | https://clevelandart.org/art/1978.18 (13 Oct 2026) |
| Visual thought (public/art/cma-156571.jpg) | God of War (1937) | Paul Klee; Cleveland Museum of Art | CC0 (public domain) | https://clevelandart.org/art/1992.278 (13 Oct 2026) |

## The author's private art (not published)

With RICE on, the visual thoughts can also show pictures from the author's own art books
(Kandinsky, Klee, The Moderns, Subway Art, Banksy), extracted on his machine by
`apps/instrument/mother/art_private.py` into a folder outside every repository and served
only by the local MOTHER bridge. They are never in this app's `public/` and never published.
