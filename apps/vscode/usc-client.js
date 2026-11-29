// usc-client.js (ISS-129: "one USC server, two thin clients"): VS Code as a client of USC's language server
// (sherlock/usc_lsp.py), as Neovim is. Node's standard library only: JSON-RPC over the server's stdio. The server
// sends every file's findings (initializationOptions.publishAll), then `usc/published`; this puts them in Problems.
// Hover, completion and the model's marks stay with model.js; only the findings come from the server.
const cp = require('child_process');
const path = require('path');

const SEVERITY = { 1: 'Error', 2: 'Warning', 3: 'Information', 4: 'Hint' };

/** Start the server for the workspace folder `root`; its findings go into `diags`. Returns { ready, changed, dispose }:
 *  `ready` resolves true after the first full pass, false if the server cannot run (then read the files instead). */
function start(vscode, root, diags, python = 'python') {
  let proc;
  try {
    proc = cp.spawn(python, [path.join(root, 'sherlock', 'usc_lsp.py')], { cwd: root, env: { ...process.env, PYTHONIOENCODING: 'utf-8' } });
  } catch {
    return { ready: Promise.resolve(false), changed() {}, dispose() {} };
  }
  let buf = Buffer.alloc(0);
  let nextId = 1;
  let settle;
  const ready = new Promise(resolve => { settle = resolve; });
  const timer = setTimeout(() => settle(false), 20000);
  const send = msg => {
    if (!proc.stdin.writable) return;
    const body = Buffer.from(JSON.stringify({ jsonrpc: '2.0', ...msg }), 'utf8');
    proc.stdin.write(`Content-Length: ${body.length}\r\n\r\n`);
    proc.stdin.write(body);
  };
  const toDiagnostic = d => {
    const r = d.range;
    const out = new vscode.Diagnostic(new vscode.Range(r.start.line, r.start.character, r.end.line, r.end.character),
      d.message, vscode.DiagnosticSeverity[SEVERITY[d.severity] ?? 'Information']);
    out.source = d.source;
    return out;
  };
  const handle = msg => {
    if (msg.id === 1 && msg.result) {
      send({ method: 'initialized', params: {} });
    } else if (msg.method === 'textDocument/publishDiagnostics') {
      diags.set(vscode.Uri.parse(msg.params.uri), msg.params.diagnostics.map(toDiagnostic));
    } else if (msg.method === 'usc/published') {
      clearTimeout(timer);
      settle(true);
    }
  };
  proc.stdout.on('data', chunk => {
    buf = Buffer.concat([buf, chunk]);
    for (;;) {
      const end = buf.indexOf('\r\n\r\n');
      if (end < 0) return;
      const m = /Content-Length:\s*(\d+)/i.exec(buf.subarray(0, end).toString('ascii'));
      const n = m ? Number(m[1]) : 0;
      if (buf.length < end + 4 + n) return;
      const body = buf.subarray(end + 4, end + 4 + n).toString('utf8');
      buf = buf.subarray(end + 4 + n);
      try { handle(JSON.parse(body)); } catch { /* a bad message is skipped */ }
    }
  });
  proc.on('error', () => { clearTimeout(timer); settle(false); });
  proc.on('exit', () => { clearTimeout(timer); settle(false); });
  proc.stderr.on('data', () => {});
  send({ id: nextId++, method: 'initialize', params: { processId: process.pid, rootUri: vscode.Uri.file(root).toString(), capabilities: {},
    initializationOptions: { publishAll: true } } });
  return {
    ready,
    // a findings file changed: the server reads them again and republishes what changed
    changed() { send({ method: 'workspace/didChangeWatchedFiles', params: { changes: [] } }); },
    dispose() {
      send({ id: nextId++, method: 'shutdown' });
      send({ method: 'exit' });
      setTimeout(() => { try { proc.kill(); } catch { /* gone */ } }, 1000);
    },
  };
}

module.exports = { start };
