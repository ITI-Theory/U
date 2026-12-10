-- model.lua: the Lean model's states, laid out from its export (ISS-136, ISS-141).
--
-- `lake env lean TTLib/Tools/Export.lean` (`make -C sherlock export`) writes bld/usc/model.json: every claim
-- with its computed state, every ledger with its rows' labels and verdicts. The metadata field
-- `model-data` names that file. Nothing here computes a state or types a count: every number is the
-- export's.
--
--   ::: {.model-totals modules="TTLib.P,TTLib.Papers.SH1"} :::
--       one paragraph: how many claims, and how many in each state (modules: name prefixes, optional)
--   ::: {.model-labels} :::
--       a table, one row per document's ledger: its rows by verdict
--   ::: {.model-ledger ledger="TTLib.Books.Physics.ledger"} :::
--       one ledger, row by row: the labels, the model's state, the verdict
--   ::: {.model-refuted modules="TTLib.P"} :::
--       the refuted and inconsistent claims, each with its words
--   ::: {.model-side ledger="TTLib.Books.Physics.ledger"} :::  (or the metadata side-ledger)
--       side by side (ISS-136 (c)): each row's line in the document, and its claim's Lean with its state
--       and verdict; needs `model-spans` (bld/usc/spans.json) and the sources at their paths
--
-- A state is a name (it may hold module names such as TTLib.Papers.P2.Record), so it is set as code: the
-- programme-refs filter, which runs later, must not read "P2" in it as a citation.

local data, by_name, missing, spans, side_ledger = nil, {}, nil, nil, nil

local function load(meta)
  local path = meta["model-data"] and pandoc.utils.stringify(meta["model-data"])
  if not path then return end
  local f = io.open(path, "r")
  if not f then
    -- A book builds without the model: the place shows what is missing, and the build says so.
    missing = path
    io.stderr:write("model.lua: no export at " .. path .. " (run: make -C sherlock export)\n")
    return
  end
  data = pandoc.json.decode(f:read("a"), false)
  f:close()
  for _, c in ipairs(data.claims) do by_name[c.name] = c end
  side_ledger = meta["side-ledger"] and pandoc.utils.stringify(meta["side-ledger"])
  local sp = meta["model-spans"] and pandoc.utils.stringify(meta["model-spans"])
  local g = sp and io.open(sp, "r")
  if g then
    spans = pandoc.json.decode(g:read("a"), false)
    g:close()
  end
end

local function need()
  if not data and not missing then
    error("model.lua: a model div needs the metadata field model-data")
  end
end

local function inlines(text)
  local doc = pandoc.read(text, "markdown-smart")
  if #doc.blocks == 0 then return pandoc.Inlines {} end
  return doc.blocks[1].content or pandoc.Inlines { pandoc.Str(text) }
end

local function int(x) return string.format("%d", x) end

local function module_of(c)
  return (c.at and type(c.at.module) == "string") and c.at.module or ""
end

