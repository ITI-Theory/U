-- model.lua: the Lean model's states, laid out from its export (ISS-136, ISS-141).
--
-- `lake env lean TTheory/Export.lean` (`make -C sherlock export`) writes bld/usc/model.json: every claim
-- with its computed state, every ledger with its rows' labels and verdicts. The metadata field
-- `model-data` names that file. Nothing here computes a state or types a count: every number is the
-- export's.
--
--   ::: {.model-totals modules="TTheory.P,TTheory.SH1"} :::
--       one paragraph: how many claims, and how many in each state (modules: name prefixes, optional)
--   ::: {.model-labels} :::
--       a table, one row per document's ledger: its rows by verdict
--   ::: {.model-ledger ledger="TTheory.Books.Physics.ledger"} :::
--       one ledger, row by row: the labels, the model's state, the verdict
--   ::: {.model-refuted modules="TTheory.P"} :::
--       the refuted and inconsistent claims, each with its words
--
-- A state is a name (it may hold module names such as TTheory.P2.Record), so it is set as code: the
-- programme-refs filter, which runs later, must not read "P2" in it as a citation.

local data, by_name, missing = nil, {}, nil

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

-- A ledger's document, from its module: TTheory.Books.Physics -> Physics.
local function document(l)
  local m = (l.at and type(l.at.module) == "string") and l.at.module or l.name
  return (m:gsub("^TTheory%.Books%.", ""):gsub("^TTheory%.", ""))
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

local RENDER = { ["model-totals"] = totals, ["model-labels"] = labels, ["model-ledger"] = ledger,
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
