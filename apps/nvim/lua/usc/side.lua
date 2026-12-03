-- usc.side (ISS-156): a document beside its Lean, linked. The author, 3 Dec: "can you open Neovim in USM with a left and
-- right pane, the text on the left, Lean on the right? or can you link them better?" The Lean names its source
-- (`-- source: <path>`, a path from the U repository) and anchors each fact on a passage of it (`-- prose: "<text>"`,
-- a quoted string found in the source: text, not a line number, so the link survives edits to the prose).
-- :UscSide [lean file]   the source left, the Lean right; the cursor in either moves the other:
--   in the Lean, the nearest anchor at or above the cursor finds its passage on the left;
--   in the prose, the passage the cursor is in (the last anchored text at or above it) finds its first fact on the right.
-- Default file: paper/proofs/MovieFacts.lean (the River Film). Also a leaf of :UscLayout: side.
local M = {}

local function root()
  local here = vim.fs.find('ISSUES.md', { upward = true, path = vim.fn.getcwd() })[1]
  return here and vim.fs.dirname(here) or vim.fn.getcwd()
end

--- The source a Lean file names, and its anchors: { {lean_line, text}, ... } in order.
function M.anchors(lines)
  local source, out = nil, {}
  for i, l in ipairs(lines) do
    source = source or l:match('^%-%-%s*source:%s*(%S+)')
    local a = l:match('%-%-%s*prose:%s*"(.-)"')
    if a then out[#out + 1] = { i, a } end
  end
  return source, out
end

--- Where each anchor's text first appears in the source: { [text] = line }.
function M.places(src_lines, anchors)
  local at = {}
  for _, a in ipairs(anchors) do
    if not at[a[2]] then
      for j, l in ipairs(src_lines) do
        if l:find(a[2], 1, true) then at[a[2]] = j; break end
      end
    end
  end
  return at
end

--- The source line for a Lean line: the nearest anchor at or above it.
function M.to_source(anchors, at, lean_line)
  local best
  for _, a in ipairs(anchors) do
    if a[1] <= lean_line then best = a else break end
  end
  return best and at[best[2]]
end

--- The Lean line for a source line: the anchor whose passage starts last at or above it (its first fact).
function M.to_lean(anchors, at, src_line)
  local best, best_at
  for _, a in ipairs(anchors) do
    local p = at[a[2]]
    if p and p <= src_line and (not best_at or p > best_at) then best, best_at = a, p end
  end
  return best and best[1] + 1
end

local busy = false
local function follow(from_win, to_win, map)
  if busy or not vim.api.nvim_win_is_valid(to_win) then return end
  local line = map(vim.api.nvim_win_get_cursor(from_win)[1])
  if not line then return end
  busy = true
  pcall(vim.api.nvim_win_set_cursor, to_win, { line, 0 })
  vim.api.nvim_win_call(to_win, function() vim.cmd('normal! zz') end)
  busy = false
end

function M.open(file)
  local r = root()
  file = (file and file ~= '') and file or (r .. '/paper/proofs/MovieFacts.lean')
  if not file:match('^%a:[/\\]') and not file:match('^/') then file = r .. '/' .. file end
  local lean_lines = vim.fn.readfile(file)
  local source, anchors = M.anchors(lean_lines)
  if not source then
    vim.notify('usc.side: ' .. file .. ' names no source (-- source: <path>)', vim.log.levels.WARN)
    return
  end
  local src = r .. '/' .. source
  -- a fresh Neovim (the SHELL's side profile) has one empty window: use it rather than leave an empty tab behind
  local fresh = #vim.api.nvim_list_wins() == 1 and vim.api.nvim_buf_get_name(0) == '' and not vim.bo.modified
  vim.cmd((fresh and 'edit ' or 'tabnew ') .. vim.fn.fnameescape(src))
  local left = vim.api.nvim_get_current_win()
  vim.cmd('rightbelow vsplit ' .. vim.fn.fnameescape(file))
  local right = vim.api.nvim_get_current_win()
  local at = M.places(vim.fn.readfile(src), anchors)
  local missing = {}
  for _, a in ipairs(anchors) do if not at[a[2]] then missing[#missing + 1] = a[2] end end
  local group = vim.api.nvim_create_augroup('UscSide' .. right, { clear = true })
  vim.api.nvim_create_autocmd('CursorMoved', { group = group, buffer = vim.api.nvim_win_get_buf(right),
    callback = function() follow(right, left, function(l) return M.to_source(anchors, at, l) end) end })
  vim.api.nvim_create_autocmd('CursorMoved', { group = group, buffer = vim.api.nvim_win_get_buf(left),
    callback = function() follow(left, right, function(l) return M.to_lean(anchors, at, l) end) end })
  -- the anchors lit, so a reader sees where the links are
  vim.api.nvim_win_call(right, function() vim.fn.matchadd('Special', [[--\s*prose:\s*".\{-}"]]) end)
  vim.notify(('usc.side: %d links%s'):format(#anchors, #missing > 0 and (', not found in the prose: ' .. table.concat(missing, '; ')) or ''))
  return { left = left, right = right, anchors = anchors, at = at, missing = missing }
end

return M
