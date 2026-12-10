-- :UscIssues' check: nvim --headless --clean -l apps/nvim/tests/issues_check.lua (from U).
-- The author view opens as an outline; <CR> goes to the box in ISSUES.md; regrouping and a view's own order work.
-- A scratch view (docs/agent/views/zz-check.md) is written and removed; ISSUES.md is only read.
vim.opt.rtp:prepend(vim.fn.getcwd() .. "/apps/nvim")
local usc = require("usc")
usc.setup()
local issues = require("usc.issues")
local failed = 0
local function ok(cond, what) print((cond and "ok   " or "FAIL ") .. what); if not cond then failed = failed + 1 end end
local function wait_for(fn) return vim.wait(30000, fn, 100) end

local root = usc.root()
local S = issues.open(root, "author")
ok(wait_for(function() return S.data ~= nil end), "the author view is built (usc.py view)")
local L = vim.api.nvim_buf_get_lines(S.out, 0, -1, false)
ok(L[1] == "What needs the author" and vim.tbl_contains(L, "") and #S.data.groups >= 6, ("%d groups, %d boxes"):format(#S.data.groups, S.data.counts.boxes))
ok(#S.data.warnings == 0, "every placement in author.md finds its box")

local row = 0
for i, l in ipairs(L) do if row == 0 and l:match("^    %[.%] ") then row = i end end
vim.api.nvim_set_current_win(S.win)
vim.api.nvim_win_set_cursor(S.win, { row, 0 })
issues.go()
local target = S.at[row]
local here = vim.api.nvim_get_current_buf()
ok(vim.api.nvim_buf_get_name(here):match("ISSUES%.md$") ~= nil and vim.api.nvim_win_get_cursor(0)[1] == target
  and vim.api.nvim_buf_get_lines(here, target - 1, target, false)[1]:match("^%s*%- %[.%]") ~= nil,
  "<CR> on a box goes to its line in ISSUES.md (" .. target .. ")")

-- x ticks the box in ISSUES.md and saves; x again unticks it; n adds a dated note under it. The file ends as it began.
local file_md = root .. "/ISSUES.md"
local before = vim.fn.readfile(file_md)
vim.api.nvim_set_current_win(S.win)
vim.api.nvim_win_set_cursor(S.win, { row, 0 })
issues.toggle()
local ticked = vim.fn.readfile(file_md)[target]
issues.toggle()
local unticked = vim.fn.readfile(file_md)[target]
ok(ticked ~= before[target] and ticked:match("^%s*%- %[[ x]%]") ~= nil and unticked == before[target], "x flips the box in ISSUES.md (saved), x again flips it back")
vim.api.nvim_set_current_win(S.win)
vim.api.nvim_win_set_cursor(S.win, { row, 0 })
issues.note()
vim.cmd("stopinsert")
local nb = vim.api.nvim_get_current_buf()
local noted = vim.api.nvim_get_current_line()
ok(noted:match("^      %(%d+ %a+ %d%d:%d%d, the author%) $") ~= nil, "n opens a dated note under the box: " .. vim.trim(noted))
vim.api.nvim_buf_set_lines(nb, vim.api.nvim_win_get_cursor(0)[1] - 1, vim.api.nvim_win_get_cursor(0)[1], false, {})
vim.api.nvim_buf_call(nb, function() vim.cmd("silent write") end)
ok(table.concat(vim.fn.readfile(file_md), "\n") == table.concat(before, "\n"), "ISSUES.md as it began")
vim.wait(5000, function() return false end, 200)

local done = false
issues.set({ group = "product" }, function() done = true end)
ok(wait_for(function() return done end) and S.data.group == "product"
  and vim.tbl_contains(vim.tbl_map(function(g) return g.title end, S.data.groups), "USM"), "regrouped by product (g)")

local file = root .. "/docs/agent/views/zz-check.md"
local function write(order)
  vim.fn.writefile(vim.list_extend({ "---", "title: Check", "filter:", "  - open issue:ISS-081", "group: manual", "sort: manual", "---", "", "## First" }, order), file)
end
write({ "- ISS-081: Calibrate the stereo", "- ISS-081: Pages in, by hand" })
done = false
issues.set({ name = "zz-check" }, function() done = true end)
wait_for(function() return done end)
local first = S.data.groups[1].rows
ok(S.data.groups[1].title == "First" and first[1].boxes[1].text:match("Calibrate") and first[2].boxes[1].text:match("Pages in"),
  "a view's own order: Calibrate, then Pages")
write({ "- ISS-081: Pages in, by hand", "- ISS-081: Calibrate the stereo" })
done = false
issues.refresh(function() done = true end)
wait_for(function() return done end)
first = S.data.groups[1].rows
ok(first[1].boxes[1].text:match("Pages in") and first[2].boxes[1].text:match("Calibrate"), "lines moved in the view, the outline follows")
ok(S.data.groups[#S.data.groups].title == "Not yet placed", "the rest of the desk: Not yet placed")
vim.fn.delete(file)

-- c on an issue: its chat threads; the one chosen opens at its line (a stub chooses the first)
done = false
issues.set({ name = "author", group = "", sort = "", filter = "" }, function() done = true end)
wait_for(function() return done end)
local L2 = vim.api.nvim_buf_get_lines(S.out, 0, -1, false)
local irow = 0
for i, l in ipairs(L2) do if irow == 0 and l:match("^  ISS%-127 ") then irow = i end end
local chosen
local real_select = vim.ui.select
vim.ui.select = function(items, opts, on_choice) chosen = items[1]; on_choice(items[1]) end
vim.api.nvim_set_current_win(S.win)
vim.api.nvim_win_set_cursor(S.win, { irow, 0 })
issues.chats()
ok(wait_for(function() return chosen ~= nil and vim.api.nvim_buf_get_name(0):match("%.md$") and vim.api.nvim_buf_get_name(0):match("Inbox") end),
  "c on ISS-127 lists its chats and opens one: " .. (chosen and (chosen.date .. " " .. chosen.thread) or "none"))
ok(chosen and vim.api.nvim_win_get_cursor(0)[1] == chosen.line, "at the thread's first prompt (line " .. (chosen and chosen.line or "?") .. ")")
vim.ui.select = real_select

-- :UscIssue 81 goes to the issue's heading; :UscNew shows what changed, <CR> on an ISS id goes to it
vim.cmd("UscIssue 81")
ok(vim.api.nvim_get_current_line():match("^## ISS%-081:") ~= nil, ":UscIssue 81 goes to ISS-081")
issues.new(root, "yesterday")
ok(wait_for(function() return vim.api.nvim_buf_get_name(0):match("usc%-new") ~= nil end), ":UscNew opens what changed since yesterday")
local nl = vim.api.nvim_buf_get_lines(0, 0, -1, false)
ok(nl[1]:match("^What's new, yesterday") ~= nil, nl[1])

-- :UscRead 144 folds each run of done boxes of ISS-144 and leaves every open box and the text unfolded
vim.cmd("close")
vim.cmd("UscRead 144")
local runs = issues.read(root, 144)
local rl = vim.api.nvim_buf_get_lines(0, 0, -1, false)
local at, stop = vim.api.nvim_win_get_cursor(0)[1], #rl
for i = at + 1, #rl do if rl[i]:match("^## ISS%-%d+:") then stop = i - 1; break end end
local folded_done, open_folded, done_total = 0, 0, 0
for i = at, stop do
  local closed = vim.fn.foldclosed(i) ~= -1
  if rl[i]:match("^%s*%- %[x%]") then done_total = done_total + 1; if closed then folded_done = folded_done + 1 end end
  if rl[i]:match("^%s*%- %[ %]") and closed then open_folded = open_folded + 1 end
end
ok(rl[at]:match("^## ISS%-144:") ~= nil and #runs > 0 and folded_done == done_total and open_folded == 0,
  (":UscRead 144: %d done boxes in %d folds, no open box folded"):format(done_total, #runs))
ok(issues.foldtext ~= nil and vim.fn.foldtextresult(runs[1][1]):match("✓ %d+ done") ~= nil, "a fold reads " .. vim.fn.foldtextresult(runs[1][1]))

print(failed == 0 and "issues check: PASS" or ("issues check: %d FAILED"):format(failed))
vim.cmd(failed == 0 and "qa!" or "cq!")
