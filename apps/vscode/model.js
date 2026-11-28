// model.js (ISS-136 (b)): the Lean model beside the text, in VS Code.
//
// Reads bld/usc/model.json (`make -C sherlock export`) and bld/usc/spans.json (`make -C sherlock spans`);
// computes nothing. In a book, the course or the Atlas, each line a claim models gets a bar in its claim's
// state colour and the verdict of its label after the line; the hover gives the claim; "Lean to the Side"
// opens the claim's Lean beside the text, "Back to the Text" goes from a claim's Lean to the lines that
// state it. The sibling of usc.nvim's :UscModel, :UscLean and :UscBack.

const fs = require('fs');
const path = require('path');

// The export's k: 0 kernel-verified ... 5 inconsistent.
const COLOURS = ['#5fb85f', '#5f9fd8', '#d8a05f', '#8a8a8a', '#e05f5f', '#d85fd8'];
const STATES = ['kernel-verified', 'derived', 'frontier', 'open', 'refuted', 'inconsistent'];

/** The index the editor reads: claims by name, and by file, each line's rows. Pure, for the tests. */
function buildIndex(model, spans) {
  const claims = new Map(model.claims.map(c => [c.name, c]));
  const verdicts = new Map();
  for (const l of model.ledgers) l.rows.forEach((r, i) => verdicts.set(`${l.name}#${i + 1}`, r));
  const byFile = new Map();
  for (const s of spans.spans) {
    const row = verdicts.get(`${s.ledger}#${s.row}`) || {};
    if (!byFile.has(s.file)) byFile.set(s.file, new Map());
    const lines = byFile.get(s.file);
    if (!lines.has(s.line)) lines.set(s.line, []);
    lines.get(s.line).push({ claim: s.claim, id: s.id, labels: row.labels || [], verdict: row.verdict });
  }
  return { claims, byFile };
}

/** The claim declared at or above a line of a Lean file (for "Back to the Text"). */
function claimAbove(index, file, line) {
  let best = null;
  for (const c of index.claims.values()) {
    if (c.at && c.at.file === file && c.at.line && c.at.line <= line && (!best || c.at.line > best.at.line)) best = c;
  }
  return best;
}

/** Every place a claim is stated: [{file, line, id, verdict}]. */
function statedAt(index, name) {
  const out = [];
  for (const [file, lines] of index.byFile) {
    for (const [line, rows] of lines) {
      for (const r of rows) if (r.claim === name) out.push({ file, line, id: r.id, verdict: r.verdict });
    }
  }
  return out.sort((a, b) => a.file.localeCompare(b.file) || a.line - b.line);
}

function readIndex(root) {
  const m = path.join(root, 'bld', 'usc', 'model.json');
  const s = path.join(root, 'bld', 'usc', 'spans.json');
  if (!fs.existsSync(m) || !fs.existsSync(s)) return null;
  return buildIndex(JSON.parse(fs.readFileSync(m, 'utf8')), JSON.parse(fs.readFileSync(s, 'utf8')));
}

