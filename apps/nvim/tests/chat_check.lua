-- :UscChat's check (ISS-129): nvim --headless --clean -l apps/nvim/tests/chat_check.lua (from U).
-- A made-up chat in a scratch folder: opened with its outline, <CR> goes to a prompt, and a prompt appended to the
-- file (as HAL copilot save does) reaches the buffer and the outline by itself. No real chat is read.
vim.opt.rtp:prepend(vim.fn.getcwd() .. "/apps/nvim")
local usc = require("usc")
usc.setup()
local chat = require("usc.chat")
local failed = 0
local function ok(cond, what) print((cond and "ok   " or "FAIL ") .. what); if not cond then failed = failed + 1 end end

local dir = vim.fn.tempname()
vim.fn.mkdir(dir, "p")
local file = dir .. "/20990101_000000_check.md"
local function prompt(t, text, answer) return { "## User - " .. t, "", text, "", "---", "", "## Assistant - " .. t, "", answer or "An answer.", "", "---", "" } end
local head = { "---", "type: ai_chat_copilot", "title: Check", "source: GitHub Copilot (VS Code)", 'date: "2099-01-01"', "---", "", "# Check", "", "---", "" }
vim.fn.writefile(vim.list_extend(vim.list_extend(vim.deepcopy(head),
  prompt("2099-01-01T10:00:00.000Z", "The first question.", "An answer. Would you like the tables?")),
  prompt("2099-01-01T10:05:00.000Z", "Yes, the second question.", "An answer. Shall I draw the lighthouse next?")), file)

local S = chat.open(usc.root(), file)
ok(vim.wait(20000, function() return S.outline ~= nil end, 100), "the outline is built (chats.py outline)")
local lines = vim.api.nvim_buf_get_lines(S.out, 0, -1, false)
local text = table.concat(lines, "\n")
ok(text:match("2 prompts, 0 threads %(no affidavit yet%)") ~= nil, "two prompts, no affidavit: " .. (lines[2] or ""))
ok(text:match("\n  002 10:05  Yes, the second question%.") ~= nil, "each prompt with its time and first words")
ok(text:match("BRANCHES NOT TAKEN %(1%)\n  ⑂ 002  Shall I draw the lighthouse next%?") ~= nil and not text:match("tables"),
  "the branch stack: the offer not taken, not the one answered yes")

local row = vim.fn.indexof(lines, 'v:val =~ "^  002"') + 1
vim.api.nvim_set_current_win(vim.fn.bufwinid(S.out))
vim.api.nvim_win_set_cursor(0, { row, 0 })
vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<CR>", true, false, true), "x", false)
local at = vim.api.nvim_win_get_cursor(S.win)[1]
ok(vim.api.nvim_get_current_win() == S.win and vim.api.nvim_buf_get_lines(S.buf, at - 1, at, false)[1]:match("^## User") ~= nil,
  "<CR> on a prompt goes to it in the chat (line " .. at .. ")")

vim.api.nvim_win_set_cursor(S.win, { vim.api.nvim_buf_line_count(S.buf), 0 })
vim.fn.writefile(prompt("2099-01-01T10:09:00.000Z", "A third, saved later."), file, "a")
ok(vim.wait(20000, function() return S.outline and #S.outline.prompts == 3 end, 100), "a prompt saved to the file reaches the outline")
local last = vim.api.nvim_buf_get_lines(S.buf, -1, -1, false)
ok(vim.api.nvim_buf_line_count(S.buf) > 30 and vim.api.nvim_win_get_cursor(S.win)[1] == vim.api.nvim_buf_line_count(S.buf),
  "the chat buffer reloaded, following its end")

local L = chat.lines({ file = "20990101_000000_check.md", title = "Check", affidavit = true, prompts = {},
  threads = { { id = "a", topic = "A thread", disposition = "implemented", prompts = { 1, 2 }, line = 12, ref = "Me 72faf78" },
              { id = "b", topic = "Another", disposition = "untriaged", prompts = { 3, 3 }, line = 30, ref = "" },
              { id = "c", topic = "Queued", disposition = "queued", prompts = { 4, 4 }, line = 40, ref = "ISS-081" } } })
ok(vim.tbl_contains(L, "  done    A thread  (1-2)") and vim.tbl_contains(L, "  open    Another  (3)")
  and vim.tbl_contains(L, "  queued  Queued  (4)  → ISS-081"), "threads with their fates, and their issue")
ok(vim.fn.maparg("i", "n", false, true).buffer == 1 or (function()
  vim.api.nvim_set_current_win(vim.fn.bufwinid(S.out)); return vim.fn.maparg("i", "n", false, true).buffer == 1 end)(),
  "i in the chat outline: the thread's issue")

if S.watch then S.watch:stop() end
vim.fn.delete(dir, "rf")
print(failed == 0 and "chat check: PASS" or ("chat check: %d FAILED"):format(failed))
vim.cmd(failed == 0 and "qa!" or "cq!")
