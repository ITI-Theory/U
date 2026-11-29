-- The chats as a reference (ISS-136): each chat a page, its threads with what became of them, like the HTML pages
-- of a class library. Reads the chronicle (bld/sherlock/chronicle.json, `python sherlock/chats.py chronicle`): public
-- by design, nothing quoted from a chat; personal threads counted only, Ops and duplicates left out.
--   ::: {.chats-index} :::   every chat: its date, threads and their fates, linked to its page
--   ::: {.chats-page} :::    one chat's threads (metadata chat-stamp), with each thread's product, fate and ref
-- Metadata chats-data names the JSON. Nothing is typed: a missing file gives a note, not an error.

local data

local function load(meta)
  local path = meta["chats-data"] and pandoc.utils.stringify(meta["chats-data"])
  if not path then return end
  local f = io.open(path, "r")
  if not f then return end
  data = pandoc.json.decode(f:read("a"), false)
  f:close()
end

local FATES = { "implemented", "queued", "parked", "discarded", "untriaged" }

local function chats()
  local by, order = {}, {}
  for _, m in ipairs(data.months) do
    for _, t in ipairs(m.threads) do
      if not by[t.chat] then
        by[t.chat] = { stamp = t.chat, date = t.date, origin = t.origin, threads = {} }
        order[#order + 1] = t.chat
      end
      table.insert(by[t.chat].threads, t)
    end
  end
  table.sort(order, function(a, b) return a > b end)
  return by, order
end

local function str(x)
  if math.type(x) == "float" and x == math.floor(x) then x = ("%d"):format(x) end
  return pandoc.Inlines { pandoc.Str(tostring(x or "")) }
end

local function grid(headers, rows, widths)
  local aligns, head, body = {}, {}, {}
  for i, h in ipairs(headers) do aligns[i] = pandoc.AlignDefault; head[i] = pandoc.Plain(str(h)) end
  for _, r in ipairs(rows) do
    local row = {}
    for i, c in ipairs(r) do row[i] = pandoc.Plain(type(c) == "table" and c or str(c)) end
    body[#body + 1] = row
  end
  return pandoc.utils.from_simple_table(pandoc.SimpleTable({}, aligns, widths, head, body))
end

local function fates(threads)
  local n, parts = {}, {}
  for _, t in ipairs(threads) do n[t.disposition] = (n[t.disposition] or 0) + 1 end
  for _, f in ipairs(FATES) do
    if n[f] then parts[#parts + 1] = n[f] .. " " .. f end
  end
  return table.concat(parts, ", ")
end

local function absent()
  return pandoc.Blocks { pandoc.Para { pandoc.Emph { pandoc.Str(
    "The chronicle was not built here (python sherlock/chats.py chronicle).") } } }
end

local function index()
  local by, order = chats()
  local all, rows = {}, {}
  for _, s in ipairs(order) do
    local c = by[s]
    for _, t in ipairs(c.threads) do all[#all + 1] = t end
    local products, seen = {}, {}
    for _, t in ipairs(c.threads) do
      if not seen[t.product] then seen[t.product] = true; products[#products + 1] = t.product end
    end
    table.sort(products)
    rows[#rows + 1] = { c.date, pandoc.Inlines { pandoc.Link(s, s .. ".html") }, c.origin,
                        table.concat(products, ", "), #c.threads, fates(c.threads) }
  end
  return pandoc.Blocks {
    pandoc.Para(str(#order .. " chats, " .. #all .. " threads: " .. fates(all) .. ". "
      .. ("%d personal threads counted, not listed; %d Ops threads and %d duplicates left out."):format(
        data.private_counted, data.ops_left_out, data.duplicates_left_out))),
    grid({ "Date", "Chat", "Origin", "Products", "Threads", "What became of them" }, rows,
         { 0.1, 0.16, 0.1, 0.14, 0.08, 0.42 }) }
end

local function page(stamp)
  local by = chats()
  local c = by[stamp]
  if not c then return pandoc.Blocks { pandoc.Para(str("No public threads for chat " .. stamp .. ".")) } end
  local rows = {}
  for _, t in ipairs(c.threads) do
    local p = t.prompts or {}
    local a, b = p[1] and ("%d"):format(p[1]), p[2] and ("%d"):format(p[2])
    local prompts = not a and "" or ((a == b or not b) and a or (a .. "-" .. b))
    rows[#rows + 1] = { t.thread, t.topic, t.product, t.disposition, t.ref, table.concat(t.concepts or {}, ", "), prompts }
  end
  return pandoc.Blocks {
    pandoc.Para { pandoc.Str(c.date .. ", " .. c.origin .. ": " .. #c.threads .. " threads (" .. fates(c.threads) .. "). "),
                  pandoc.Link("All the chats", "index.html"), pandoc.Str(".") },
    grid({ "Thread", "Topic", "Product", "Fate", "Ref", "Concepts", "Prompts" }, rows,
         { 0.14, 0.34, 0.06, 0.09, 0.15, 0.14, 0.08 }) }
end

local stamp

return {
  { Meta = function(meta)
      load(meta)
      stamp = meta["chat-stamp"] and pandoc.utils.stringify(meta["chat-stamp"])
      if stamp and not meta.title then meta.title = pandoc.MetaString("Chat " .. stamp) end
      return meta
    end },
  { Div = function(div)
      if div.classes:includes("chats-index") then return data and index() or absent() end
      if div.classes:includes("chats-page") then return data and page(stamp or "") or absent() end
    end },
}
