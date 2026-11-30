// cytoscape-desktop.mjs: the chats' network into Cytoscape Desktop (the author, 30 Nov: "try Cytoscape Desktop").
// The same elements as graph.html?view=network (graph-network.js's networkElements, from public/model/development.json),
// sent to a running Cytoscape through CyREST (http://localhost:1234, on while Cytoscape is open), with a style that
// takes each node's and line's colour from the data, on black, and Cytoscape's own force-directed layout. Nothing
// leaves the machine. Usage: node scripts/cytoscape-desktop.mjs [chat stamp]   (npm run cytoscape -- 20261130_182800)
import { readFileSync } from 'node:fs';
import { networkElements } from '../graph-network.js';

const API = 'http://localhost:1234/v1';
const chat = process.argv[2] ?? '';
const data = JSON.parse(readFileSync(new URL('../public/model/development.json', import.meta.url), 'utf8'));
const call = async (path, init = {}) => {
  const r = await fetch(`${API}${path}`, { headers: { 'Content-Type': 'application/json' }, ...init });
  if (!r.ok) throw new Error(`${init.method ?? 'GET'} ${path}: ${r.status} ${await r.text()}`);
  return r.headers.get('content-type')?.includes('json') ? r.json() : r.text();
};

try {
  await call('');
} catch {
  console.error('Cytoscape is not running (CyREST answers on port 1234 while it is open): start Cytoscape, then run this again.\n'
    + 'It needs a full Java 17 JDK, not a JRE (javafx.swing wants jdk.unsupported.desktop): winget EclipseAdoptium.Temurin.17.JDK;\n'
    + 'from a shell: set JAVA_HOME to the JDK and run cytoscape.bat in its install folder.');
  process.exit(1);
}

const els = networkElements(data, chat);
const nodes = els.filter(e => e.group === 'nodes').map(e => ({ data: { ...e.data, name: e.data.label, concepts: (e.data.concepts ?? []).join(', ') } }));
const edges = els.filter(e => e.group === 'edges').map(e => ({ data: { ...e.data, interaction: e.data.kind } }));
const title = chat ? `T-Theory: the chat ${chat}` : 'T-Theory: the chats as a network';
const made = await call(`/networks?format=json&collection=${encodeURIComponent('T-Theory')}&title=${encodeURIComponent(title)}`,
  { method: 'POST', body: JSON.stringify({ data: { name: title }, elements: { nodes, edges } }) });
const suid = made.networkSUID ?? made[0]?.networkSUID ?? made.SUID;

const STYLE = 'T-Theory chats';
const styles = await call('/styles');
if (!styles.includes(STYLE)) {
  await call('/styles', {
    method: 'POST',
    body: JSON.stringify({
      title: STYLE,
      defaults: [
        { visualProperty: 'NETWORK_BACKGROUND_PAINT', value: '#000000' },
        { visualProperty: 'NODE_SIZE', value: 8 },
        { visualProperty: 'NODE_BORDER_WIDTH', value: 0 },
        { visualProperty: 'NODE_LABEL_COLOR', value: '#E8EEFC' },
        { visualProperty: 'NODE_LABEL_FONT_SIZE', value: 6 },
        { visualProperty: 'EDGE_WIDTH', value: 0.7 },
        { visualProperty: 'EDGE_TRANSPARENCY', value: 150 },
      ],
      mappings: [
        { mappingType: 'passthrough', mappingColumn: 'colour', mappingColumnType: 'String', visualProperty: 'NODE_FILL_COLOR' },
        { mappingType: 'passthrough', mappingColumn: 'colour', mappingColumnType: 'String', visualProperty: 'EDGE_STROKE_UNSELECTED_PAINT' },
        { mappingType: 'passthrough', mappingColumn: 'name', mappingColumnType: 'String', visualProperty: 'NODE_LABEL' },
        { mappingType: 'discrete', mappingColumn: 'kind', mappingColumnType: 'String', visualProperty: 'NODE_SIZE',
          map: [{ key: 'concept', value: '30' }, { key: 'chat', value: '14' }, { key: 'issue', value: '12' }, { key: 'artefact', value: '12' }] },
        { mappingType: 'discrete', mappingColumn: 'kind', mappingColumnType: 'String', visualProperty: 'NODE_SHAPE',
          map: [{ key: 'issue', value: 'ROUND_RECTANGLE' }, { key: 'artefact', value: 'DIAMOND' }] },
      ],
    }),
  });
}
await call(`/apply/styles/${encodeURIComponent(STYLE)}/${suid}`);
await call(`/apply/layouts/force-directed/${suid}`);
await call(`/apply/fit/${suid}`);
console.log(`cytoscape: ${title}: ${nodes.length} nodes, ${edges.length} lines (network ${suid}), style "${STYLE}", force-directed`);
