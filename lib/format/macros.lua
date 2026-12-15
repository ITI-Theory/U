local replacements = {
  ["{{check}}"] = { latex = "\\checkmark", html = "&#x2705;" },
  ["{{cross}}"] = { latex = "\\times", html = "&#x274C;" },
  ["{{eg}}"] = { latex = "\\emph{e.g.}", html = "<em>e.g.</em>" },
  ["{{ie}}"] = { latex = "\\emph{i.e.}", html = "<em>i.e.</em>" },
}

local path = require "pandoc.path"
local system = require "pandoc.system"
local current_book

local function single_text(block)
  if block.t ~= "Para" then
    return nil
  end
  return pandoc.utils.stringify(block)
end

local function block_markdown(block)
  return pandoc.write(pandoc.Pandoc({ block }), "markdown")
end

-- {{ReadingSet file}}: a set of papers read against the books (registry/reading-sets/*.yaml, ISS-161) as a table:
-- the paper (cited by its key), its claim, the verdict and the note; pandoc reads the YAML, Lean checks it
local function reading_set(file)
  local input = PANDOC_STATE.input_files[1]
  local source = path.normalize(path.join({ path.directory(input), file }))
  local handle, message = io.open(source)
  if not handle then
    error("Cannot read ReadingSet source " .. source .. ": " .. message)
  end
  local content = handle:read("*a")
  handle:close()
  local meta = pandoc.read("---\n" .. content .. "\n---\n", "markdown").meta
  local function cell(md)
    return pandoc.read(md, "markdown").blocks
  end
  local rows = {}
  for _, p in ipairs(meta.papers or {}) do
    local paper = p.key and ("@" .. pandoc.utils.stringify(p.key))
      or (pandoc.utils.stringify(p.who) .. " (" .. pandoc.utils.stringify(p.doi) .. ")")
    table.insert(rows, {
      cell(paper),
      cell(pandoc.utils.stringify(p.claim)),
      cell("**" .. pandoc.utils.stringify(p.verdict) .. "**"),
      cell(pandoc.utils.stringify(p.note or "")),
    })
  end
  local simple = pandoc.SimpleTable(
    {},
    { pandoc.AlignLeft, pandoc.AlignLeft, pandoc.AlignLeft, pandoc.AlignLeft },
    { 0.24, 0.30, 0.10, 0.36 },
    { cell("Paper"), cell("Its main claim"), cell("Verdict"), cell("What the books do with it") },
    rows
  )
  return { pandoc.utils.from_simple_table(simple) }
end

local function insert_pdf(file, recto)
  if not FORMAT:match("latex") then
    return pandoc.List:new()
  end

  local input = PANDOC_STATE.input_files[1]
  local source = path.normalize(path.join({ path.directory(input), file }))
  if path.is_relative(source) then
    source = path.normalize(path.join({ pandoc.system.get_working_directory(), source }))
  end
  local handle, message = io.open(source)
  if not handle then
    error("Cannot read PDF insert " .. source .. ": " .. message)
  end
  handle:close()

  local before = "\\clearpage\n"
  if recto then
    before = before .. "\\ifodd\\value{page}\\else\\null\\thispagestyle{empty}\\clearpage\\fi\n"
  end
  return pandoc.RawBlock("latex", before
    .. "\\includepdf[pages=-,pagecommand={\\thispagestyle{empty}}]{"
    .. source:gsub("\\", "/") .. "}")
end

local function meta_text(value)
  return pandoc.utils.stringify(value)
end

local function latex_text(value)
  return meta_text(value)
    :gsub("\\", "\\textbackslash{}")
    :gsub("([%%#$&_{}])", "\\%1")
    :gsub("%^", "\\textasciicircum{}")
    :gsub("~", "\\textasciitilde{}")
end

-- The book beside the booklet, from TTLib (TTLib/data/books.json, written by `make ttlib` from TTLib/Books/Series.lean):
-- the booklet's folder names its book. Its sheet as the booklet macros read it: the why, and the field notes with the
-- scale in TTLib's words and the equation from TTLib's catalogue (or the book's tagline). Nothing typed here.
local format_root = (PANDOC_SCRIPT_FILE or ""):match("^(.-)[\\/]?lib[\\/]format[\\/]macros%.lua$") or "."
if format_root == "" then format_root = "." end
local function ttlib_data(name)
  local f = io.open(format_root .. "/TTLib/data/" .. name, "r")
  if not f then error("macros.lua: TTLib/data/" .. name .. " is missing; run `make ttlib`") end
  local data = pandoc.json.decode(f:read("a"), false)
  f:close()
  return data
end

local function selected_book()
  if current_book then
    return current_book
  end
  local folder = path.filename(path.directory(PANDOC_STATE.input_files[1]))
  local book
  for _, b in ipairs(ttlib_data("books.json")) do
    if b.folder == folder and type(b.sheet) == "table" then book = b end
  end
  if not book then error("macros.lua: no book with a sheet for books/T-Theory/" .. folder .. " in TTLib/data/books.json") end
  local s = book.sheet
  local equation = s.line
  if type(s.equation) == "string" then
    for _, e in ipairs(ttlib_data("equations.json")) do
      if e.id == s.equation then equation = { math = e.tex } end
    end
  end
  local text = function(v) return type(v) == "string" and v or nil end
  current_book = {
    title = book.title,
    why = { prose = s.prose, the_gap = s.gap, the_solution = s.solution },
    field_notes = { g_id = s.gid, reader = s.reader, scale = s.scale, equation = equation, operator = s.operator,
      invariant = s.invariant, observable = s.observable, historical_observation = text(s.remark) },
  }
  return current_book
end

-- A field note as text; the equation, when TTLib has it, as mathematics.
local function note_latex(value)
  if type(value) == "table" and value.math then return "$" .. value.math .. "$" end
  return latex_text(value)
end
local function note_inlines(value)
  if type(value) == "table" and value.math then return { pandoc.Math("InlineMath", value.math) } end
  return { pandoc.Str(meta_text(value)) }
end

-- The span the levels cover, in decades (TTLib's `decades`, 61): the header's "61 Decades", never typed.
local function decades()
  for _, v in ipairs(ttlib_data("values.json")) do
    if v.id == "decades" then return tostring(math.floor(v.value)) end
  end
  error("macros.lua: no value `decades` in TTLib/data/values.json")
end

local function labeled_paragraph(label, value)
  local para = pandoc.Para({ pandoc.Strong({ pandoc.Str(label .. ":") }), pandoc.Space() })
  para.content:extend(note_inlines(value))
  return para
end

-- The title: a theory of anything, not of everything (the author, 3 Dec: "T -> Any, so it just is"; the chat
-- 20261122_134703, toe-or-toa): one template that takes any domain, not one rigid universe.
local function booklet_header(book)
  if FORMAT:match("latex") then
    return pandoc.List:new({ pandoc.RawBlock("latex", ([[
\begin{center}
{\LARGE\bfseries\sffamily [T]-Theory: A Universal Theory of Anything}\\[6pt]
{\large\sffamily\color{heading} One Equation.\enspace @@DECADES@@ Decades.\enspace Mind, Body, and Cosmos.}
\end{center}
\vspace{4pt}
]]):gsub("@@DECADES@@", decades())) })
  end
  return pandoc.List:new({
    pandoc.Header(1, "[T]-Theory: A Universal Theory of Anything"),
    pandoc.Para({ pandoc.Emph({ pandoc.Str("One Equation. " .. decades() .. " Decades. Mind, Body, and Cosmos.") }) }),
  })
end

local function booklet_why(book)
  local why = book.why
  if FORMAT:match("latex") then
    return pandoc.List:new({ pandoc.RawBlock("latex", string.format(
      "\\noindent\\textit{The gap:} %s\\par\\noindent\\textit{The solution:} %s\\par\\vspace{5pt}",
      latex_text(why.the_gap), latex_text(why.the_solution)
    )) })
  end
  return pandoc.List:new({
    pandoc.Para({
      pandoc.Emph({ pandoc.Str("The gap: " .. meta_text(why.the_gap) .. " ") }),
      pandoc.Emph({ pandoc.Str("The solution: " .. meta_text(why.the_solution)) }),
    }),
  })
end

local function claim_panel(block)
  if not FORMAT:match("latex") then
    return block
  end

  local columns = {}
  for _, child in ipairs(block.content) do
    if child.t == "Div" then
      table.insert(columns, pandoc.write(pandoc.Pandoc(child.content), "latex"))
    end
  end
  if #columns ~= 2 then
    error("claim-panel requires exactly two child divs")
  end

  return pandoc.RawBlock("latex", string.format([[
\noindent\colorbox{ghost}{\begin{minipage}{\dimexpr\textwidth-2\fboxsep\relax}
\vspace{4pt}
\begin{minipage}[t]{0.48\textwidth}
\color{heading}%s
\end{minipage}\hfill
\begin{minipage}[t]{0.48\textwidth}
\color{heading}%s
\end{minipage}
\vspace{3pt}
\end{minipage}}
]], columns[1], columns[2]))
end

-- The shared booklet body arrives from include.lua as a div of class booklet-body; its claim panels are laid out by
-- Div below, and the two columns start at its first section (a level-one heading).
local function booklet_body_layout(div)
  local blocks = pandoc.List:new()
  local started = false
  for _, block in ipairs(div.content) do
    if not started and block.t == "Header" and block.level == 1 and FORMAT:match("latex") then
      blocks:insert(pandoc.RawBlock("latex", "\\startcolumns"))
      started = true
    end
    blocks:insert(block)
  end
  return blocks
end

function Div(element)
  if element.classes:includes("claim-panel") then
    return claim_panel(element)
  end
  if element.classes:includes("booklet-body") then
    return booklet_body_layout(element)
  end
  return element
end

local function booklet_field_notes(book)
  local notes = book.field_notes
  if FORMAT:match("latex") then
    local function line(label, value)
      return string.format("\\texttt{\\textbf{%s:>}} %s\\\\\n", label, note_latex(value))
    end
    local identity = line("G-ID", notes.g_id) .. line("READER", notes.reader)
      .. line("SCALE", notes.scale) .. line("EQUATION", notes.equation) .. line("OPERATOR", notes.operator)
    local analysis = line("INVARIANT", notes.invariant) .. line("OBSERVABLE", notes.observable)
    return pandoc.List:new({ pandoc.RawBlock("latex", string.format([[
\finishbookletcolumns
\begin{center}\includegraphics[width=24mm]{../../lib/images/sticker/tt-sticker-t-theory-org.png}\end{center}
\vfill
\noindent\textcolor{hudline}{\rule{\textwidth}{0.35pt}}
\vspace{1pt}\noindent{\sffamily\tiny\color{hudtext}\textcolor{white}{[} FIELD NOTES / FIELD SCAN \textcolor{white}{]}\hfill\textcolor{ledorange}{[ ~ AWAITING VALIDATION ]}}\par
\vspace{2pt}\noindent\textcolor{hudline}{\rule{\textwidth}{0.25pt}}\par\vspace{2pt}
\noindent{\scriptsize\color{hudtext}\raggedright %s}\par
\vspace{3pt}\noindent\textcolor{hudline}{\rule{\textwidth}{0.25pt}}\par\vspace{2pt}
\noindent{\sffamily\tiny\color{hudtext}\textcolor{white}{[} ABDUCTING:> \textcolor{white}{]}}\par
\vspace{1pt}\noindent{\scriptsize\color{hudtext}\raggedright %s}
\vspace{2pt}\noindent\textcolor{hudline}{\rule{\textwidth}{0.35pt}}
]], identity, analysis)) })
  end
  local labels = {
    { "G-ID", "g_id" }, { "Reader", "reader" }, { "Scale", "scale" },
    { "Equation", "equation" }, { "Operator", "operator" },
    { "Invariant", "invariant" }, { "Observable", "observable" },
    { "Historical observation", "historical_observation" },
  }
  local blocks = pandoc.List:new()
  if FORMAT:match("latex") then
    blocks:insert(pandoc.RawBlock("latex", "\\finishbookletcolumns"))
    blocks:insert(pandoc.RawBlock("latex", "\\small"))
  end
  blocks:insert(pandoc.Header(2, "Field Notes"))
  for _, item in ipairs(labels) do
    if notes[item[2]] then
      blocks:insert(labeled_paragraph(item[1], notes[item[2]]))
    end
  end
  return blocks
end

-- The Sherlock HUD (ISS-169): the book's own affidavit in brief, as sherlock/report/Affidavits.lean counts it
-- (bld/usc/hud.json, written by `make -C sherlock aff`); nothing typed. Missing, it stops the build.
local hud_root = (PANDOC_SCRIPT_FILE or ""):match("^(.-)[\\/]?lib[\\/]format[\\/]macros%.lua$") or "."
if hud_root == "" then hud_root = "." end
local LABELS = { ["kernel-verified"] = "decided by Lean's kernel", ["derived-under-assumptions"] =
  "derived under stated assumptions", sourced = "sourced", interpretive = "interpretive" }

-- The book beside the booklet: books/T-Theory/<domain>/book-<domain>.md, the booklet's own folder.
local function hud_record()
  local domain = path.filename(path.directory(PANDOC_STATE.input_files[1]))
  local want = "books/T-Theory/" .. domain .. "/book-" .. domain .. ".md"
  local f = io.open(hud_root .. "/bld/usc/hud.json", "r")
  if not f then error("macros.lua: bld/usc/hud.json is missing; run `make -C sherlock aff` (the affidavits)") end
  local all = pandoc.json.decode(f:read("a"), false)
  f:close()
  for _, h in ipairs(all) do
    if h.file == want then return h end
  end
  error("macros.lua: no affidavit for " .. want .. " in bld/usc/hud.json")
end

-- "7 confirmed, 1 consistent": Lean's tally, largest first.
local function tally_text(t, names)
  local parts = {}
  for k, n in pairs(t) do parts[#parts + 1] = { k = k, n = math.floor(n) } end
  table.sort(parts, function(x, y) return x.n > y.n or (x.n == y.n and x.k < y.k) end)
  local out = {}
  for _, x in ipairs(parts) do out[#out + 1] = x.n .. " " .. ((names and names[x.k]) or x.k) end
  return table.concat(out, ", ")
end

local function hud_lines(h)
  local lines = {
    { "AFFIDAVIT", string.format("%s, frozen at %s: %d of this book's statements checked against its sources and the model.",
      h.id, h.commit or "?", math.floor(h.claims)) },
    { "VERDICTS", tally_text(h.verdicts) .. "." },
    { "DECIDED", tally_text(h.labels, LABELS) .. "." },
  }
  local open = h.open or {}
  lines[#lines + 1] = { "OPEN", #open == 0 and "nothing open." or (table.concat(open, ", ") ..
    (#open == 1 and " is still open (see the affidavit)." or " are still open (see the affidavit).")) }
  if h.fixed and h.fixed > 0 then lines[#lines + 1] = { "FIXED", math.floor(h.fixed) .. " found and fixed in the text." } end
  local preds = h.predictions or {}
  if #preds == 0 then
    lines[#lines + 1] = { "PREDICTS", "none recorded in this affidavit." }
  else
    for _, p in ipairs(preds) do
      lines[#lines + 1] = { "PREDICTS", p.id .. ": " .. p.predicts .. (p.falsifiedIf and ("; falsified if " .. p.falsifiedIf) or "") .. "." }
    end
  end
  lines[#lines + 1] = { "MORIARTY", "Does this sheet claim more than its affidavit establishes?" }
  return lines
end

local function booklet_evidence_audit(book)
  local h = hud_record()
  local lines = hud_lines(h)
  if FORMAT:match("latex") then
    local body = {}
    for _, l in ipairs(lines) do
      body[#body + 1] = "  @@TEXTTT@@{" .. l[1] .. ":>} " .. latex_text(l[2]) .. "\\\\"
    end
    local layout = string.format([[
\par\vspace{4pt}\noindent\textcolor{hudline}{\rule{\textwidth}{0.35pt}}
\vspace{1pt}\noindent{\sffamily\tiny\color{hudtext}\textcolor{white}{[} SHERLOCK / EVIDENCE AUDIT \textcolor{white}{]}}\par
\vspace{2pt}\noindent{\scriptsize\color{hudtext}\raggedright
%s}
\vspace{2pt}\noindent\textcolor{hudline}{\rule{\textwidth}{0.35pt}}
]], table.concat(body, "\n"))
    layout = layout:gsub("@@TEXTTT@@", string.char(92) .. "texttt")
    return pandoc.List:new({ pandoc.RawBlock("latex", layout) })
  end
  local blocks = pandoc.List:new({ pandoc.Header(2, "Sherlock / Evidence Audit") })
  for _, l in ipairs(lines) do
    local label = l[1]:sub(1, 1) .. l[1]:sub(2):lower()
    blocks:insert(labeled_paragraph(label, l[2]))
  end
  return blocks
end

function Para(element)
  local text = single_text(element)
  if not text then
    return element
  end

  if text:match("^{{Add[PFS]%a+%s") or text:match("^{{BookletBody") then
    error("macros.lua: " .. text .. " is include.lua's: list lib/format/include.lua first among the filters")
  end

  local set = text:match("^{{ReadingSet%s+(.+)}}$")
  if set then
    return reading_set(set)
  end

  -- {{Scene id | where | what}}: a scene the Soma Machine should show, stated where the science is; a requirement and
  -- its check in one (Sherlock collects every tag, `make -C sherlock scenes`, against registry/scenes.yaml). Printed
  -- as a note: where in the machine, and what to see there.
  local scene_id, scene_where, scene_what = text:match("^{{Scene%s+([%w%-]+)%s*|%s*(.-)%s*|%s*(.-)%s*}}$")
  if scene_id then
    local note = pandoc.read("**In the Soma Machine** (" .. scene_where .. "): " .. scene_what, "markdown").blocks
    return pandoc.Div({ pandoc.BlockQuote(note) }, pandoc.Attr("scene-" .. scene_id, { "usm-scene" }))
  end
  if text:match("^{{Scene") then
    error("macros.lua: a Scene tag is {{Scene id | where | what}}: " .. text)
  end

  -- {{Spine}}: the cosmos book's spine, gravity against the grammar level by level (TTLib/data/spine.json, from
  -- TTLib.Books.AstrophysicsCosmology.Spine; equations from equations.json, level names from levels.json). The
  -- verdicts' counts are computed here from the same data. Nothing typed.
  if text == "{{Spine}}" then
    local eqs, names = {}, {}
    for _, e in ipairs(ttlib_data("equations.json")) do eqs[e.id] = e.tex end
    for _, l in ipairs(ttlib_data("levels.json")) do names[l.id] = string.format("level %d %s", math.floor(l.coordinate), l.name) end
    local function maths(ids)
      local out = pandoc.List:new()
      for i, id in ipairs(ids) do
        if not eqs[id] then error("macros.lua: {{Spine}} names an equation TTLib does not hold: " .. id) end
        if i > 1 then out:insert(pandoc.LineBreak()) end
        out:insert(pandoc.Math("InlineMath", eqs[id]))
      end
      if #out == 0 then out:insert(pandoc.Str("—")) end
      return { pandoc.Plain(out) }
    end
    local rows, counts, order = {}, {}, { "native", "borrowed", "held", "refuted", "open" }
    for _, r in ipairs(ttlib_data("spine.json")) do
      counts[r.verdict] = (counts[r.verdict] or 0) + 1
      local where = pandoc.List:new({ pandoc.Strong(pandoc.Str(names[r.level] or r.level)), pandoc.LineBreak(),
        pandoc.Str(r.aspect) })
      local verdict = pandoc.List:new({ pandoc.Strong(pandoc.Str(r.verdict)), pandoc.LineBreak(), pandoc.Emph(pandoc.Str(r.note)) })
      for _, b in ipairs(r.backing) do
        verdict:insert(pandoc.LineBreak())
        verdict:insert(pandoc.Code(b))
      end
      rows[#rows + 1] = { { pandoc.Plain(where) }, maths(r.standard), maths(r.grammar), { pandoc.Plain(verdict) } }
    end
    local header = { { pandoc.Plain(pandoc.Str("Level and aspect")) }, { pandoc.Plain(pandoc.Str("Standard physics")) },
      { pandoc.Plain(pandoc.Str("The grammar")) }, { pandoc.Plain(pandoc.Str("Verdict")) } }
    local simple = pandoc.SimpleTable({}, { "AlignLeft", "AlignLeft", "AlignLeft", "AlignLeft" }, { 0.2, 0.3, 0.2, 0.3 },
      header, rows)
    local parts = {}
    for _, v in ipairs(order) do parts[#parts + 1] = v .. " " .. (counts[v] or 0) end
    local tally = pandoc.Para({ pandoc.Emph(pandoc.Str("The verdicts, counted from the same data: " ..
      table.concat(parts, ", ") .. ".")) })
    return { pandoc.utils.from_simple_table(simple), tally }
  end

  if text == "{{AddPage}}" then
    if FORMAT:match("latex") then
      return pandoc.RawBlock("latex", "\\clearpage")
    end
    if FORMAT:match("html") then
      return pandoc.RawBlock("html", '<div class="page-break"></div>')
    end
    return pandoc.Div({}, pandoc.Attr("", { "page-break" }))
  end

  local pdf, placement = text:match("^{{AddPDF%s+([^%s}]+)%s*(%S*)}}$")
  if pdf then
    if placement ~= "" and placement ~= "recto" then
      error("AddPDF placement must be recto when specified")
    end
    return insert_pdf(pdf, placement == "recto")
  end

  local booklet, booklet_placement = text:match("^{{AddBooklet%s+([^%s}]+)%s*(%S*)}}$")
  if booklet then
    if booklet_placement ~= "" and booklet_placement ~= "recto" then
      error("AddBooklet placement must be recto when specified")
    end
    return insert_pdf(booklet, booklet_placement == "recto")
  end

  if text == "{{BookletHeader}}" then
    return booklet_header(selected_book())
  end

  if text == "{{BookletWhy}}" then
    return booklet_why(selected_book())
  end

  if text == "{{BookletFieldNotes}}" then
    return booklet_field_notes(selected_book())
  end

  if text == "{{BookletEvidenceAudit}}" then
    return booklet_evidence_audit(selected_book())
  end

  return element
end

function Str(element)
  local format = FORMAT:match("html") and "html" or FORMAT:match("latex") and "latex"
  local replacement = replacements[element.text]

  if replacement and format then
    return pandoc.RawInline(format, replacement[format])
  end

  return element
end
