-- film-script.lua (ISS-117): the film script's classes (film-script-reader.lua) for LaTeX, as the books' filters
-- do theirs: the cue a margin note, each act on a new page, the scene's time flush right, the place small and grey.
-- HTML needs none of this (lib/format/film-script.css).

if not FORMAT:match("latex") then return {} end

local function esc(s)
  return (s:gsub("[\\{}%%#&_$^~]", function(c)
    return ({ ["\\"] = "\\textbackslash{}", ["^"] = "\\textasciicircum{}", ["~"] = "\\textasciitilde{}" })[c] or "\\" .. c
  end))
end

local acts = 0

return {
  {
    Header = function(h)
      if h.classes:includes("act") then
        acts = acts + 1
        if acts > 1 then return { pandoc.RawBlock("latex", "\\clearpage"), h } end
      end
      if h.classes:includes("scene") then
        h.content = h.content:walk({ Span = function(s)
          if s.classes:includes("at") then
            return { pandoc.RawInline("latex", "\\hfill{}"), pandoc.Str(pandoc.utils.stringify(s)) }
          end
        end })
        return h
      end
    end,
    Div = function(d)
      if d.classes:includes("cue") then
        return pandoc.RawBlock("latex", "\\marginpar{\\raggedright\\footnotesize\\ttfamily " .. esc(pandoc.utils.stringify(d)) .. "}")
      end
      if d.classes:includes("place") then
        return pandoc.RawBlock("latex", "{\\scriptsize\\ttfamily\\color{gray} " .. esc(pandoc.utils.stringify(d)) .. "\\par}")
      end
    end,
  },
}
