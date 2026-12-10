-- fieldreading.lua: the field equation's reading, chosen by the edition (ISS-142 (4), the author: "seems like this can
-- be controlled via settings, no?"). The programme reads the master equation by regime (TTLib.Core.programmeReading,
-- decided 9 Dec: one equation, both readings; TTLib.Chapters.Reading.regime: a disturbance faster than the floor's own
-- frequency kv travels, oscillating; a slower one, or a static source, is screened). Some sentences use one reading
-- (sherlock/fieldreading.py lists them, with the reading each uses, in bld/sherlock/field-readings.json). This filter
-- tags them, by the edition's setting:
--
--   field-reading: by-regime    (the default) each such sentence is tagged with its reading and that reading's regime;
--   field-reading: undecided    each is tagged with the reading it uses (the edition of 28 Nov to 9 Dec);
--   field-reading: screened     the sentences that read it oscillating are tagged as the other reading;
--   field-reading: oscillating  the sentences that read it screened are tagged as the other reading.
--
-- Metadata `field-readings` names the JSON (each book's defaults set it). A build chooses the edition's reading:
-- `make ... PANDOC="pandoc -M field-reading=screened"`. A sentence that compares both readings is never tagged.

local list, reading = nil, "by-regime"

local WORDS = { oscillating = "the oscillating reading, ∇² + k²", screened = "the screened reading, ∇² − k²" }
local REGIME = { oscillating = "its regime: ω > kv", screened = "its regime: ω < kv" }

local function load(meta)
  reading = meta["field-reading"] and pandoc.utils.stringify(meta["field-reading"]) or "by-regime"
  local path = meta["field-readings"] and pandoc.utils.stringify(meta["field-readings"])
  local f = path and io.open(path, "r")
  if not f then
    if path then io.stderr:write("fieldreading.lua: no list at " .. path .. " (run: make -C sherlock field-readings)\n") end
    return
  end
  list = {}
  for _, r in ipairs(pandoc.json.decode(f:read("a"), false)) do
    if r.kind ~= "both" then
      -- match on the sentence's opening words (the text as pandoc sees it, markup gone)
      local head = r.text:gsub("%s+", " "):sub(1, 70)
      if #head >= 30 then list[#list + 1] = { head = head, kind = r.kind } end
    end
  end
  f:close()
end

local function plain(block)
  return (pandoc.utils.stringify(block):gsub("[%*_`%$\\{}]", ""):gsub("%s+", " "))
end

local function tag(kind)
  local words = (reading == "by-regime" and ("(" .. WORDS[kind] .. ", " .. REGIME[kind] .. ")"))
    or (reading == "undecided" and ("(" .. WORDS[kind] .. ")"))
    or ("(" .. WORDS[kind] .. "; this edition reads it " .. reading .. ")")
  return pandoc.Span({ pandoc.Space(), pandoc.Emph({ pandoc.Str(words) }) }, { class = "field-reading", ["data-kind"] = kind })
end

local function mark(block)
  if not list then return nil end
  local text = plain(block)
  local kinds = {}
  for _, r in ipairs(list) do
    if (reading == "undecided" or reading == "by-regime" or r.kind ~= reading) and text:find(r.head, 1, true) then kinds[r.kind] = true end
  end
  if not next(kinds) then return nil end
  for kind in pairs(kinds) do block.content:insert(tag(kind)) end
  return block
end

return {
  { Meta = load },
  { Para = mark, Plain = mark },
}
