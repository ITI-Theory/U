-- axioms.lua (ISS-141): the programme's axioms laid out from their data (bld/sherlock/axioms.json, sherlock/axioms.py).
--
--   ::: {.axioms kind="axiom"} :::        paper/proofs' axioms (kind="assumption": FieldAxioms' named assumptions)
--
-- Each: its name, where it is, what it says (the statement as Lean prints it, then its own doc comment), what rests on
-- it (the Lean that uses it, the model's claims whose state names it) and the documents that name it. The metadata
-- field `axioms-data` names the file. Nothing is judged or counted here: every entry is the data's.

local data

local function code_list(xs)
  if #xs == 0 then return { pandoc.Str("nothing") } end
  local out = {}
  for i, x in ipairs(xs) do
    if i > 1 then out[#out + 1] = pandoc.Str(", ") end
    out[#out + 1] = pandoc.Code(x)
  end
  return out
end

local function entry(a)
  local blocks = { pandoc.Header(3, { pandoc.Code(a.name) }) }
  blocks[#blocks + 1] = pandoc.Para({ pandoc.Strong({ pandoc.Str("Where:") }), pandoc.Space(),
    pandoc.Code(a.file .. ":" .. math.floor(a.line)), pandoc.Str(" (" .. a.module .. ")") })
  blocks[#blocks + 1] = pandoc.CodeBlock(a.statement ~= "" and a.statement or "(no statement)", pandoc.Attr("", { "lean" }))
  if a.trivial then
    blocks[#blocks + 1] = pandoc.Para({ pandoc.Emph({ pandoc.Str("It asserts only True: nothing can rest on it.") }) })
  end
  if a.doc ~= "" then
    blocks[#blocks + 1] = pandoc.BlockQuote(pandoc.read(a.doc, "markdown").blocks)
  end
  local rests = { pandoc.Strong({ pandoc.Str("Rests on it:") }), pandoc.Space() }
  if #a.lean == 0 and #a.claims == 0 then
    rests[#rests + 1] = pandoc.Str("nothing, in the Lean or in the model.")
  else
    rests[#rests + 1] = pandoc.Str("the Lean: ")
    for _, x in ipairs(code_list(a.lean)) do rests[#rests + 1] = x end
    rests[#rests + 1] = pandoc.Str("; the model's claims: ")
    for _, x in ipairs(code_list(a.claims)) do rests[#rests + 1] = x end
    rests[#rests + 1] = pandoc.Str(".")
  end
  blocks[#blocks + 1] = pandoc.Para(rests)
  local named = { pandoc.Strong({ pandoc.Str("Named in:") }), pandoc.Space() }
  for _, x in ipairs(code_list(a.cited)) do named[#named + 1] = x end
  blocks[#blocks + 1] = pandoc.Para(named)
  return blocks
end

return {
  { Meta = function(meta)
      local path = meta["axioms-data"] and pandoc.utils.stringify(meta["axioms-data"])
      local f = path and io.open(path, "r")
      if not f then
        io.stderr:write("axioms.lua: no data at " .. tostring(path) .. " (run: make -C sherlock axioms)\n")
        return
      end
      data = pandoc.json.decode(f:read("a"), false)
      f:close()
    end },
  { Div = function(div)
      if not div.classes:includes("axioms") then return nil end
      if not data then return pandoc.Para({ pandoc.Emph({ pandoc.Str("(the axioms' data is not built)") }) }) end
      local kind = div.attributes["kind"] or "axiom"
      local out = {}
      for _, a in ipairs(data.axioms) do
        if a.kind == kind then
          for _, b in ipairs(entry(a)) do out[#out + 1] = b end
        end
      end
      return out
    end },
}
