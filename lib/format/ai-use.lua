-- ai-use.lua (ISS-137): a paper's declaration of AI use, from its front matter `ai-use:`, printed where Elsevier
-- asks for it: a section just before the references (else at the end). A statement still marked
-- `ai-use-status: draft` (Copilot's draft, the author's decision of 9 Dec) is not printed: the author approves it by
-- removing the status. sherlock/ai_use.py checks each statement against the commits it is written from.
-- List it after citeproc, so the references exist.

local stringify = pandoc.utils.stringify

local TITLE = 'Declaration of generative AI and AI-assisted technologies in the writing process'

function Pandoc(doc)
  local statement = doc.meta['ai-use']
  if not statement or (doc.meta['ai-use-status'] and stringify(doc.meta['ai-use-status']) == 'draft') then
    return nil
  end
  local section = pandoc.Blocks({ pandoc.Header(1, pandoc.Inlines(TITLE), pandoc.Attr('ai-use', { 'unnumbered' })) })
  section:extend(pandoc.read(stringify(statement), 'markdown').blocks)
  local placed = false
  local blocks = pandoc.Blocks({})
  for _, b in ipairs(doc.blocks) do
    if not placed and b.t == 'Div' and b.identifier == 'refs' then
      -- before the references' own heading, when the document gives them one
      local last = blocks[#blocks]
      if last and last.t == 'Header' then
        blocks:remove(#blocks)
        blocks:extend(section)
        blocks:insert(last)
      else
        blocks:extend(section)
      end
      placed = true
    end
    blocks:insert(b)
  end
  if not placed then
    blocks:extend(section)
  end
  doc.blocks = blocks
  return doc
end
