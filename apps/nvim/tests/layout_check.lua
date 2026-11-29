-- usc.layout's check: nvim --headless --clean -l apps/nvim/tests/layout_check.lua (from the U repository)
vim.opt.rtp:prepend(vim.fn.getcwd() .. "/apps/nvim")
local L = require("usc.layout")
local failed = 0
local function ok(cond, what) print((cond and "ok   " or "FAIL ") .. what); if not cond then failed = failed + 1 end end

local t = L.apply("v(issues*2,h(current,notes))", vim.fn.getcwd())
ok(t and t.split == "v" and #t.kids == 2, "the tree parsed")
local wins = vim.api.nvim_tabpage_list_wins(0)
ok(#wins == 3, ("three windows: %d"):format(#wins))
local name = function(w) return vim.fs.basename(vim.api.nvim_buf_get_name(vim.api.nvim_win_get_buf(w))) end
ok(name(wins[1]) == "ISSUES.md" and name(wins[2]) == "CURRENT.md", ("issues on top, current beneath: %s, %s"):format(name(wins[1]), name(wins[2])))
ok(name(wins[3]) == "usc-layout: notes", "an unknown leaf: a scratch buffer of its name")
local h1, h2 = vim.api.nvim_win_get_height(wins[1]), vim.api.nvim_win_get_height(wins[2])
ok(math.abs(h1 - 2 * h2) <= 2, ("the top twice as tall: %d and %d"):format(h1, h2))
local w2, w3 = vim.api.nvim_win_get_width(wins[2]), vim.api.nvim_win_get_width(wins[3])
ok(math.abs(w2 - w3) <= 1, ("the bottom halves: %d and %d"):format(w2, w3))
local layout = vim.fn.winlayout()
ok(layout[1] == "col" and layout[2][2][1] == "row", "winlayout: a column over a row")

L.apply("h(a,b,c)", nil)
ok(#vim.api.nvim_tabpage_list_wins(0) == 3, "applied again: the old windows replaced")
local sp = L.parse("spiral(a,b,c,d)")
ok(sp.split == "h" and sp.kids[1].leaf == "a" and sp.kids[2].split == "v" and sp.kids[2].kids[2].kids[2].leaf == "c",
  "spiral: half each, turning clockwise (the same tree as layout-tree.js)")
L.apply("spiral(a,b,c,d,e)", nil)
ok(#vim.api.nvim_tabpage_list_wins(0) == 5, "the snake applied: five windows")
ok(L.parse("dwindle(a,b,c)").kids[2].kids[1].leaf == "b", "dwindle: always the same side")
for _, bad in ipairs({ "v(a,", "h()", "a*0", "h(a,b)x" }) do
  local good, err = pcall(L.parse, bad)
  ok(not good and tostring(err):match("^layout:"), ("malformed %q: %s"):format(bad, tostring(err)))
end
print(failed == 0 and "layout check: PASS" or ("layout check: %d FAILED"):format(failed))
vim.cmd(failed == 0 and "qa!" or "cq!")
