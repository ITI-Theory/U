-- :UscBoard (ISS-144; the author, 1 Dec: "rather than X hundred items ... 6, some in progress, some on hold ... in
-- neovim, and in a browser beside it, paired"): the kanban of the issues as a side buffer, the same board as the
-- browser's (board.html); sherlock/kanban.py does the work, nothing is parsed here. Keys in the board:
--   <CR> the issue in ISSUES.md    m move the card (next, doing, hold, uat, backlog)    o the board in the browser
--   b the backlog shown or folded    R read again    q close
-- Paired through MOTHER's bridge: the card under the cursor here, or the issue the cursor is in ISSUES.md, is lit on
-- the browser's board; a click there opens the issue here (the bridge calls M.focus through usc-vim's pipe).
local M = { bridge = "http://127.0.0.1:8765" }

local ns = vim.api.nvim_create_namespace("usc-board")
local S = { backlog = false }
local COLUMNS = { "next", "doing", "hold", "uat", "backlog" }

local function run(args, on_done)
  local cmd = { "python", "sherlock/kanban.py" }
  vim.list_extend(cmd, args)
  vim.system(cmd, { cwd = S.root, text = true, env = { PYTHONIOENCODING = "utf-8" } }, vim.schedule_wrap(function(res)
    local ok, data = pcall(vim.json.decode, res.stdout or "")
    if not ok or type(data) ~= "table" then
      return vim.notify("USC: the board failed: " .. vim.trim(res.stderr or res.stdout or ""), vim.log.levels.ERROR)
    end
    on_done(data)
  end))
end

local function cut(s, n) return #s > n and (s:sub(1, n - 1) .. "…") or s end

