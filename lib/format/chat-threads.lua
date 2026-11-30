-- A chat marked up by its threads (ISS-136; the author at the UAT of the first chat imported one at a time, 30 Nov:
-- "how would we review this without this chat ... maybe I need to see a markup of the doc"). The chat's own Markdown,
-- each of the author's turns wrapped and coloured by its thread (the first thread its colour, every thread a badge),
-- the threads listed beside it with their fates and prompts. Private: built from Me/chats into bld/, never committed
-- (`make -C sherlock chat-markup CHAT=STAMP`). Read only for now: the affidavit is not written.
-- Metadata chat-outline names the JSON of `python sherlock/chats.py outline FILE` (prompts, threads, all prompts).
-- A turn starts at a heading "you asked" (AI Exporter), "Author ..." (Takeout, Copilot) or "User ..." (VS Code).

local PALETTE = { "#00c853", "#ff9100", "#2979ff", "#d500f9", "#ff1744", "#00b8d4", "#ffd600", "#76ff03", "#f50057",
  "#651fff", "#1de9b6", "#ff6d00" }
local FATE = { implemented = "BUILT", queued = "QUEUED", parked = "PARKED", discarded = "A DEAD END", untriaged = "NOT YET ROUTED" }

local outline

local function load(meta)
  local path = meta["chat-outline"] and pandoc.utils.stringify(meta["chat-outline"])
  if not path then return end
  local f = io.open(path, "r")
  if not f then return end
  outline = pandoc.json.decode(f:read("a"), false)
  f:close()
end

local function starts_turn(b)
  if b.t ~= "Header" then return false end
  local s = pandoc.utils.stringify(b):lower()
  return s == "you asked" or s:match("^author") ~= nil or s:match("^user") ~= nil
end

local function int(x)
  return math.floor(tonumber(x) or 0)
end

function Pandoc(doc)
  load(doc.meta)
  if not outline then
    return doc
  end
  -- each thread its colour; each prompt the threads that cover it
  local colour, of = {}, {}
  for k, t in ipairs(outline.threads or {}) do
    colour[t.id] = PALETTE[(k - 1) % #PALETTE + 1]
    for _, p in ipairs(t.all or {}) do
      local n = int(p)
      of[n] = of[n] or {}
      table.insert(of[n], t)
    end
  end
  local time = {}
  for _, p in ipairs(outline.prompts or {}) do
    time[int(p.index)] = p.time
  end

  -- the threads, beside the chat
  local side = { pandoc.Header(2, "The threads"),
    pandoc.Para { pandoc.Str(("%d prompts, %d threads. Click a thread to light its prompts."):format(#(outline.prompts or {}), #(outline.threads or {}))) } }
  for _, t in ipairs(outline.threads or {}) do
    local ps = {}
    for _, p in ipairs(t.all or {}) do ps[#ps + 1] = tostring(int(p)) end
    local first = (t.all and t.all[1]) and ("#p" .. int(t.all[1])) or "#"
    side[#side + 1] = pandoc.Div({
      pandoc.Para { pandoc.Span(pandoc.Str(" "), { class = "swatch", style = "background:" .. colour[t.id] }),
        pandoc.Link(pandoc.Strong(pandoc.Str(t.id)), first), pandoc.Space(),
        pandoc.Span(pandoc.Str(FATE[t.disposition] or t.disposition), { class = "fate fate-" .. t.disposition }),
        pandoc.Space(), pandoc.Str(t.ref ~= "" and t.ref or "") },
      pandoc.Para { pandoc.Str(t.topic) },
      pandoc.Para { pandoc.Emph(pandoc.Str("prompts " .. table.concat(ps, ", "))) },
    }, { class = "thread", ["thread"] = t.id })
  end

  -- the chat: each turn wrapped, coloured by its first thread, badged with all of them
  local out, cur, n = {}, nil, 0
  local function close()
    if cur then out[#out + 1] = cur end
  end
  for _, b in ipairs(doc.blocks) do
    if starts_turn(b) then
      close()
      n = n + 1
      local ts = of[n] or {}
      local ids, badges = {}, { pandoc.Strong(pandoc.Str(("PROMPT %d"):format(n))), pandoc.Space(), pandoc.Str(time[n] or "") }
      for _, t in ipairs(ts) do
        ids[#ids + 1] = t.id
        badges[#badges + 1] = pandoc.Space()
        badges[#badges + 1] = pandoc.Span(pandoc.Str(t.id), { class = "badge", style = "background:" .. colour[t.id] })
      end
      if #ts == 0 then
        badges[#badges + 1] = pandoc.Space()
        badges[#badges + 1] = pandoc.Span(pandoc.Str("no thread"), { class = "badge none" })
      end
      cur = pandoc.Div({ pandoc.Para(badges) }, { id = "p" .. n, class = "turn" .. (#ts == 0 and " loose" or ""),
        ["threads"] = table.concat(ids, " "), style = #ts > 0 and ("border-left-color:" .. colour[ts[1].id]) or nil })
    elseif cur then
      cur.content:insert(b)
    else
      out[#out + 1] = b
    end
  end
  close()
  local page = pandoc.Div({
    pandoc.Div(side, { class = "side" }),
    pandoc.Div(out, { class = "chat" }),
  }, { class = "chat-markup" })
  return pandoc.Pandoc({ page }, doc.meta)
end
