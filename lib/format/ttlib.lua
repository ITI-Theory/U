-- ttlib.lua (ISS-141, TTLib): an equation cited by id, printed from the model.
--
--   {{Eq hopfield-energy}}
--   {{Eq hopfield-energy | case=no-bias; where=none}}
--   {{Eq master-helmholtz | tag=1; punct=","; where="where $k$ is the scale's wavenumber."}}
--   {{Eq enclosed-mass | label=eq:dark-orbit-mass; punct="."; where=none}}
--   ... the energy {{Eq hopfield-energy}} models ...      (inside a sentence or a table: the equation alone)
--
-- The equation's LaTeX and its default "where ..." text come from TTLib (TTLib/data/equations.json, the library's
-- published data, written by `make ttlib`). Parameters: `case` prints a special case
-- instead; `where` replaces the default text (Sherlock reads the two against each other), `where=none` drops
-- it; `tag` numbers the display; `label` gives it a pandoc-crossref label (`eq:...`, so `@eq:...` still refers to
-- it and crossref numbers it: this filter runs before pandoc-crossref); `punct` ends it with the sentence's comma or
-- full stop. Alone in its paragraph
-- the macro is a display with its text; inside a sentence or a table cell, the equation inline. Nothing is copied into the source:
-- an unknown id, or the export missing, stops the build.

local root = (PANDOC_SCRIPT_FILE or ""):match("^(.-)[\\/]?lib[\\/]format[\\/]ttlib%.lua$") or "."
if root == "" then root = "." end
local catalogue

local function load()
  if catalogue then return catalogue end
  local path = root .. "/TTLib/data/equations.json"
  local f = io.open(path, "r")
  if not f then error("ttlib.lua: " .. path .. " is missing; run `make ttlib` (the TTLib equations' export)") end
  local list = pandoc.json.decode(f:read("a"), false)
  f:close()
  catalogue = {}
  for _, e in ipairs(list) do catalogue[e.id] = e end
  return catalogue
end

