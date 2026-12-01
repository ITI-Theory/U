-- :UscBoard's check (ISS-144): nvim --headless --clean -l apps/nvim/tests/board_check.lua (from U).
-- The board drawn from sherlock/kanban.py (read only), a focus from the browser's board (M.focus, as the bridge calls it)
-- opens the issue beside the board without replacing it, and the lines of a made-up board.
vim.opt.rtp:prepend(vim.fn.getcwd() .. "/apps/nvim")
local usc = require("usc")
usc.setup()
local board = require("usc.board")
local failed = 0
local function ok(cond, what) print((cond and "ok   " or "FAIL ") .. what); if not cond then failed = failed + 1 end end

local S = board.open(usc.root())
ok(vim.wait(30000, function() return S.data ~= nil end, 100), "the board is read (kanban.py)")
local text = table.concat(vim.api.nvim_buf_get_lines(S.out, 0, -1, false), "\n")
ok(text:match("\nNEXT %(%d+/%d+%)") and text:match("\nIN PROGRESS %(%d+/%d+%)") and text:match("\nBACKLOG %(%d+%)"),
  "its columns, the limits on NEXT and IN PROGRESS, the backlog folded")
ok(vim.fn.maparg("m", "n", false, true).buffer == 1 or (function()
  vim.api.nvim_set_current_win(S.win); return vim.fn.maparg("m", "n", false, true).buffer == 1 end)(), "m moves a card")

vim.api.nvim_set_current_win(S.win)
board.focus("ISS-127")
vim.wait(2000, function() return vim.api.nvim_buf_get_name(0):match("ISSUES%.md$") ~= nil end, 50)
ok(vim.api.nvim_buf_is_valid(S.out) and vim.api.nvim_win_is_valid(S.win) and vim.api.nvim_win_get_buf(S.win) == S.out,
  "a focus from the browser leaves the board where it is")
ok(vim.api.nvim_get_current_line():match("^## ISS%-127:") ~= nil, "and opens the issue beside it: " .. vim.api.nvim_get_current_line():sub(1, 40))

local L, at = board.lines({ title = "B", warnings = {}, columns = {
  { id = "doing", title = "In progress", limit = 1, folded = false, cards = {
    { iid = "ISS-001", title = "One", open = 2, author = { DEV = 1, UAT = 0, RELEASE = 0 }, threads = { {} }, note = "a note" },
    { iid = "ISS-002", title = "Two", open = 0, author = {}, threads = {}, note = "" } } },
  { id = "backlog", title = "Backlog", folded = true, cards = { { iid = "ISS-003", title = "Three", open = 1, author = {}, threads = {}, note = "" } } } } })
ok(vim.tbl_contains(L, "IN PROGRESS (2/1)") and vim.tbl_contains(L, "      2 open · you: DEV 1 · 1 threads")
  and vim.tbl_contains(L, "      // a note") and vim.tbl_contains(L, "BACKLOG (1)") and not vim.tbl_contains(L, "  ISS-003 Three"),
  "a made-up board: the count over the limit, what needs the author, the note, the backlog folded")
local row = vim.fn.index(L, "  ISS-001 One") + 1
ok(at[row] == "ISS-001" and at[row + 1] == "ISS-001", "each card's lines stand for its issue")

print(failed == 0 and "board check: PASS" or ("board check: %d FAILED"):format(failed))
vim.cmd(failed == 0 and "qa!" or "cq!")
