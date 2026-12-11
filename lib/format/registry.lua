local ATLAS = "."
local ROOT = "../../.."
local REGISTRY = ROOT .. "/registry"
local PLATES = ATLAS .. "/figures/plates"

local function read_file(path)
  local f = io.open(path, "rb")
  if not f then return nil end
  local s = f:read("*a")
  f:close()
  return s
end

local function exists(path)
  local f = io.open(path, "rb")
  if f then f:close(); return true end
  return false
end

local function list_dir(path)
  local ok, entries = pcall(pandoc.system.list_directory, path)
  if not ok then return {} end
  table.sort(entries)
  return entries
end

local function stringify(x)
  if x == nil then return "" end
  if type(x) == "string" then return x end
  if type(x) == "number" or type(x) == "boolean" then return tostring(x) end
  return pandoc.utils.stringify(x)
end

local function inlines_to_source(inlines)
  local out = {}
  local function add(s) out[#out + 1] = s end
  for _, el in ipairs(inlines) do
    if el.t == "Str" then add(el.text or el.c or "") end
    if el.t == "Space" or el.t == "SoftBreak" or el.t == "LineBreak" then add(" ") end
    if el.t == "RawInline" then add(el.text or el.c and el.c[2] or "") end
    if el.t == "Math" then
      local text = el.text or el.c and el.c[2] or ""
      if el.mathtype == "DisplayMath" or (el.c and el.c[1] == "DisplayMath") then add("$$" .. text .. "$$") else add("$" .. text .. "$") end
    end
    if el.t == "Code" then add(el.text or el.c or "") end
    if el.t == "Emph" or el.t == "Strong" or el.t == "Span" or el.t == "Quoted" then add(inlines_to_source(el.content or el.c or {})) end
    if el.t == "Link" then add(inlines_to_source(el.content or el.c and el.c[1] or {})) end
  end
  return table.concat(out)
end

local function meta_to_lua(v)
  if v == nil then return nil end
  local tv = type(v)
  if tv == "string" or tv == "number" or tv == "boolean" then return v end
  if tv ~= "table" then return stringify(v) end
  local pt = pandoc.utils.type(v)
  if pt == "Inlines" then return inlines_to_source(v) end
  if pt == "Blocks" then return stringify(v) end
  if pt == "List" then
    local out = {}
    for i, item in ipairs(v) do out[i] = meta_to_lua(item) end
    return out
  end
  if v.t == "MetaBool" then return v.c end
  if v.t == "MetaString" then return v.text or v.c or stringify(v) end
  if v.t == "MetaInlines" or v.t == "MetaBlocks" then return stringify(v) end
  if v[1] ~= nil and type(v[1]) == "table" and v[1].t and
      (v[1].t == "Str" or v[1].t == "Space" or v[1].t == "SoftBreak" or
       v[1].t == "LineBreak" or v[1].t == "Math" or v[1].t == "Code" or
       v[1].t == "Emph" or v[1].t == "Strong" or v[1].t == "Link" or
       v[1].t == "Quoted" or v[1].t == "Span") then
    return stringify(v)
  end
  if v.t == "MetaList" then
    local out = {}
    for i, item in ipairs(v.c or v) do out[i] = meta_to_lua(item) end
    return out
  end
  if v.t == "MetaMap" then
    local out = {}
    for k, item in pairs(v.c or v) do if k ~= "t" and k ~= "c" then out[k] = meta_to_lua(item) end end
    return out
  end
  if v[1] ~= nil then
    local out = {}
    for i, item in ipairs(v) do out[i] = meta_to_lua(item) end
    return out
  end
  local out = {}
  for k, item in pairs(v) do if k ~= "t" then out[k] = meta_to_lua(item) end end
  return out
end

local function read_yaml(path)
  local s = read_file(path)
  if not s then error("missing YAML file: " .. path) end
  local doc = pandoc.read("---\n" .. s .. "\n---\n", "markdown")
  return meta_to_lua(doc.meta)
end

-- The registry cites TTLib's equations ('{{Eq id}}', '{{Eq id | case=c}}', ISS-141): resolved from its export.
local ttlib
local function ttlib_tex(eq)
  local body = eq:match("^{{%s*Eq%s+(.-)}}$")
  if not body then return eq end
  if not ttlib then
    local s = read_file(ROOT .. "/TTLib/data/equations.json")
    if not s then error("registry.lua: TTLib/data/equations.json is missing; run `make ttlib`") end
    ttlib = {}
    for _, e in ipairs(pandoc.json.decode(s, false)) do ttlib[e.id] = e end
  end
  local id = body:match("^([%w%-%.]+)")
  local case = body:match("case%s*=%s*([%w%-]+)")
  local e = ttlib[id]
  if not e then error("registry.lua: no equation `" .. tostring(id) .. "` in TTLib") end
  if case then
    for _, c in ipairs(e.cases) do if c.id == case then return c.tex end end
    error("registry.lua: `" .. id .. "` has no case `" .. case .. "`")
  end
  return e.tex
end

-- The Atlas's level count, TTLib's (`atlas-levels` in TTLib/data/values.json), never typed.
local atlas_levels
local function atlas_level_count()
  if not atlas_levels then
    local s = read_file(ROOT .. "/TTLib/data/values.json")
    if not s then error("registry.lua: TTLib/data/values.json is missing; run `make ttlib`") end
    for _, v in ipairs(pandoc.json.decode(s, false)) do
      if v.id == "atlas-levels" then atlas_levels = math.floor(v.value) end
    end
    if not atlas_levels then error("registry.lua: no value `atlas-levels` in TTLib") end
  end
  return atlas_levels
end

local function raw_equations(path)
  local s = read_file(path) or ""
  local out = {}
  for line in s:gmatch("[^\r\n]+") do
    local eq = line:match("^%s*equation:%s*'(.-)'%s*$") or
      line:match('^%s*equation:%s*"(.-)"%s*$') or
      line:match("^%s*equation:%s*(.-)%s*$")
    if eq and eq ~= "" then out[#out + 1] = ttlib_tex(eq) end
  end
  return out
end

-- The macros ({{Visualize}}, TTLib's {{Eq}}, {{Val}}, {{When}} and {{Level}}) protected as in the documents' own reader, so the
-- filters after this one (lib/format/ttlib.lua runs after registry.lua in the Atlas builds) resolve them.
local protect = dofile(pandoc.path.join({pandoc.path.directory(PANDOC_SCRIPT_FILE), "visualize-reader.lua"})).protect

local function read_markdown_doc(path)
  local s = read_file(path)
  if not s then error("missing Markdown file: " .. path) end
  return pandoc.read(protect(s), "markdown+yaml_metadata_block+tex_math_dollars+citations+smart")
end

local function parse_inlines(s)
  local doc = pandoc.read(tostring(s or ""), "markdown+tex_math_dollars+citations+smart")
  if #doc.blocks == 1 and (doc.blocks[1].t == "Para" or doc.blocks[1].t == "Plain") then
    return doc.blocks[1].content
  end
  return {pandoc.Str(tostring(s or ""))}
end

local function parse_blocks(s)
  return pandoc.read(tostring(s or ""), "markdown+tex_math_dollars+citations+smart").blocks
end

local function attr(id, classes, attrs)
  return pandoc.Attr(id or "", classes or {}, attrs or {})
end

local function header(level, text, id, classes)
  return pandoc.Header(level, parse_inlines(text), attr(id or "", classes or {}, {}))
end

local function para(text)
  return pandoc.Para(parse_inlines(text))
end

local function raw_latex(text)
  if FORMAT:match("latex") then return pandoc.RawBlock("latex", text) end
  return nil
end

local function page_break()
  if FORMAT:match("latex") then return pandoc.RawBlock("latex", "\\newpage") end
  return pandoc.Div({}, attr("", {"page-break"}, {}))
end

local function powers(text)
  -- parentheses keep only the string (gsub also returns a count)
  return (tostring(text or ""):gsub("10%^(-?%d+)", "$10^{%1}$"))
end

local function demote_blocks(blocks, levels)
  local out = {}
  for _, b in ipairs(blocks) do
    local c = b:clone()
    if c.t == "Header" then c.level = math.min(6, c.level + levels) end
    out[#out + 1] = c
  end
  return out
end

local function is_image_block(b)
  return (b.t == "Para" or b.t == "Plain") and #b.content == 1 and b.content[1].t == "Image"
end

local function has_table(blocks)
  for _, b in ipairs(blocks) do if b.t == "Table" then return true end end
  return false
end

local function columns_div(blocks)
  if #blocks == 0 then return nil end
  return pandoc.Div(blocks, attr("", {"columns"}, {}))
end

-- A block that is or becomes a table: a Table, or a Div that a later filter turns into one (model.lua's model
-- ledger, ISS-141). A table cannot sit in the print's two columns (longtable), so it goes between them.
local function is_wide(b)
  return b.t == "Table" or (b.t == "Div" and b.classes:includes("model-ledger"))
end

local function split_columns(blocks)
  local out, chunk = {}, {}
  local function flush()
    if #chunk > 0 then
      out[#out + 1] = columns_div(chunk)
      chunk = {}
    end
  end
  for _, b in ipairs(blocks) do
    if is_image_block(b) or is_wide(b) then
      flush(); out[#out + 1] = b
    else
      chunk[#chunk + 1] = b
    end
  end
  flush()
  return out
end

local function maybe_columns(blocks)
  if has_table(blocks) then return blocks end
  return split_columns(blocks)
end

local function append(dst, src)
  for _, v in ipairs(src or {}) do if v then dst[#dst + 1] = v end end
end

local function image_block(caption, src, classes, attrs)
  return pandoc.Para({pandoc.Image(parse_inlines(caption), src, "", attr("", classes or {}, attrs or {width="100%"}))})
end

local function link(label, target)
  return pandoc.Link(parse_inlines(label), target)
end

local function join_inlines(parts, sep)
  local out = {}
  for i, p in ipairs(parts) do
    if i > 1 and sep then
      -- Markdown parsing trims edge spaces (", " would become ","), so keep them explicitly.
      append(out, parse_inlines(sep))
      if sep:match("%s$") then out[#out + 1] = pandoc.Space() end
    end
    -- pandoc elements are userdata, not tables: test both before asking pandoc's type.
    local pt = (type(p) == "table" or type(p) == "userdata") and pandoc.utils.type(p) or nil
    if pt == "Inline" then
      out[#out + 1] = p
    elseif pt == "Inlines" or pt == "List" or (type(p) == "table" and p[1]) then
      append(out, p)
    else
      append(out, parse_inlines(tostring(p or "")))
    end
  end
  return out
end

local function cell_blocks(value)
  local inls
  if type(value) == "table" and value[1] then inls = value else inls = parse_inlines(tostring(value or "")) end
  return {pandoc.Plain(inls)}
end

local function table_row(values)
  local cells = {}
  for _, value in ipairs(values) do
    cells[#cells + 1] = pandoc.Cell(cell_blocks(value), pandoc.AlignDefault, 1, 1, attr())
  end
  return pandoc.Row(cells, attr())
end

local function simple_table(headers, rows, widths)
  local colspecs = {}
  for i = 1, #headers do
    local width = widths and widths[i] or 1 / math.max(#headers, 1)
    if #headers == 2 and headers[1] == "" and headers[2] == "" then
      width = (i == 1) and 0.20 or 0.80
    end
    colspecs[#colspecs + 1] = {pandoc.AlignLeft, width}
  end
  local head = pandoc.TableHead({table_row(headers)})
  local body_rows = {}
  for _, r in ipairs(rows) do body_rows[#body_rows + 1] = table_row(r) end
  local bodies = {pandoc.TableBody(body_rows)}
  local foot = pandoc.TableFoot({})
  return pandoc.Table(pandoc.Caption({}, {}), colspecs, head, bodies, foot, attr())
end

local level_cache = nil
local function load_levels()
  if level_cache then return level_cache end
  level_cache = {}
  for _, name in ipairs(list_dir(REGISTRY .. "/levels")) do
    if name:match("%.yaml$") then
      local path = REGISTRY .. "/levels/" .. name
      local data = read_yaml(path)
      data.equation = raw_equations(path)[1] or data.equation
      if data.id then level_cache[data.id] = data end
    end
  end
  return level_cache
end

local function load_edges()
  local edges = {}
  for _, path_id in ipairs(list_dir(REGISTRY .. "/paths")) do
    local edges_dir = REGISTRY .. "/paths/" .. path_id .. "/edges"
    for _, name in ipairs(list_dir(edges_dir)) do
      if name:match("%.md$") then
        local doc = read_markdown_doc(edges_dir .. "/" .. name)
        local front = meta_to_lua(doc.meta)
        if front.from and front.to then
          local key = front.from .. "\t" .. front.to
          if not edges[key] or path_id == "full-atlas" then
            edges[key] = {front=front, blocks=doc.blocks, path_id=path_id}
          end
        end
      end
    end
  end
  return edges
end

local function load_models_and_paths()
  local models, paths = {}, {}
  for _, name in ipairs(list_dir(REGISTRY .. "/models")) do
    if name:match("%.yaml$") then models[#models + 1] = read_yaml(REGISTRY .. "/models/" .. name) end
  end
  for _, path_id in ipairs(list_dir(REGISTRY .. "/paths")) do
    local p = REGISTRY .. "/paths/" .. path_id .. "/path.yaml"
    if exists(p) then paths[#paths + 1] = read_yaml(p) end
  end
  return models, paths
end

local function load_examples()
  local examples = {}
  for _, name in ipairs(list_dir(REGISTRY .. "/examples")) do
    if name:match("%.yaml$") then
      local path = REGISTRY .. "/examples/" .. name
      local ex = read_yaml(path)
      local eqs = raw_equations(path)
      for i, step in ipairs(ex.steps or {}) do
        if eqs[i] then step.equation = eqs[i] end
      end
      if ex.level then
        examples[ex.level] = examples[ex.level] or {}
        examples[ex.level][#examples[ex.level] + 1] = ex
      end
    end
  end
  return examples
end

local function load_questions()
  local questions = {}
  for _, name in ipairs(list_dir(REGISTRY .. "/questions")) do
    if name:match("%.yaml$") then questions[#questions + 1] = read_yaml(REGISTRY .. "/questions/" .. name) end
  end
  return questions
end

local function load_plate_captions()
  local s = read_file(PLATES .. "/plates.json")
  if not s or not pandoc.json or not pandoc.json.decode then return {} end
  local ok, data = pcall(pandoc.json.decode, s)
  if not ok or not data then return {} end
  return data.levels or {}
end

local function figure_caption(captions, level_id, kind, fallback)
  if captions[level_id] and captions[level_id][kind] and captions[level_id][kind].caption then
    return captions[level_id][kind].caption
  end
  return fallback
end

local axis_titles = {
  ["4d-baseline"] = "4D / physics baseline",
  ["8d-life"] = "8D / life and regulation",
  ["11d-mind"] = "11D / mind",
}

local function level_link(level_id, labels)
  return link(labels[level_id] or level_id, "#level-" .. level_id)
end

-- Print: one plate per page (\atlasplatepage from the A3 header); the caption is written by
-- pandoc so maths and escaping stay correct.
local function plate_page(src, caption)
  local inl = pandoc.Inlines({pandoc.RawInline("latex", "\\atlasplatepage{" .. src .. "}{")})
  inl:extend(parse_inlines(caption))
  inl:insert(pandoc.RawInline("latex", "}"))
  return pandoc.Plain(inl)
end

local function atlas_plate_blocks(level_id, label, ordinal, captions, missing)
  local out = {}
  if FORMAT:match("latex") then
    -- After the opener (a right-hand page): triptych on the left page, callouts facing it.
    for _, plate in ipairs({{"triptych", ".1", "aligned 4D, 8D, and 11D atlas views."}, {"callouts", ".2", "magnified atlas callouts."}}) do
      local file = PLATES .. "/" .. level_id .. "-" .. plate[1] .. ".png"
      if exists(file) then
        out[#out + 1] = plate_page("figures/plates/" .. level_id .. "-" .. plate[1] .. ".png",
          "Figure L" .. ordinal .. plate[2] .. " — " .. figure_caption(captions, level_id, plate[1], label .. ": " .. plate[3]))
      else
        missing[#missing + 1] = plate[1] .. " plate for " .. level_id
      end
    end
    return out
  end
  local triptych = PLATES .. "/" .. level_id .. "-triptych.png"
  local callouts = PLATES .. "/" .. level_id .. "-callouts.png"
  if exists(triptych) then
    out[#out + 1] = image_block("Figure L" .. ordinal .. ".1 — " .. figure_caption(captions, level_id, "triptych", label .. ": aligned 4D, 8D, and 11D atlas views."), "figures/plates/" .. level_id .. "-triptych.png", {"plate"}, {width="100%"})
  else
    missing[#missing + 1] = "triptych plate for " .. level_id
  end
  if exists(callouts) then
    out[#out + 1] = image_block("Figure L" .. ordinal .. ".2 — " .. figure_caption(captions, level_id, "callouts", label .. ": magnified atlas callouts."), "figures/plates/" .. level_id .. "-callouts.png", {"plate"}, {width="100%"})
  else
    missing[#missing + 1] = "callout plate for " .. level_id
  end
  return out
end

-- The Voyage Inside (ISS-087): a part of plates from the mind-body explorer. Each stop's file
-- holds its prose, a ::: {.plate id=...} caption per captured plate, and optionally a
-- ::: {.figure src=...} theory figure; atlas.yaml lists the stops and the plates' app views.
-- Print: the prose in columns first, then one plate per page (\atlasplatepage).
local function caption_inlines(div)
  local inl = pandoc.Inlines({})
  for i, b in ipairs(div.content) do
    if b.t == "Para" or b.t == "Plain" then
      if i > 1 then inl:insert(pandoc.Space()) end
      inl:extend(b.content)
    end
  end
  return inl
end

-- A section of text with app plates (one per page in print) and optional theory figures:
-- the stop's file holds the prose, a ::: {.plate id=...} caption per plate and any
-- ::: {.figure src=...}; plates are captured to figures/app/voyage/<id>.png.
local function plated_section(file, plates, prefix, level, id, missing)
  local out = {}
  local doc = read_markdown_doc(ATLAS .. "/" .. file)
  local meta = meta_to_lua(doc.meta) or {}
  local captions, figures, body = {}, {}, {}
  for _, b in ipairs(doc.blocks) do
    if b.t == "Div" and b.classes:includes("plate") then
      captions[b.identifier] = caption_inlines(b)
    elseif b.t == "Div" and b.classes:includes("figure") then
      figures[#figures + 1] = {src = b.attributes.src, caption = caption_inlines(b)}
    else
      body[#body + 1] = b
    end
  end
  out[#out + 1] = page_break()
  out[#out + 1] = header(level, meta.title or id, id)
  append(out, split_columns(body))
  for k, plate in ipairs(plates or {}) do
    local src = "figures/app/voyage/" .. plate.id .. ".png"
    local caption = pandoc.Inlines({pandoc.Str("Figure " .. prefix .. "." .. k .. " —"), pandoc.Space()})
    if captions[plate.id] then caption:extend(captions[plate.id]) else missing[#missing + 1] = "caption for plate " .. plate.id end
    if not exists(ATLAS .. "/" .. src) then
      missing[#missing + 1] = "plate " .. plate.id .. " (npm run capture -- --only voyage)"
    elseif FORMAT:match("latex") then
      local inl = pandoc.Inlines({pandoc.RawInline("latex", "\\atlasplatepage{" .. src .. "}{")})
      inl:extend(caption)
      inl:insert(pandoc.RawInline("latex", "}"))
      out[#out + 1] = pandoc.Plain(inl)
    else
      out[#out + 1] = pandoc.Para({pandoc.Image(caption, src, "", attr("", {"plate"}, {width = "100%"}))})
    end
  end
  for k, fig in ipairs(figures) do
    local caption = pandoc.Inlines({pandoc.Str("Figure " .. prefix .. "." .. (#(plates or {}) + k) .. " —"), pandoc.Space()})
    caption:extend(fig.caption)
    if exists(ATLAS .. "/figures/" .. fig.src) then
      out[#out + 1] = pandoc.Para({pandoc.Image(caption, "figures/" .. fig.src, "", attr("", {"theory-figure"}, {width = "50%"}))})
    else
      missing[#missing + 1] = "figure " .. fig.src
    end
  end
  return out
end

local function voyage_part(voyage, missing, omit)
  omit = omit or {}
  local out = {}
  local intro = read_markdown_doc(ATLAS .. "/" .. voyage.file)
  local intro_meta = meta_to_lua(intro.meta) or {}
  out[#out + 1] = header(1, intro_meta.title or "The Voyage Inside", "part-voyage-inside")
  append(out, maybe_columns(intro.blocks))
  for number, stop in ipairs(voyage.stops or {}) do
    if omit[stop.file] then goto next_stop end
    local slug = stop.file:match("([^/]+)%.md$") or ("stop-" .. number)
    append(out, plated_section(stop.file, stop.plates, "V" .. number, 2, "voyage-" .. slug:gsub("^%d+%-", ""), missing))
    ::next_stop::
  end
  return out
end

-- The mind palace (ISS-087): a double spread after the front matter. The text and the two
-- captured halls side by side fill the first page; the tower figure fills the second.
local function palace_spread(palace, missing)
  local out = {}
  local doc = read_markdown_doc(ATLAS .. "/" .. palace.file)
  local captions, figures, body = {}, {}, {}
  for _, b in ipairs(doc.blocks) do
    if b.t == "Div" and b.classes:includes("plate") then
      captions[b.identifier] = caption_inlines(b)
    elseif b.t == "Div" and b.classes:includes("figure") then
      figures[#figures + 1] = {src = b.attributes.src, caption = caption_inlines(b)}
    else
      body[#body + 1] = b
    end
  end
  out[#out + 1] = page_break()
  local rest = {}
  for i = 2, #body do rest[#rest + 1] = body[i] end
  out[#out + 1] = body[1]
  append(out, maybe_columns(rest))
  -- page one: the text and the halls side by side
  local images, caption = pandoc.Inlines({}), pandoc.Inlines({})
  for k, plate in ipairs(palace.plates or {}) do
    local src = "figures/app/voyage/" .. plate.id .. ".png"
    if exists(ATLAS .. "/" .. src) then
      if #images > 0 then images:insert(pandoc.Str(" ")) end
      images:insert(pandoc.Image({}, src, "", attr("", {"plate"}, {width = "49%"})))
      if #caption > 0 then caption:insert(pandoc.Space()) end
      caption:extend({pandoc.Strong({pandoc.Str(k == 1 and "Left:" or "Right:")}), pandoc.Space()})
      caption:extend(captions[plate.id] or {})
    else
      missing[#missing + 1] = "palace plate " .. plate.id .. " (npm run capture -- --only voyage)"
    end
  end
  if #images > 0 then
    out[#out + 1] = pandoc.Para(images)
    local full = pandoc.Inlines({pandoc.Str("Figure P.1 —"), pandoc.Space()})
    full:extend(caption)
    out[#out + 1] = pandoc.Para({pandoc.Span(full, attr("", {"plate-caption"}, {}))})
  end
  -- page two: the tower
  out[#out + 1] = raw_latex("\\clearpage") or pandoc.Plain({})
  for _, fig in ipairs(figures) do
    local fcaption = pandoc.Inlines({pandoc.Str("Figure P.2 —"), pandoc.Space()})
    fcaption:extend(fig.caption)
    if not exists(ATLAS .. "/figures/" .. fig.src) then
      missing[#missing + 1] = "palace figure " .. fig.src
    elseif FORMAT:match("latex") then
      local inl = pandoc.Inlines({pandoc.RawInline("latex", "\\atlasplatepage{figures/" .. fig.src .. "}{")})
      inl:extend(fcaption)
      inl:insert(pandoc.RawInline("latex", "}"))
      out[#out + 1] = pandoc.Plain(inl)
    else
      out[#out + 1] = pandoc.Para({pandoc.Image(fcaption, "figures/" .. fig.src, "", attr("", {"theory-figure"}, {width = "50%"}))})
    end
  end
  return out
end

local function front_or_back(path)
  local doc = read_markdown_doc(path)
  if #doc.blocks <= 1 then return doc.blocks end
  local out = {doc.blocks[1]}
  local rest = {}
  for i = 2, #doc.blocks do rest[#rest + 1] = doc.blocks[i] end
  append(out, maybe_columns(rest))
  return out
end

local function theory_chapter(path)
  local doc = read_markdown_doc(path)
  if #doc.blocks <= 1 then return doc.blocks end
  local out = {doc.blocks[1]}
  local rest = {}
  for i = 2, #doc.blocks do rest[#rest + 1] = doc.blocks[i] end
  append(out, split_columns(rest))
  return out
end

local function models_part(models, labels)
  local out = {
    header(1, "Models", "part-models"),
    para("A model is a named way of reading the ladder: its own coordinates over the shared levels. The same level can carry different coordinates in different models; the level itself does not change.")
  }
  for _, model in ipairs(models) do
    out[#out + 1] = header(2, model.label or model.id, "model-" .. model.id)
    if model.description then out[#out + 1] = para(model.description) end
    local rows = {}
    for _, entry in ipairs(model.levels or {}) do
      local ids = entry.levels or {entry.level}
      local links = {}
      for _, id in ipairs(ids) do if id then links[#links + 1] = level_link(id, labels) end end
      rows[#rows + 1] = {entry.coordinate or "", entry.label or "", join_inlines(links, ", ")}
    end
    out[#out + 1] = simple_table({"Coordinate", "Name", "Levels"}, rows)
    local pls = {}
    for _, p in ipairs(model.paths or {}) do pls[#pls + 1] = link(p, "#path-" .. p) end
    out[#out + 1] = pandoc.Para(join_inlines({"Paths in this model: ", join_inlines(pls, ", "), "."}, ""))
  end
  return out
end

local function paths_part(paths, labels, edges, examples, missing)
  local out = {
    header(1, "Paths", "part-paths"),
    para("A path is an ordered route through the levels, one transition per step. Paths are how the app moves between levels, and how a single system (a body, a flock, a city, a planet) is followed up the ladder.")
  }
  for _, path in ipairs(paths) do
    out[#out + 1] = header(2, path.label or path.id, "path-" .. path.id)
    local purpose = path.purpose or ""
    if purpose == "" or purpose:match("^Migrated") then
      missing[#missing + 1] = "reader-facing purpose for path " .. path.id
    else
      out[#out + 1] = para(purpose)
    end
    local items = {}
    for _, level_id in ipairs(path.nodes or {}) do items[#items + 1] = {pandoc.Plain({level_link(level_id, labels)})} end
    out[#out + 1] = pandoc.OrderedList(items)
    local rows = {}
    for i = 1, #(path.nodes or {}) - 1 do
      local source, target = path.nodes[i], path.nodes[i + 1]
      local edge = (edges[source .. "\t" .. target] or {}).front or {}
      rows[#rows + 1] = {
        (labels[source] or source) .. " to " .. (labels[target] or target),
        edge.label or "-",
        edge.kernel or "-",
        edge.claim or "-"
      }
    end
    if #rows > 0 then out[#out + 1] = simple_table({"Step", "Operation", "Kernel", "Badge"}, rows) end
    local exs = {}
    for _, group in pairs(examples) do
      for _, ex in ipairs(group) do
        for _, pid in ipairs(ex.paths or {}) do if pid == path.id then exs[#exs + 1] = ex end end
      end
    end
    if #exs > 0 then
      local chunks = {"Worked examples on this path: "}
      for i, ex in ipairs(exs) do
        if i > 1 then chunks[#chunks + 1] = "; " end
        chunks[#chunks + 1] = ex.label .. " (at "
        chunks[#chunks + 1] = level_link(ex.level, labels)
        chunks[#chunks + 1] = ")"
      end
      chunks[#chunks + 1] = "."
      out[#out + 1] = pandoc.Para(join_inlines(chunks, ""))
    end
  end
  return out
end

local function time_axis_part(eras, labels)
  local band_titles = {
    cosmic = "Cosmic",
    geological = "Geological",
    palaeontology = "Life / palaeontology",
    human = "Human",
    philosophy = "Philosophy"
  }
  local order = {"cosmic", "geological", "palaeontology", "human", "philosophy"}
  local out = {
    header(1, "Time Axis", "part-time-axis"),
    para("The time axis is a second way to drive the same registry. It moves through sourced cosmology, Earth history, life history, human history, and the Philosophy Appendix C ledger while keeping the level ladder unchanged.")
  }
  for _, band in ipairs(order) do
    local rows = {}
    for _, era in ipairs(eras or {}) do
      if era.band == band then
        rows[#rows + 1] = {
          (era.time and era.time.display) or "",
          era.label or era.id or "",
          {level_link(era.level, labels)},
          era.badge or ""
        }
      end
    end
    if #rows > 0 then
      out[#out + 1] = header(2, band_titles[band], "time-axis-" .. band)
      out[#out + 1] = simple_table({"Time", "Era", "Level", "Badge"}, rows)
    end
  end
  return out
end

-- The Soma Machine's guided tours (ISS-092: the print reader learns they exist): one entry each,
-- its title, its summary and the address that starts it, read from registry/tours.
local function tours_part()
  local out = {
    header(1, "Tours in the Soma Machine", "part-tours"),
    para("The app that shares this atlas's registry also offers guided tours: a voice and a sequence of views, each a few minutes long. Each starts from its address in the Soma Machine (append it to the app's address). They are listed here so a reader of the printed atlas can find them."),
  }
  local rows = {}
  for _, name in ipairs(list_dir(REGISTRY .. "/tours")) do
    if name:match("%.yaml$") then
      local t = read_yaml(REGISTRY .. "/tours/" .. name)
      rows[#rows + 1] = {t.title or t.id, t.summary or "", {pandoc.Code("#tour=" .. (t.id or ""))}}
    end
  end
  out[#out + 1] = simple_table({"Tour", "What it does", "Address"}, rows, {0.24, 0.56, 0.2})
  return out
end

local function questions_part(questions, labels)
  if #questions == 0 then return {} end
  local out = {
    header(1, "What's Different?", "part-whats-different"),
    para("Curated question tours contrast ordinary science with the programme's added claims. Each answer names the evidence label so visual comparison does not become overclaim.")
  }
  for _, q in ipairs(questions) do
    out[#out + 1] = header(2, q.question or q.id, "question-" .. q.id)
    out[#out + 1] = pandoc.Para(join_inlines({"**Label:** `" .. (q.badge or "-") .. "`  ", "**Level:** ", level_link(q.level, labels)}, ""))
    if q.short_answer then append(out, parse_blocks(q.short_answer)) end
    local image = "figures/app/questions/" .. q.id .. ".png"
    if exists(ATLAS .. "/" .. image) then out[#out + 1] = image_block("", image, {"question-image"}, {width="90%"}) end
    if q.next then out[#out + 1] = para("**Next:** [question-" .. q.next .. "](#question-" .. q.next .. ")") end
    if q.sources and #q.sources > 0 then
        -- programme ids (P21) and bibliography keys both become citations
        local keys = {}
        for _, s in ipairs(q.sources) do keys[#keys + 1] = "@" .. s end
        out[#out + 1] = para("Sources: [" .. table.concat(keys, "; ") .. "].")
      end
  end
  return split_columns(out)
end

-- The printed level opener: scale and response time as a pair, the field equation large,
-- then the remaining facts on hairlines. LaTeX layout around pandoc-written content.
local function opener_facts(data, claims, path_cell)
  local out = {}
  local function raw(s) out[#out + 1] = pandoc.RawBlock("latex", s) end
  local function inl(s) return type(s) == "string" and parse_inlines(s) or s end
  -- parts: {raw = "latex"} pieces are passed through; anything else is parsed as Markdown.
  local function plain(parts)
    local content = pandoc.Inlines({})
    for _, part in ipairs(parts) do
      if type(part) == "table" and part.raw then content:insert(pandoc.RawInline("latex", part.raw)) else content:extend(inl(part)) end
    end
    out[#out + 1] = pandoc.Plain(content)
  end
  raw("\\vspace{10mm}\\noindent\\begin{minipage}[t]{0.48\\linewidth}\\centering{\\sffamily\\footnotesize\\color[RGB]{96,97,88}SCALE}\\par\\vspace{2mm}{\\Huge")
  plain({powers(data.length_scale or "")})
  raw("}\\end{minipage}\\hfill\\begin{minipage}[t]{0.48\\linewidth}\\centering{\\sffamily\\footnotesize\\color[RGB]{96,97,88}RESPONSE TIME}\\par\\vspace{1mm}{\\Huge")
  plain({powers(data.response_time or "not set")})
  raw("}\\par\\vspace{1mm}{\\small\\itshape")
  plain({data.response_time_basis or ""})
  raw("}\\end{minipage}\\par\\vspace{9mm}\\begin{center}\\Large")
  plain({"$" .. (data.equation or "") .. "$"})
  raw("\\end{center}\\vspace{7mm}\\renewcommand{\\arraystretch}{1.5}\\noindent\\begin{tabular}{@{}>{\\raggedright\\arraybackslash}p{0.18\\linewidth}>{\\raggedright\\arraybackslash}p{0.78\\linewidth}@{}}\\hline")
  local rows = {
    {"SUBSTRATE", data.substrate or ""},
    {"FIELD", data.field or ""},
    {"EVIDENCE", "physical " .. (claims.physical or "-") .. " · field " .. (claims.field or "-") .. " · mind " .. (claims.mind or "-")},
    {"PATHS", path_cell},
  }
  for _, row in ipairs(rows) do
    plain({{raw = "\\strut{\\sffamily\\footnotesize\\color[RGB]{96,97,88}" .. row[1] .. "} & \\strut "}, row[2], {raw = " \\tabularnewline \\hline"}})
  end
  raw("\\end{tabular}")
  return out
end

-- Each level's closing panel (ISS-087), as the Soma Machine shows it beside the level:
-- Sherlock's concepts with the real status of their Lean (bld/atlas/concepts.json, written
-- by paper/scripts/check_concepts.py --json), the level's further reading (registry/reading.yaml,
-- level-specific items only), and the Part I chapters to read with it (atlas.yaml read_with).
local SHERLOCK_STATUS = {["kernel-verified"] = "proved", sorry = "sorry", axiom = "axiom", definition = "defined"}

-- a JSON string field, or nil (pandoc.json decodes null as a userdata value)
local function jstr(x) if type(x) == "string" then return x end return nil end

local function level_panel(level_id, extras)
  if not extras then return {} end
  local out = {header(3, "Sherlock, reading and theory", "", {"unnumbered"})}
  local here = {}
  for _, c in ipairs(extras.concepts or {}) do
    for _, l in ipairs(c.levels or {}) do if l == level_id then here[#here + 1] = c end end
  end
  if #here == 0 then
    out[#out + 1] = para("**Sherlock.** No concept of this level is registered yet (registry/concepts); its claims are carried by the evidence badges above.")
  else
    out[#out + 1] = para("**Sherlock.** The concepts of this level, each with its Lean declaration and what the kernel actually has for it:")
    local items = {}
    for _, c in ipairs(here) do
      local lean, label = jstr(c.lean), jstr(c.label)
      local status = SHERLOCK_STATUS[jstr(c.status) or ""] or "no Lean"
      local text = "**" .. (jstr(c.concept) or jstr(c.id) or "") .. "**: " .. (lean and ("`" .. lean .. "`, " .. status) or "no Lean declaration") .. (label and (", labelled `" .. label .. "`") or "") .. "."
      items[#items + 1] = {pandoc.Plain(parse_inlines(text))}
    end
    out[#out + 1] = pandoc.BulletList(items)
  end
  local books = {}
  for _, it in ipairs(extras.reading or {}) do
    for _, l in ipairs(it.levels or {}) do if l == level_id then books[#books + 1] = it end end
  end
  if #books > 0 then
    local items = {}
    for _, it in ipairs(books) do
      items[#items + 1] = {pandoc.Plain(parse_inlines("*" .. (it.title or "") .. "*, " .. (it.author or "") .. ". " .. (it.why or "")))}
    end
    out[#out + 1] = para("**Further reading.**")
    out[#out + 1] = pandoc.BulletList(items)
  end
  if extras.read_with and #extras.read_with > 0 then
    local inl = pandoc.Inlines({pandoc.Strong({pandoc.Str("Read"), pandoc.Space(), pandoc.Str("with"), pandoc.Space(), pandoc.Str("Part"), pandoc.Space(), pandoc.Str("I:")}), pandoc.Space()})
    for k, t in ipairs(extras.read_with) do
      if k > 1 then inl:extend({pandoc.Str(";"), pandoc.Space()}) end
      inl:insert(pandoc.Link(parse_inlines(t.title), "#" .. t.id))
    end
    inl:insert(pandoc.Str("."))
    out[#out + 1] = pandoc.Para(inl)
  end
  return out
end

local function level_spread(level_id, ordinal, labels, edges, examples, missing, paths, captions, extras)
  local data = load_levels()[level_id]
  if not data then error("unknown level " .. level_id) end
  local entry_path = REGISTRY .. "/levels/" .. level_id .. ".md"
  local entry_doc = exists(entry_path) and read_markdown_doc(entry_path) or pandoc.Pandoc({para("Entry text not yet written.")}, {})
  local front = meta_to_lua(entry_doc.meta)
  local claims = data.claims or {}
  local out = {}
  local opener_open = raw_latex("\\begin{atlasopener}")
  if opener_open then
    -- Print: the level opens alone on a right-hand page, a centred title over its table.
    out[#out + 1] = opener_open
    out[#out + 1] = raw_latex("\\begin{center}{\\sffamily\\small\\color[RGB]{96,97,88}LEVEL " .. ordinal .. " OF " .. atlas_level_count() .. "}\\end{center}")
    -- The section heading stays (for the TOC and links) but prints as a large centred title.
    out[#out + 1] = raw_latex("\\begingroup\\atlasopenertitle")
    out[#out + 1] = header(2, data.label or level_id, "level-" .. level_id, {"unnumbered"})
    out[#out + 1] = raw_latex("\\endgroup")
  else
    out[#out + 1] = page_break()
    out[#out + 1] = header(2, data.label or level_id, "level-" .. level_id)
  end
  local path_links = {}
  for _, p in ipairs(paths or {}) do
    for _, node in ipairs(p.nodes or {}) do
      if node == level_id then path_links[#path_links + 1] = link(p.label or p.id, "#path-" .. p.id); break end
    end
  end
  local path_cell = #path_links > 0 and join_inlines(path_links, ", ") or parse_inlines("none yet")
  if opener_open then
    append(out, opener_facts(data, claims, path_cell))
    out[#out + 1] = raw_latex("\\end{atlasopener}")
  else
    out[#out + 1] = simple_table({"", ""}, {
      {"Scale", powers(data.length_scale or "")},
      {"Response time", powers(data.response_time or "not set") .. ": " .. (data.response_time_basis or "")},
      {"Substrate", data.substrate or ""},
      {"Field", data.field or ""},
      {"Equation", "$" .. (data.equation or "") .. "$"},
      {"Badges", "physical " .. (claims.physical or "-") .. ", field " .. (claims.field or "-") .. ", mind " .. (claims.mind or "-")},
      {"Paths", path_cell},
    })
  end
  append(out, atlas_plate_blocks(level_id, data.label or level_id, ordinal, captions, missing))
  local body_plus = demote_blocks(entry_doc.blocks, 1)
  for _, fig in ipairs(front.figures or {}) do
    body_plus[#body_plus + 1] = image_block("", "figures/" .. fig, {"theory-figure"}, {width="80%"})
  end
  for _, ex in ipairs(examples[level_id] or {}) do
    body_plus[#body_plus + 1] = header(3, "Worked example: " .. ex.label)
    if ex.summary then body_plus[#body_plus + 1] = para(ex.summary) end
    for _, step in ipairs(ex.steps or {}) do
      body_plus[#body_plus + 1] = pandoc.Para(join_inlines({"**" .. (axis_titles[step.axis] or step.axis or "Axis") .. ": " .. (step.title or "") .. "** (" .. (step.badge or "-") .. ")"}, ""))
      append(body_plus, parse_blocks(step.body or ""))
      if step.equation then body_plus[#body_plus + 1] = pandoc.Para({pandoc.Math("DisplayMath", step.equation)}) end
    end
  end
  for key, edge in pairs(edges) do
    local source, target = key:match("^(.-)\t(.+)$")
    if source == level_id then
      body_plus[#body_plus + 1] = header(3, "Transition: " .. (data.label or level_id) .. " to " .. (labels[target] or target))
      append(body_plus, edge.blocks)
    end
  end
  append(body_plus, level_panel(level_id, extras))
  append(out, split_columns(body_plus))
  return out
end

local function build_atlas(meta)
  local atlas = meta_to_lua(meta)
  -- an edition may leave parts out (atlas.yaml `editions`, chosen by the defaults' `atlas-edition`)
  local omit = {}
  local edition = atlas["atlas-edition"]
  for _, part in ipairs(edition and atlas.editions and atlas.editions[edition] and atlas.editions[edition].omit or {}) do omit[part] = true end
  local levels = load_levels()
  local labels = {}
  for id, data in pairs(levels) do labels[id] = data.label or id end
  local listed = {}
  for _, sector in ipairs(atlas.sectors or {}) do for _, level in ipairs(sector.levels or {}) do listed[#listed + 1] = level end end
  local listed_set = {}; for _, id in ipairs(listed) do listed_set[id] = true end
  for id, _ in pairs(labels) do if not listed_set[id] then error("levels in registry but not in atlas.yaml: " .. id) end end

  local edges = load_edges()
  local examples = load_examples()
  local models, paths = load_models_and_paths()
  local eras_meta = read_yaml(REGISTRY .. "/eras.yaml")
  local captions = load_plate_captions()
  local missing = {}
  local concepts_json = read_file(ROOT .. "/bld/atlas/concepts.json")
  local concepts = concepts_json and pandoc.json and pandoc.json.decode(concepts_json) or nil
  if not concepts then missing[#missing + 1] = "bld/atlas/concepts.json (paper/scripts/check_concepts.py --json)" end
  local reading = exists(REGISTRY .. "/reading.yaml") and (read_yaml(REGISTRY .. "/reading.yaml").items or {}) or {}
  local theory_titles = {}
  for _, name in ipairs(atlas.theory or {}) do
    local doc = read_markdown_doc(ATLAS .. "/" .. name)
    for _, b in ipairs(doc.blocks) do
      if b.t == "Header" then theory_titles[name] = {title = pandoc.utils.stringify(b.content), id = b.identifier}; break end
    end
  end
  local out = {}
  local fm = raw_latex("\\frontmatter"); if fm then out[#out + 1] = fm end
  for _, name in ipairs(atlas.front or {}) do append(out, front_or_back(ATLAS .. "/" .. name)) end
  if atlas.palace then append(out, palace_spread(atlas.palace, missing)) end
  local mm = raw_latex("\\mainmatter"); if mm then out[#out + 1] = mm end
  if atlas.theory then
    out[#out + 1] = header(1, "Part I: Theory", "part-i-theory")
    append(out, split_columns(parse_blocks("A field theory starts by naming a domain, a value space, an operator, boundary data, sources, and the observable projection. Waves, Green functions, scale changes, compact dimensions, and cosmological density fractions are then different uses of the same response grammar, with each physical claim carrying its own evidence label.")))
    for _, name in ipairs(atlas.theory or {}) do
      append(out, theory_chapter(ATLAS .. "/" .. name))
      local city = atlas.code_city
      if city and city.after == name and not omit.code_city then append(out, plated_section(city.file, city.plates, "C", 2, "code-city", missing)) end
    end
    out[#out + 1] = header(1, "Part II: Field Atlas", "part-ii-field-atlas")
  end
  local ordinal = {}; for i, id in ipairs(listed) do ordinal[id] = i end
  for number, sector in ipairs(atlas.sectors or {}) do
    local doc = read_markdown_doc(ATLAS .. "/" .. sector.file)
    local front = meta_to_lua(doc.meta)
    out[#out + 1] = header(1, "Sector " .. tostring(front.sector or number) .. ": " .. tostring(front.title or ""))
    -- the sector's world (ISS-087): a FLY view captured from the app, its caption in the file
    local body, world_caption = {}, nil
    for _, b in ipairs(doc.blocks) do
      if b.t == "Div" and b.classes:includes("plate") then world_caption = caption_inlines(b) else body[#body + 1] = b end
    end
    append(out, maybe_columns(body))
    if sector.world and not omit.sector_worlds then
      local src = "figures/app/voyage/" .. sector.world.id .. ".png"
      local caption = pandoc.Inlines({pandoc.Str("Figure S" .. number .. " —"), pandoc.Space()})
      if world_caption then caption:extend(world_caption) else missing[#missing + 1] = "caption for " .. sector.world.id end
      if not exists(ATLAS .. "/" .. src) then
        missing[#missing + 1] = "sector world " .. sector.world.id .. " (npm run capture -- --only voyage)"
      elseif FORMAT:match("latex") then
        local inl = pandoc.Inlines({pandoc.RawInline("latex", "\\atlasplatepage{" .. src .. "}{")})
        inl:extend(caption)
        inl:insert(pandoc.RawInline("latex", "}"))
        out[#out + 1] = pandoc.Plain(inl)
      else
        out[#out + 1] = pandoc.Para({pandoc.Image(caption, src, "", attr("", {"plate"}, {width = "100%"}))})
      end
    end
    local read_with = {}
    for _, name in ipairs(sector.read_with or {}) do
      if theory_titles[name] then read_with[#read_with + 1] = theory_titles[name] else missing[#missing + 1] = "read_with " .. name .. " is not a Part I chapter" end
    end
    local extras = {concepts = concepts or {}, reading = reading, read_with = read_with}
    for _, level_id in ipairs(sector.levels or {}) do append(out, level_spread(level_id, ordinal[level_id], labels, edges, examples, missing, paths, captions, extras)) end
    if atlas.voyage and tonumber(tostring(atlas.voyage.after_sector)) == number then append(out, voyage_part(atlas.voyage, missing, omit)) end
  end
  if atlas.questions ~= false and not omit.questions then append(out, questions_part(load_questions(), labels)) end
  append(out, models_part(models, labels))
  append(out, paths_part(paths, labels, edges, examples, missing))
  append(out, time_axis_part(eras_meta.eras or {}, labels))
  append(out, tours_part())
  local on_paths = {}; for _, p in ipairs(paths) do for _, id in ipairs(p.nodes or {}) do on_paths[id] = true end end
  for _, id in ipairs(listed) do if not on_paths[id] then missing[#missing + 1] = "level " .. id .. " is on no path" end end
  local bm = raw_latex("\\backmatter"); if bm then out[#out + 1] = bm end
  for _, name in ipairs(atlas.back or {}) do append(out, front_or_back(ATLAS .. "/" .. name)) end
  out[#out + 1] = header(1, "References", "", {"unnumbered"})
  out[#out + 1] = pandoc.Div({}, attr("refs", {}, {}))
  if #missing > 0 then io.stderr:write("atlas registry notes:\n- " .. table.concat(missing, "\n- ") .. "\n") end
  return out
end

function Pandoc(doc)
  local out = {}
  for _, block in ipairs(doc.blocks) do
    if block.t == "Div" then
      local found = false
      for _, c in ipairs(block.classes or {}) do if c == "field-atlas-registry" then found = true end end
      if found then append(out, build_atlas(doc.meta)) else out[#out + 1] = block end
    else
      out[#out + 1] = block
    end
  end
  doc.blocks = out
  doc.meta.author = doc.meta.author or pandoc.MetaInlines({pandoc.Str("Alistair Johnson")})
  doc.meta.date = doc.meta.date or pandoc.MetaInlines({pandoc.Str("2026")})
  return doc
end
