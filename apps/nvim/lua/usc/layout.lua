-- usc.layout (ISS-143): tiling inside Neovim's tile. The Soma Machine's layout language, as a tile's inside
-- (`app:nvim{v(chat*2,h(ideas,term))}`): h( side by side, v( stacked, *2 twice the share, a leaf a thing to open.
-- :UscLayout v(chat*2,h(ideas,term)); the bridge starts Neovide with it (apps/instrument/mother/wm.py).
local M = {}

-- What a leaf opens (paths from the U repository); any other name: an empty scratch buffer of that name.
M.leaves = {
  chat = function(r)
    local inbox = vim.fs.normalize(r .. "/../../Me/chats/Inbox")
    local files = vim.fn.glob(inbox .. "/*.md", false, true)
    table.sort(files)
    return files[#files]
  end,
  ideas = function(r) return vim.fs.normalize(r .. "/../../Me/chats/ideas.md") end,
  issues = function(r) return r .. "/ISSUES.md" end,
  current = function(r) return r .. "/docs/agent/CURRENT.md" end,
  census = function(r) return r .. "/TTLib/Tools/Census.lean" end,
  term = "term",
}

--- Parse a tree string (the grammar of layout-tree.js parse, insides and devices aside). Errors name where.
function M.parse(text)
  local s = tostring(text):gsub("%s+", "")
  local i = 1
  local function fail(what) error(("layout: %s at %d in %q"):format(what, i - 1, s), 0) end
  local function weight()
    if s:sub(i, i) ~= "*" then return 1 end
    local w = s:match("^%d+%.?%d*", i + 1)
    if not w or tonumber(w) <= 0 then fail("a positive weight after *") end
    i = i + 1 + #w
    return tonumber(w)
  end
  local node
  -- the snake (layout-tree.js coil): each leaf half of what is left; spiral turns clockwise, dwindle does not
  local function coil(kids, kind, depth)
    if #kids == 1 then return kids[1] end
    local head = kids[1]
    local rest = coil({ unpack(kids, 2) }, kind, depth + 1)
    rest.w = 1
    local before = kind == "dwindle" or depth % 4 < 2
    return { split = depth % 2 == 0 and "h" or "v", kids = before and { head, rest } or { rest, head } }
  end
  node = function()
    local name = s:match("^[a-z0-9][a-z0-9:-]*", i)
    if not name then fail("a leaf or h( or v(") end
    local keyword = (name == "spiral" or name == "dwindle") and s:sub(i + #name, i + #name) == "("
    if keyword or ((name == "h" or name == "v") and s:sub(i + 1, i + 1) == "(") then
      i = i + #name + 1
      local kids = {}
      while true do
        local kid = node()
        kid.w = weight()
        kids[#kids + 1] = kid
        local c = s:sub(i, i)
        i = i + 1
        if c == ")" then break end
        if c ~= "," then i = i - 1; fail(", or )") end
      end
      if keyword then return coil(kids, name, 0) end
      return { split = name, kids = kids }
    end
    i = i + #name
    return { leaf = name }
  end
  local root = node()
  root.w = weight()
  if i <= #s then fail("the end") end
  return root
end

local function open_leaf(name, r)
  local how = M.leaves[name]
  if how == "term" then return vim.cmd.terminal() end
  local file = type(how) == "function" and r and how(r)
  if file and vim.fn.filereadable(file) == 1 then return vim.cmd.edit(vim.fn.fnameescape(file)) end
  vim.cmd.enew()
  local buf = vim.api.nvim_get_current_buf()
  vim.bo[buf].buftype, vim.bo[buf].bufhidden, vim.bo[buf].swapfile = "nofile", "wipe", false
  pcall(vim.api.nvim_buf_set_name, buf, "usc-layout: " .. name)
end

-- Fill window `win` with `node`: a split makes its windows (right of / below the first), shares them by
-- weight, then fills each.
local function build(node, win, r)
  vim.api.nvim_set_current_win(win)
  if node.leaf then return open_leaf(node.leaf, r) end
  local horizontal = node.split == "h"
  local size = horizontal and vim.api.nvim_win_get_width(win) or vim.api.nvim_win_get_height(win)
  local wins = { win }
  for _ = 2, #node.kids do
    vim.api.nvim_set_current_win(wins[#wins])
    vim.cmd(horizontal and "rightbelow vsplit" or "rightbelow split")
    wins[#wins + 1] = vim.api.nvim_get_current_win()
  end
  local total = 0
  for _, k in ipairs(node.kids) do total = total + k.w end
  local gaps = #node.kids - 1 -- the separators between windows take a column (a status line a row)
  for n, k in ipairs(node.kids) do
    if n < #node.kids then
      local share = math.max(1, math.floor((size - gaps) * k.w / total + 0.5))
      if horizontal then vim.api.nvim_win_set_width(wins[n], share) else vim.api.nvim_win_set_height(wins[n], share) end
    end
  end
  for n, k in ipairs(node.kids) do build(k, wins[n], r) end
end

--- Lay out the current tab page by the tree: its windows closed but one, then split and filled.
function M.apply(text, r)
  local ok, tree = pcall(M.parse, text)
  if not ok then return vim.notify(tree, vim.log.levels.ERROR) end
  vim.cmd("silent! only")
  build(tree, vim.api.nvim_get_current_win(), r)
  vim.api.nvim_set_current_win(vim.api.nvim_tabpage_list_wins(0)[1])
  return tree
end

return M