local function prefixes(div)
  local out = {}
  for p in (div.attributes["modules"] or ""):gmatch("[^,%s]+") do out[#out + 1] = p end
  return out
end

local function wanted(c, ps)
  if #ps == 0 then return true end
  local m = module_of(c)
  for _, p in ipairs(ps) do
    if m:sub(1, #p) == p then return true end
  end
  return false
end

local STATES = { "kernel-verified", "derived under assumptions", "frontier", "open", "refuted",
                 "inconsistent" }

local function totals(div)
  need()
  local ps, n, k = prefixes(div), 0, { 0, 0, 0, 0, 0, 0 }
  for _, c in ipairs(data.claims) do
    if wanted(c, ps) then
      n = n + 1
      k[c.k + 1] = k[c.k + 1] + 1
    end
  end
  local parts = {}
  for i, s in ipairs(STATES) do parts[#parts + 1] = int(k[i]) .. " " .. s end
  return pandoc.Blocks { pandoc.Para(inlines(int(n) .. " claims: " .. table.concat(parts, ", ") .. ".")) }
end

local VERDICTS = { "agrees", "understated", "unrecorded", "UNBACKED", "CONTRADICTED" }

-- A ledger's document, from its module: TTLib.Books.Physics -> Physics.
local function document(l)
  local m = (l.at and type(l.at.module) == "string") and l.at.module or l.name
  return (m:gsub("^TTLib%.Books%.", ""):gsub("^TTLib%.Papers%.", ""):gsub("^TTLib%.Chapters%.", "")
    :gsub("^TTLib%.Machine%.", ""):gsub("^TTLib%.", ""))
end

local function cells(values)
  local row = {}
  for _, v in ipairs(values) do row[#row + 1] = { pandoc.Plain(inlines(v)) } end
  return row
end

-- Relative widths, so a cell wraps (code breaks at . - : by breakable-tokens.lua) inside the page.
local function table_of(headers, rows, widths)
  local aligns = {}
  for i = 1, #headers do aligns[i] = pandoc.AlignDefault end
  return pandoc.utils.from_simple_table(pandoc.SimpleTable({}, aligns, widths, cells(headers), rows))
end

local function labels(div)
  need()
  local rows = {}
  local sum = { 0, 0, 0, 0, 0 }
  for _, l in ipairs(data.ledgers) do
    local k = { 0, 0, 0, 0, 0 }
    for _, r in ipairs(l.rows) do
      for i, v in ipairs(VERDICTS) do
        if r.verdict == v then k[i] = k[i] + 1; sum[i] = sum[i] + 1 end
      end
    end
    rows[#rows + 1] = cells { document(l), int(#l.rows), int(k[1]), int(k[2]), int(k[3]), int(k[4]),
                              int(k[5]) }
  end
  local n = sum[1] + sum[2] + sum[3] + sum[4] + sum[5]
  rows[#rows + 1] = cells { "**All**", int(n), int(sum[1]), int(sum[2]), int(sum[3]), int(sum[4]),
                            int(sum[5]) }
  return pandoc.Blocks { table_of({ "Document", "Rows", "Agree", "Understated", "Unrecorded",
                                    "Unbacked", "Contradicted" }, rows,
                                  { 0.22, 0.09, 0.09, 0.14, 0.14, 0.13, 0.15 }) }
end

local function ledger(div)
  need()
  local name = div.attributes["ledger"]
  for _, l in ipairs(data.ledgers) do
    if l.name == name then
      local rows = {}
      for _, r in ipairs(l.rows) do
        local c = by_name[r.claim] or {}
        rows[#rows + 1] = cells { "`" .. r.id .. "`", table.concat(r.labels, ", "),
                                  "`" .. (c.state or "?") .. "`", r.verdict }
      end
      return pandoc.Blocks { table_of({ "Row", "Labelled", "The model", "Verdict" }, rows,
                                      { 0.25, 0.25, 0.33, 0.15 }) }
    end
  end
  error("model.lua: no ledger " .. tostring(name) .. " in the export")
end

local function refuted(div)
  need()
  local ps, items = prefixes(div), {}
  for _, c in ipairs(data.claims) do
    if wanted(c, ps) and c.k >= 4 then
      local line = pandoc.Inlines { pandoc.Code(c.id), pandoc.Str(":"), pandoc.Space() }
      line:extend(inlines(c.text))
      line:extend { pandoc.Space(), pandoc.Str("("), pandoc.Code(c.state), pandoc.Str(")") }
      items[#items + 1] = { pandoc.Plain(line) }
    end
  end
  if #items == 0 then return pandoc.Blocks { pandoc.Para(inlines("None.")) } end
  return pandoc.Blocks { pandoc.BulletList(items) }
end

local function absent()
  return pandoc.Blocks { pandoc.Para { pandoc.Emph { pandoc.Str("The model's export was not built for this "
    .. "copy (make -C sherlock export).") } } }
end

local files = {}
local function lines_of(path)
  if files[path] == nil then
    local f = io.open(path, "r")
    local t = {}
    if f then
      for l in f:lines() do t[#t + 1] = l end
      f:close()
    end
    files[path] = t
  end
  return files[path]
end

-- The claim's Lean: its declaration and what follows it (its witness), up to the next declaration.
local function lean_of(c)
  if not (c.at and type(c.at.file) == "string" and c.at.line) then return "" end
  local L, out = lines_of(c.at.file), {}
  local i = math.floor(c.at.line)
  while i <= #L and #out < 30 do
    local l = L[i]
    if #out > 0 and (l:match("^def ") or l:match("^opaque ") or l:match("^/%-%-") or l:match("^end ")) then break end
    out[#out + 1] = l
    i = i + 1
  end
  while #out > 0 and out[#out]:match("^%s*$") do out[#out] = nil end
  return table.concat(out, "\n")
end

local function side(div)
  need()
  local name = div.attributes["ledger"] or side_ledger
  if not spans then error("model.lua: .model-side needs the metadata field model-spans") end
  local at = {}
  for _, s in ipairs(spans.spans) do
    if s.ledger == name then at[math.floor(s.row)] = s end
  end
  for _, l in ipairs(data.ledgers) do
    if l.name == name then
      local rows = {}
      for i, r in ipairs(l.rows) do
        local c = by_name[r.claim] or {}
        local s = at[i]
        local text = s and (lines_of(s.file)[math.floor(s.line)] or "") or ""
        text = text:gsub("^%s*|", ""):gsub("|%s*$", ""):gsub("%s*|%s*", " · ")
        local where = s and (s.file .. ":" .. string.format("%d", s.line)) or "?"
        local left = pandoc.Blocks { pandoc.Para(inlines(text)),
                                     pandoc.Para { pandoc.Emph { pandoc.Str(where) } } }
        local head = pandoc.Para { pandoc.Code(r.id), pandoc.Str(":"), pandoc.Space(),
                                   pandoc.Strong { pandoc.Str(r.verdict) }, pandoc.Space(),
                                   pandoc.Str("(labelled " .. table.concat(r.labels, ", ") .. "; the model:"),
                                   pandoc.Space(), pandoc.Code(c.state or "?"), pandoc.Str(")") }
        local right = pandoc.Blocks { head, pandoc.CodeBlock(lean_of(c), pandoc.Attr("", { "lean" })) }
        rows[#rows + 1] = { left, right }
      end
      local aligns, widths = { pandoc.AlignDefault, pandoc.AlignDefault }, { 0.45, 0.55 }
      local headers = { { pandoc.Plain { pandoc.Str("The document") } }, { pandoc.Plain { pandoc.Str("The model") } } }
      return pandoc.Blocks { pandoc.utils.from_simple_table(pandoc.SimpleTable({}, aligns, widths, headers, rows)) }
    end
  end
  error("model.lua: no ledger " .. tostring(name) .. " in the export")
end

-- The side-by-side pages, one per ledger: <document>.html, linked from an index.
local function side_index()
  need()
  local items = {}
  for _, l in ipairs(data.ledgers) do
    local doc = document(l)
    items[#items + 1] = { pandoc.Plain { pandoc.Link(doc, doc .. ".html"),
                                         pandoc.Str(" (" .. string.format("%d", #l.rows) .. " rows)") } }
  end
  return pandoc.Blocks { pandoc.BulletList(items) }
end

local RENDER = { ["model-side-index"] = side_index, ["model-side"] = side, ["model-totals"] = totals, ["model-labels"] = labels, ["model-ledger"] = ledger,
                 ["model-refuted"] = refuted }

return {
  { Meta = function(meta) load(meta) end },
  { Div = function(div)
      for cls, f in pairs(RENDER) do
        if div.classes:includes(cls) then
          need()
          if missing then return absent() end
          return f(div)
        end
      end
    end },
}