/** Wire the viewer into the extension (VS Code only; the functions above need no VS Code). */
function activate(ctx, vscode, folder) {
  let index = null;
  let on = true;
  const kinds = COLOURS.map(c => vscode.window.createTextEditorDecorationType({
    borderWidth: '0 0 0 3px', borderStyle: 'solid', borderColor: c, isWholeLine: true,
    overviewRulerColor: c, overviewRulerLane: vscode.OverviewRulerLane.Left,
  }));
  const root = () => folder()?.uri.fsPath;
  const rel = doc => {
    const r = root();
    return r ? path.relative(r, doc.uri.fsPath).split(path.sep).join('/') : null;
  };
  const load = () => { const r = root(); index = r ? readIndex(r) : null; };
  const decorate = editor => {
    if (!editor) return;
    const ranges = COLOURS.map(() => []);
    const lines = on && index && index.byFile.get(rel(editor.document));
    if (lines) {
      for (const [line, rows] of lines) {
        if (line > editor.document.lineCount) continue;
        const worst = Math.max(...rows.map(r => (index.claims.get(r.claim) || { k: 3 }).k));
        const after = rows.map(r => `${r.verdict || '?'} · ${(index.claims.get(r.claim) || {}).state || '?'}`).join('  ');
        ranges[worst].push({
          range: new vscode.Range(line - 1, 0, line - 1, 0),
          renderOptions: { after: { contentText: `  ${after}`, color: new vscode.ThemeColor('editorCodeLens.foreground') } },
        });
      }
    }
    kinds.forEach((k, i) => editor.setDecorations(k, ranges[i]));
  };
  const refresh = () => vscode.window.visibleTextEditors.forEach(decorate);
  const here = () => {
    const e = vscode.window.activeTextEditor;
    const lines = e && index && index.byFile.get(rel(e.document));
    return (lines && lines.get(e.selection.active.line + 1)) || [];
  };
  const openAt = async (file, line, beside) => {
    const doc = await vscode.workspace.openTextDocument(path.join(root(), file));
    const pos = new vscode.Position(Math.max((line || 1) - 1, 0), 0);
    await vscode.window.showTextDocument(doc, {
      viewColumn: beside ? vscode.ViewColumn.Beside : undefined, preserveFocus: false,
      selection: new vscode.Range(pos, pos),
    });
  };

  load();
  ctx.subscriptions.push(
    ...kinds,
    vscode.window.onDidChangeVisibleTextEditors(refresh),
    vscode.languages.registerHoverProvider({ scheme: 'file', language: 'markdown' }, {
      provideHover(doc, pos) {
        const lines = index && index.byFile.get(rel(doc));
        const rows = (lines && lines.get(pos.line + 1)) || [];
        if (!rows.length) return null;
        const md = rows.map(r => {
          const c = index.claims.get(r.claim) || {};
          const rests = (c.rests_on || []).length ? `\n\nrests on: ${c.rests_on.map(x => `\`${x}\``).join(', ')}` : '';
          return `**${r.id}**: ${r.verdict || '?'} (labelled ${r.labels.join(', ')}; the model: ${c.state || '?'})` +
            `\n\n${c.text || ''}${rests}`;
        }).join('\n\n---\n\n');
        return new vscode.Hover(new vscode.MarkdownString(md));
      },
    }),
    vscode.commands.registerCommand('usc.model', () => { on = !on; if (on && !index) load(); refresh(); }),
    vscode.commands.registerCommand('usc.modelReload', () => { load(); refresh(); }),
    vscode.commands.registerCommand('usc.lean', async () => {
      const rows = here();
      if (!rows.length) return vscode.window.showInformationMessage('No modelled claim on this line.');
      const c = index.claims.get(rows[0].claim);
      if (c && c.at && c.at.file) await openAt(c.at.file, c.at.line, true);
    }),
    vscode.commands.registerCommand('usc.back', async () => {
      const e = vscode.window.activeTextEditor;
      if (!e || !index) return;
      const c = claimAbove(index, rel(e.document), e.selection.active.line + 1);
      if (!c) return vscode.window.showInformationMessage('No claim declared above the cursor.');
      const places = statedAt(index, c.name);
      if (!places.length) return vscode.window.showInformationMessage(`${c.id} is in no document's ledger.`);
      const pick = places.length === 1 ? places[0] : (await vscode.window.showQuickPick(
        places.map(p => ({ label: `${p.file}:${p.line}`, description: `${p.id} (${p.verdict})`, p })),
        { placeHolder: `${c.id}: where it is stated` }))?.p;
      if (pick) await openAt(pick.file, pick.line, true);
    }),
  );
  const r = root();
  if (r) {
    const watcher = vscode.workspace.createFileSystemWatcher(new vscode.RelativePattern(r, 'bld/usc/spans.json'));
    watcher.onDidChange(() => { load(); refresh(); });
    watcher.onDidCreate(() => { load(); refresh(); });
    ctx.subscriptions.push(watcher);
  }
  refresh();
}

module.exports = { activate, buildIndex, claimAbove, statedAt, STATES };
