-- film-script-reader.lua (ISS-117): the compiled film read as a play script, "if I want to read this in myself,
-- bingo, there is the film script". A pandoc custom reader: the timeline (bld/film/<tour>.<score>.<viewer>
-- .timeline.json, scripts/compile-film.mjs) becomes pandoc's document, so pandoc writes it (HTML, PDF), as it does
-- the books; nothing here writes markup.
--
--   ACT        a new act begins with each CUT (the elevators, dives and doorways move on; a cut breaks: a best
--              guess, `ACT_BREAKS` below)
--   SCENE      each place: its scene's name and when it starts
--   cue        the move into it (ELEVATOR, 2 s, on the bar), a div of class `cue` (the template sets it in the
--              margin)
--   narration  what the reader says there, as written, with when the voice speaks it
--
--   pandoc -f lib/format/film-script-reader.lua bld/film/X.timeline.json -s --template ... -o X.script.html
--   make film-script FILM=bld/film/X.timeline.json

local ACT_BREAKS = { cut = true }
local ROMAN = { "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI", "XII", "XIII", "XIV", "XV",
  "XVI", "XVII", "XVIII", "XIX", "XX" }

local function clock(s)
  s = math.max(0, s or 0)
  return string.format("%d:%02d", math.floor(s / 60), math.floor(s % 60))
end

local function name(slug)
  local s = (slug or ""):gsub("%-", " ")
  return (s:gsub("^%l", string.upper))
end

local function words(text)
  return pandoc.read(text or "", "markdown").blocks
end

function Reader(input)
  local t = pandoc.json.decode(tostring(input), false)
  local into = {}
  for _, tr in ipairs(t.transitions or {}) do into[math.floor(tr.to)] = tr end
  local blocks, act = {}, 0
  local function new_act(at)
    act = act + 1
    blocks[#blocks + 1] = pandoc.Header(1, { pandoc.Str("ACT " .. (ROMAN[act] or tostring(act))) },
      pandoc.Attr("act-" .. act, { "act" }, { at = clock(at) }))
  end
  for i, p in ipairs(t.places or {}) do
    local index = math.floor(p.index or (i - 1))
    local tr = into[index]
    if i == 1 or (tr and ACT_BREAKS[tr.kind]) then new_act(p.from) end
    blocks[#blocks + 1] = pandoc.Header(2, { pandoc.Str("SCENE " .. (index + 1) .. ". " .. name(p.scene)),
      pandoc.Space(), pandoc.Span({ pandoc.Str(clock(p.from)) }, pandoc.Attr("", { "at" })) },
      pandoc.Attr("scene-" .. (index + 1), { "scene" }))
    if tr then
      local cue = string.upper(tr.kind or "cut")
      if tr.seconds then cue = cue .. ", " .. string.format("%g", tr.seconds) .. " s" end
      if tr.sync and tr.sync ~= "now" then cue = cue .. ", on the " .. tr.sync end
      blocks[#blocks + 1] = pandoc.Div({ pandoc.Plain({ pandoc.Str(cue) }) }, pandoc.Attr("", { "cue" }))
    end
    blocks[#blocks + 1] = pandoc.Div({ pandoc.Plain({ pandoc.Code(p.view or "") }) }, pandoc.Attr("", { "place" }))
    local said = words(p.say)
    if p.speech and p.speech.from then
      table.insert(said, 1, pandoc.Div({ pandoc.Plain({ pandoc.Emph({ pandoc.Str("(the voice, " .. clock(p.speech.from) ..
        "–" .. clock(p.speech.to) .. ")") }) }) }, pandoc.Attr("", { "direction" })))
    end
    blocks[#blocks + 1] = pandoc.Div(said, pandoc.Attr("", { "narration" }))
  end
  local meta = {
    title = pandoc.MetaInlines({ pandoc.Str("The script: " .. name(t.tour)) }),
    subtitle = pandoc.MetaInlines({ pandoc.Str(string.format("the score %s, the viewer %s; %s minutes, %d scenes, %d acts",
      t.score or "?", t.viewer or "?", tostring(t.minutes or "?"), #(t.places or {}), act)) }),
    date = pandoc.MetaInlines({ pandoc.Str("compiled " .. tostring(t.compiled or "")) }),
    note = pandoc.MetaInlines({ pandoc.Str(t.note or "") }),
  }
  return pandoc.Pandoc(blocks, meta)
end