-- `id | key=value; key="value with; and spaces"`
local function parse(body)
  local id, rest = body:match("^%s*Eq%s+([%w%-%.]+)%s*(.-)%s*$")
  if not id then error("ttlib.lua: cannot read the macro {{" .. body .. "}}") end
  local params = {}
  rest = rest:gsub("^|%s*", "")
  local i = 1
  while i <= #rest do
    local k, j = rest:match("^%s*([%w%-]+)%s*=%s*()", i)
    if not k then break end
    local v
    if rest:sub(j, j) == '"' then
      local close = rest:find('"', j + 1, true)
      if not close then error("ttlib.lua: an unclosed quote in {{" .. body .. "}}") end
      v, i = rest:sub(j + 1, close - 1), close + 1
    else
      local stop = rest:find(";", j, true) or (#rest + 1)
      v, i = rest:sub(j, stop - 1):gsub("%s+$", ""), stop
    end
    params[k] = v
    i = (rest:find("[^;%s]", i)) or (#rest + 1)
  end
  return id, params
end

local function inlines(markdown)
  local doc = pandoc.read(markdown, "markdown+tex_math_dollars")
  return doc.blocks[1] and doc.blocks[1].content or pandoc.Inlines {}
end

local function lookup(body)
  local id, p = parse(body)
  local e = load()[id]
  if not e then error("ttlib.lua: no equation `" .. id .. "` in TTLib (TTLib/data/equations.json)") end
  local tex = e.tex
  if p.case then
    local found
    for _, c in ipairs(e.cases) do if c.id == p.case then found = c end end
    if not found then error("ttlib.lua: `" .. id .. "` has no case `" .. p.case .. "`") end
    tex = found.tex
  end
  if p.punct then tex = tex .. p.punct end
  return e, p, tex
end

-- A displayed equation's link target (ISS-168): an empty anchor `eq-<id>` just before it (`eq-<id>-2` for a second
-- display of the same id), so a link lands on it: an id in HTML, a named destination in the PDF (\hypertarget;
-- `book.pdf#nameddest=eq-<id>`).
local anchors = {}
local function anchor(id)
  anchors[id] = (anchors[id] or 0) + 1
  local name = "eq-" .. id .. (anchors[id] > 1 and ("-" .. anchors[id]) or "")
  return name
end

local function render(body)
  local e, p, tex = lookup(body)
  if p.tag then tex = tex .. " \\tag{" .. p.tag .. "}" end
  local name = anchor(e.id)
  local display = { pandoc.Math("DisplayMath", tex) }
  if p.label then
    if not p.label:match("^eq:[%w%-]+$") then error("ttlib.lua: {{Eq " .. e.id .. "}}: a label is `eq:...`, not `" .. p.label .. "`") end
    if p.tag then error("ttlib.lua: {{Eq " .. e.id .. "}}: `tag` or `label`, not both (crossref numbers a labelled display)") end
    display = { display[1], pandoc.Space(), pandoc.Str("{#" .. p.label .. "}") }
  end
  -- in LaTeX inside the equation's own paragraph (a block of its own would add an empty line above it)
  local blocks
  if FORMAT:match("latex") then
    table.insert(display, 1, pandoc.RawInline("latex", "\\hypertarget{" .. name .. "}{}"))
    blocks = { pandoc.Para(display) }
  else
    blocks = { pandoc.Div({}, pandoc.Attr(name)), pandoc.Para(display) }
  end
  local where = p.where or e.where
  if where ~= "none" and where ~= "" then blocks[#blocks + 1] = pandoc.Para(inlines(where)) end
  return blocks
end

-- {{Val id | form=word|Word|Title|digits}}: a count from TTLib (TTLib/data/values.json), never typed.
local values
local function value(body)
  if not values then
    local f = io.open(root .. "/TTLib/data/values.json", "r")
    if not f then error("ttlib.lua: TTLib/data/values.json is missing; run `make ttlib`") end
    values = {}
    for _, v in ipairs(pandoc.json.decode(f:read("a"), false)) do values[v.id] = v end
    f:close()
  end
  local id = body:match("^%s*Val%s+([%w%-%.]+)")
  local form = body:match("form%s*=%s*(%w+)") or "digits"
  local v = values[id]
  if not v then error("ttlib.lua: no value `" .. tostring(id) .. "` in TTLib (TTLib/data/values.json)") end
  if form == "word" then return v.word elseif form == "Word" then return v.Word elseif form == "Title" then return v.Title end
  return tostring(math.floor(v.value))
end

-- {{When id | form=month|day|year}}: a dated event of the programme's history from TTLib (TTLib/data/history.json,
-- TTLib/History.lean: each with its evidence, checked by Lean), never typed: "October 2026", "11 October 2026", "2026".
local history
local MONTHS = {"January", "February", "March", "April", "May", "June", "July", "August", "September", "October",
  "November", "December"}
local function when(body)
  if not history then
    local f = io.open(root .. "/TTLib/data/history.json", "r")
    if not f then error("ttlib.lua: TTLib/data/history.json is missing; run `make ttlib`") end
    history = {}
    for _, e in ipairs(pandoc.json.decode(f:read("a"), false)) do history[e.id] = e end
    f:close()
  end
  local id = body:match("^%s*When%s+([%w%-%.]+)")
  local form = body:match("form%s*=%s*(%w+)") or "month"
  local e = history[id]
  if not e then error("ttlib.lua: no event `" .. tostring(id) .. "` in TTLib (TTLib/data/history.json)") end
  local month = MONTHS[math.floor(e.month)]
  if form == "year" then return tostring(math.floor(e.year)) end
  if form == "day" then return string.format("%d %s %d", math.floor(e.day), month, math.floor(e.year)) end
  return string.format("%s %d", month, math.floor(e.year))
end

-- {{Level id | form=coordinate|name|code}}: a level of the dial from TTLib (TTLib/data/levels.json, the universal
-- model's order, TTLib/Concepts/Levels.lean): its position σ by default, never typed.
local levels
local function level(body)
  if not levels then
    local f = io.open(root .. "/TTLib/data/levels.json", "r")
    if not f then error("ttlib.lua: TTLib/data/levels.json is missing; run `make ttlib`") end
    levels = {}
    for _, l in ipairs(pandoc.json.decode(f:read("a"), false)) do levels[l.id] = l end
    f:close()
  end
  local id = body:match("^%s*Level%s+([%w%-%.]+)")
  local form = body:match("form%s*=%s*(%w+)") or "coordinate"
  local l = levels[id]
  if not l then error("ttlib.lua: no level `" .. tostring(id) .. "` in TTLib (TTLib/data/levels.json)") end
  if form == "name" then return l.name elseif form == "code" then return l.code end
  return tostring(math.floor(l.coordinate))
end

-- A level's link target (ISS-168): `level-<id>`, once per document: on its item of the `{{Levels}}` dial if the
-- document has one, else at its first `{{Level id}}` (sherlock/report/TTLibIndex.lean decides the same).
local level_done = {}
local function level_anchor(id)
  if level_done[id] then return nil end
  level_done[id] = true
  return "level-" .. id
end
local function target(name)
  if FORMAT:match("latex") then return pandoc.RawInline("latex", "\\protect\\hypertarget{" .. name .. "}{}") end
  return pandoc.Span({}, pandoc.Attr(name))
end

-- {{Book folder | form=title|number|gid|gid_name|gid_term|reader|placement|scale}}: a book of the series from TTLib (TTLib/data/books.json,
-- TTLib/Books/Series.lean), named by its folder under books/T-Theory; its title by default, never typed.
local books
local function book(body)
  if not books then
    local f = io.open(root .. "/TTLib/data/books.json", "r")
    if not f then error("ttlib.lua: TTLib/data/books.json is missing; run `make ttlib`") end
    books = {}
    for _, b in ipairs(pandoc.json.decode(f:read("a"), false)) do books[b.folder] = b end
    f:close()
  end
  local folder = body:match("^%s*Book%s+([%w%-]+)")
  local form = body:match("form%s*=%s*([%w_]+)") or "title"
  local b = books[folder]
  if not b then error("ttlib.lua: no book in folder `" .. tostring(folder) .. "` in TTLib (TTLib/data/books.json)") end
  if form == "title" then return b.title end
  if form == "number" then return tostring(math.floor(b.number)) end
  local value = type(b.sheet) == "table" and b.sheet[form]
  if type(value) ~= "string" then error("ttlib.lua: book `" .. folder .. "` has no sheet field `" .. form .. "`") end
  return value
end

-- {{Levels}}, alone in its paragraph: the whole dial, one item per level in TTLib's order, each with its name,
-- substrate, length and response time as powers of ten (TTLib.Levels.extents), and what that time is the time of.
-- {{Levels | form=brief}}: the name, length and time only (the cheat sheets, four pages).
local function levels_map(brief)
  level("Level quantum-foam")
  local order = {}
  for _, l in pairs(levels) do order[#order + 1] = l end
  table.sort(order, function(a, b) return a.coordinate < b.coordinate end)
  local items = {}
  for _, l in ipairs(order) do
    local lo, hi, r = math.floor(l.length_lo), math.floor(l.length_hi), math.floor(l.response)
    local len = lo == hi and string.format("10^{%d}", lo) or string.format("10^{%d}\\text{--}10^{%d}", lo, hi)
    local item = pandoc.Inlines { target(level_anchor(l.id)),
      pandoc.Strong { pandoc.Math("InlineMath", string.format("\\sigma\\;%d", math.floor(l.coordinate))) },
      pandoc.Space(), pandoc.Str(l.name), pandoc.Space(), pandoc.Str("—"), pandoc.Space() }
    if not brief then item:extend { pandoc.Str(l.substrate .. ";"), pandoc.Space() } end
    item:extend { pandoc.Math("InlineMath", "\\ell \\sim " .. len .. "\\,\\mathrm{m}"), pandoc.Str(","), pandoc.Space(),
      pandoc.Math("InlineMath", string.format("\\tau \\sim 10^{%d}\\,\\mathrm{s}", r)) }
    if not brief then item:extend { pandoc.Str(","), pandoc.Space(), pandoc.Str(l.basis) } end
    items[#items + 1] = { pandoc.Plain(item) }
  end
  return { pandoc.BulletList(items) }
end

-- {{Doors}}, alone in its paragraph: the Gateway's doors (TTLib/Books/Doors.lean, gateway-doors.json), volume by
-- volume: each domain book with its reader, its question and its equation (or its tagline). Computed from the books'
-- sheets, so a sheet changed is a door changed.
local function doors_map()
  local f = io.open(root .. "/TTLib/data/gateway-doors.json", "r")
  if not f then error("ttlib.lua: TTLib/data/gateway-doors.json is missing; run `make ttlib`") end
  local d = pandoc.json.decode(f:read("a"), false)
  f:close()
  local blocks, items, volume = {}, nil, nil
  for _, door in ipairs(d.walk) do
    if door.volume ~= volume then
      if items then blocks[#blocks + 1] = pandoc.BulletList(items) end
      volume, items = door.volume, {}
      blocks[#blocks + 1] = pandoc.Para { pandoc.Strong(pandoc.Inlines(door.volume_title)) }
    end
    local item = pandoc.Inlines { pandoc.Strong(pandoc.Inlines(string.format("Book %d · %s", math.floor(door.number), door.title))),
      pandoc.Str(","), pandoc.Space(), pandoc.Str("for"), pandoc.Space(), pandoc.Str("the"), pandoc.Space() }
    item:extend(pandoc.Inlines((door.reader:gsub("^[Tt]he ", ""))))
    item:extend { pandoc.Str("."), pandoc.Space() }
    item:extend(pandoc.read(door.question, "markdown+tex_math_dollars").blocks[1].content)
    if door.equation ~= pandoc.json.null and door.equation then
      local _, _, tex = lookup("Eq " .. door.equation)
      item:extend { pandoc.Space(), pandoc.Str("Its"), pandoc.Space(), pandoc.Str("equation:"), pandoc.Space(),
        pandoc.Math("InlineMath", tex), pandoc.Str(".") }
    elseif door.line ~= pandoc.json.null and door.line then
      item:extend { pandoc.Space(), pandoc.Emph(pandoc.Inlines(door.line)) }
    end
    items[#items + 1] = { pandoc.Plain(item) }
  end
  if items then blocks[#blocks + 1] = pandoc.BulletList(items) end
  return blocks
end

local function macro_of(para)
  if #para.content == 1 and para.content[1].t == "RawInline" and para.content[1].format == "ttlib" then
    return (para.content[1].text:match("^{{(.*)}}$"))
  end
  local text = pandoc.utils.stringify(para)
  return text:match("^%s*{{%s*(Eq%s.-)}}%s*$")
end

-- {{Claim id}}: a key claim of what [T]-Theory is (TTLib.Programme, programme.json), in its own words;
-- {{Claim id | form=title}} its title; {{Claim id | form=label}} its state, the model's (bld/usc/model.json, `make -C
-- sherlock export`), in the evidence labels' words. An unknown id, or the data missing, stops the build.
local programme, states
local function claim(body)
  local id = body:match("^%s*Claim%s+([%w%-]+)")
  local form = body:match("form%s*=%s*([%w]+)") or "text"
  if not programme then
    local f = io.open(root .. "/TTLib/data/programme.json", "r")
    if not f then error("ttlib.lua: TTLib/data/programme.json is missing; run `make ttlib`") end
    programme = pandoc.json.decode(f:read("a"), false)
    f:close()
  end
  local key
  for _, k in ipairs(programme.keys) do if k.id == id then key = k end end
  if not key then error("ttlib.lua: {{Claim " .. tostring(id) .. "}}: no such key claim in TTLib.Programme") end
  if form == "title" then return key.title end
  if form == "label" then
    if not states then
      states = {}
      local f = io.open(root .. "/bld/usc/model.json", "r")
      if not f then error("ttlib.lua: {{Claim " .. id .. " | form=label}} needs bld/usc/model.json (make -C sherlock export)") end
      for _, c in ipairs(pandoc.json.decode(f:read("a"), false).claims) do states[c.id] = c.state end
      f:close()
    end
    local st = states[key.claim] or error("ttlib.lua: no state for " .. key.claim .. " in bld/usc/model.json")
    if st:match("^kernel%-verified") then return "proved in Lean" end
    if st:match("^derived") then return "derived under assumptions" end
    if st:match("^refuted") then return "refuted" end
    return "open"
  end
  return key.text
end

-- The symbol in running text (TTLib.Media; the author, 11 Dec 2026): `[T]` set in the mark's face, IBM Plex Serif,
-- medium weight; the rest of the name in the body's. Headings (titles, running heads), code and maths keep it plain;
-- the source stays `[T]-Theory`. The symbol's text is TTLib's (TTLib/data/media.json).
local function symbol()
  local path = root .. "/TTLib/data/media.json"
  local f = io.open(path, "r")
  if not f then error("ttlib.lua: " .. path .. " is missing; run `make ttlib` (TTLib.Media's export)") end
  local m = pandoc.json.decode(f:read("a"), false)
  f:close()
  return m.marks.symbol
end

local function mark(sym)
  if FORMAT:match("latex") or FORMAT:match("pdf") then
    -- self-contained: no template needs a definition; plain where fontspec is absent
    return pandoc.RawInline("latex", "\\ifdefined\\fontspec{\\fontspec{IBMPlexSerif-Medium}[Extension=.otf]\\relax "
      .. sym .. "}\\else " .. sym .. "\\fi{}")
  end
  if FORMAT:match("html") then return pandoc.Span(pandoc.Str(sym), pandoc.Attr("", { "tt-mark" })) end
  return pandoc.Str(sym)
end

local function style_marks(blocks)
  local sym = symbol()
  local str = { Str = function(el)
    local s = el.text
    if not s:find(sym, 1, true) then return nil end
    local out, i = pandoc.Inlines {}, 1
    while true do
      local a, b = s:find(sym, i, true)
      if not a then break end
      if a > i then out:insert(pandoc.Str(s:sub(i, a - 1))) end
      out:insert(mark(sym))
      i = b + 1
    end
    if i <= #s then out:insert(pandoc.Str(s:sub(i))) end
    return out
  end }
  local function block(b)
    if b.t == "Header" then return b end
    if b.t == "Div" then
      b.content = b.content:map(block)
      return b
    end
    return b:walk(str)
  end
  return blocks:map(block)
end

-- Displays first (a macro alone in its paragraph), then what is left inline, then the symbol in running text.
function Pandoc(doc)
  doc = doc:walk { Para = function(para)
    local body = macro_of(para)
    if body and body:match("^%s*Doors%s*$") then return doors_map() end
    if body and body:match("^%s*Levels%s*$") then return levels_map(false) end
    if body and body:match("^%s*Levels%s*|%s*form%s*=%s*brief%s*$") then return levels_map(true) end
    if body then return render(body) end
  end }
  doc = doc:walk { RawInline = function(el)
    if el.format == "ttlib" then
      local body = el.text:match("^{{(.*)}}$")
      if body:match("^%s*Val%s") then return pandoc.Str(value(body)) end
      if body:match("^%s*When%s") then return pandoc.Str(when(body)) end
      if body:match("^%s*Level%s") then
        local a = level_anchor(body:match("^%s*Level%s+([%w%-%.]+)"))
        if a then return pandoc.Inlines { target(a), pandoc.Str(level(body)) } end
        return pandoc.Str(level(body))
      end
      if body:match("^%s*Claim%s") then return pandoc.Inlines(pandoc.read(claim(body), "markdown").blocks[1].content) end
      if body:match("^%s*Book%s") then return pandoc.Inlines(pandoc.read(book(body), "markdown").blocks[1].content) end
      if body:match("^%s*Levels[%s|]") or body:match("^%s*Levels$") then error("ttlib.lua: {{Levels}} is a block: put it alone in its paragraph") end
      local _, _, tex = lookup(body)
      return pandoc.Math("InlineMath", tex)
    end
  end }
  doc.blocks = style_marks(doc.blocks)
  return doc
end