--- The board's lines, and for each the issue it stands for.
function M.lines(b, backlog)
  local L, at, kind = {}, {}, {}
  local function add(text, iid, k) L[#L + 1] = text; at[#L] = iid; kind[#L] = k end
  add(b.title, nil, "title")
  add("<CR> go  m move  o browser  b backlog  R reload  q close", nil, "meta")
  for _, w in ipairs(b.warnings or {}) do add("! " .. w, nil, "warn") end
  for _, c in ipairs(b.columns) do
    add("", nil, nil)
    local n, limit = #c.cards, c.limit ~= vim.NIL and c.limit or nil
    add(("%s %s"):format(c.title:upper(), limit and ("(%d/%d)"):format(n, limit) or ("(%d)"):format(n)),
      nil, limit and n > limit and "over" or "column")
    if not c.folded or (c.id == "backlog" and backlog) then
      for _, x in ipairs(c.cards) do
        local need = {}
        for _, k in ipairs({ "DEV", "UAT", "RELEASE" }) do
          if (x.author[k] or 0) > 0 then need[#need + 1] = k .. " " .. x.author[k] end
        end
        add(("  %s %s"):format(x.iid, cut(x.title, 60)), x.iid, "card")
        local sub = ("      %d open%s%s"):format(x.open, #need > 0 and (" · you: " .. table.concat(need, ", ")) or "",
          #x.threads > 0 and (" · " .. #x.threads .. " threads") or "")
        add(sub, x.iid, #need > 0 and "need" or "sub")
        if x.note ~= "" and not c.folded then add("      // " .. cut(x.note, 70), x.iid, "note") end
      end
    end
  end
  return L, at, kind
end

local HL = { title = "Title", meta = "Comment", warn = "DiagnosticWarn", column = "Statement", over = "DiagnosticError",
  card = "Identifier", need = "DiagnosticHint", sub = "Comment", note = "Comment" }

local function draw(b)
  if not (S.out and vim.api.nvim_buf_is_valid(S.out)) then return end
  local L, at, kind = M.lines(b, S.backlog)
  S.at, S.data = at, b
  vim.bo[S.out].modifiable = true
  vim.api.nvim_buf_set_lines(S.out, 0, -1, false, L)
  vim.bo[S.out].modifiable = false
  vim.api.nvim_buf_clear_namespace(S.out, ns, 0, -1)
  for i, k in pairs(kind) do
    if HL[k] then vim.api.nvim_buf_add_highlight(S.out, ns, HL[k], i - 1, 0, -1) end
  end
end

function M.refresh(on_done)
  run({}, function(b) draw(b); if on_done then on_done(b) end end)
end

-- The bridge is told which issue is in focus here (the browser's board lights it). Quiet when no bridge answers.
local function post_focus(iid)
  if not iid or iid == S.sent or iid == S.came then return end
  S.sent = iid
  vim.system({ "curl", "-s", "--max-time", "2", "-X", "POST", "-H", "Content-Type: application/json",
    "-d", vim.json.encode({ iid = iid, from = "nvim" }), M.bridge .. "/board/focus" }, { text = true })
end

local function here()
  if S.out and vim.api.nvim_get_current_buf() == S.out then
    return S.at and S.at[vim.api.nvim_win_get_cursor(0)[1]]
  end
  if vim.api.nvim_buf_get_name(0):match("ISSUES%.md$") then
    local row = vim.api.nvim_win_get_cursor(0)[1]
    for i = row, 1, -1 do
      local m = (vim.api.nvim_buf_get_lines(0, i - 1, i, false)[1] or ""):match("^## (ISS%-%d+):")
      if m then return m end
    end
  end
end

-- The window beside the board (never the board's own: the issue would replace it), made if there is none.
local function beside()
  if not (S.win and vim.api.nvim_win_is_valid(S.win)) then return end
  for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if w ~= S.win and vim.api.nvim_win_get_config(w).relative == "" then return vim.api.nvim_set_current_win(w) end
  end
  vim.api.nvim_set_current_win(S.win)
  vim.cmd("rightbelow vsplit")
end

--- Called by the bridge (usc-vim's pipe) when a card is clicked on the browser's board: the issue opened here.
function M.focus(iid)
  vim.schedule(function()
    S.came, S.sent = iid, nil
    beside()
    if S.root then require("usc.issues").jump(S.root, iid) end
    if S.out and vim.api.nvim_buf_is_valid(S.out) and S.at then
      for row, x in pairs(S.at) do
        if x == iid then
          for _, w in ipairs(vim.fn.win_findbuf(S.out)) do vim.api.nvim_win_set_cursor(w, { row, 0 }) end
          break
        end
      end
    end
    vim.defer_fn(function() S.came = nil end, 1500)
  end)
  return "ok"
end

function M.go()
  local iid = S.at and S.at[vim.api.nvim_win_get_cursor(0)[1]]
  if not iid then return end
  beside()
  require("usc.issues").jump(S.root, iid)
end

function M.move(column)
  local iid = S.at and S.at[vim.api.nvim_win_get_cursor(0)[1]]
  if not iid then return vim.notify("USC: no card on this line") end
  local function to(col)
    if not col then return end
    run({ "move", iid, col }, function(r)
      vim.notify(r.ok and ("USC: %s %s → %s"):format(iid, r.from, r.to) or ("USC: not moved: " .. (r.error or "")))
      M.refresh()
    end)
  end
  if column then return to(column) end
  vim.ui.select(COLUMNS, { prompt = iid .. " to" }, to)
end

function M.browser()
  local base = require("usc").app and require("usc").app() or nil
  if not base or not base:match("^http://127%.0%.0%.1") then
    return vim.notify("USC: the board needs the app running locally (npm run dev in the Soma Machine) and the bridge",
      vim.log.levels.WARN)
  end
  vim.ui.open(base .. "board.html")
end

function M.open(root)
  if not root then return vim.notify("USC: not inside the U repository (set $USC_U)", vim.log.levels.WARN) end
  S.root = root
  if not (S.out and vim.api.nvim_buf_is_valid(S.out) and S.win and vim.api.nvim_win_is_valid(S.win)) then
    vim.cmd("topleft 64vnew")
    S.out, S.win = vim.api.nvim_get_current_buf(), vim.api.nvim_get_current_win()
    vim.bo[S.out].buftype, vim.bo[S.out].bufhidden, vim.bo[S.out].swapfile = "nofile", "wipe", false
    pcall(vim.api.nvim_buf_set_name, S.out, "usc-board")
    vim.wo[S.win].wrap, vim.wo[S.win].number, vim.wo[S.win].cursorline = false, false, true
    local function map(k, f, d) vim.keymap.set("n", k, f, { buffer = S.out, desc = "USC board: " .. d }) end
    map("<CR>", M.go, "the issue in ISSUES.md")
    map("m", function() M.move() end, "move the card")
    map("o", M.browser, "the board in the browser")
    map("b", function() S.backlog = not S.backlog; if S.data then draw(S.data) end end, "the backlog")
    map("R", function() M.refresh() end, "read again")
    map("q", function() vim.api.nvim_win_close(S.win, true) end, "close")
    vim.api.nvim_create_autocmd("CursorHold", {
      group = vim.api.nvim_create_augroup("usc-board", { clear = true }),
      callback = function() if S.out and vim.api.nvim_buf_is_valid(S.out) then post_focus(here()) end end,
    })
    vim.api.nvim_create_autocmd("BufWritePost", {
      group = vim.api.nvim_create_augroup("usc-board-write", { clear = true }),
      pattern = { "ISSUES.md", "board.md" },
      callback = function() if S.out and vim.api.nvim_buf_is_valid(S.out) then M.refresh() end end,
    })
  end
  M.refresh()
  return S
end

M.state = S
return M
