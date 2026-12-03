-- usc.side's check: nvim --headless --clean -l apps/nvim/tests/side_check.lua (from the U repository)
vim.opt.rtp:prepend(vim.fn.getcwd() .. "/apps/nvim")
local S = require("usc.side")
local failed = 0
local function ok(cond, what) print((cond and "ok   " or "FAIL ") .. what); if not cond then failed = failed + 1 end end

local t = S.open("paper/proofs/MovieFacts.lean")
ok(t ~= nil, "opened the River Film's facts")
local name = function(w) return vim.fs.basename(vim.api.nvim_buf_get_name(vim.api.nvim_win_get_buf(w))) end
ok(name(t.left) == "the-tensor.md" and name(t.right) == "MovieFacts.lean", ("the prose left, the Lean right: %s, %s"):format(name(t.left), name(t.right)))
ok(#t.anchors >= 20 and #t.missing == 0, ("%d links, none missing"):format(#t.anchors))
-- in the Lean: on the Descent phase, the prose shows its passage
local lean = vim.api.nvim_buf_get_lines(vim.api.nvim_win_get_buf(t.right), 0, -1, false)
local at_descent
for i, l in ipairs(lean) do if l:match("^def descent") then at_descent = i end end
vim.api.nvim_set_current_win(t.right)
vim.api.nvim_win_set_cursor(t.right, { at_descent, 0 })
vim.api.nvim_exec_autocmds("CursorMoved", { buffer = vim.api.nvim_win_get_buf(t.right) })
local src_line = vim.api.nvim_win_get_cursor(t.left)[1]
local src = vim.api.nvim_buf_get_lines(vim.api.nvim_win_get_buf(t.left), src_line - 1, src_line, false)[1]
ok(src and src:find("Phase 2: Descent", 1, true) ~= nil, ("the Lean's descent finds the prose's: %q"):format(src or ""))
-- in the prose: inside the Deep River's description, the Lean shows its fact
local prose = vim.api.nvim_buf_get_lines(vim.api.nvim_win_get_buf(t.left), 0, -1, false)
local deep
for i, l in ipairs(prose) do if l:find("Phase 3: The Deep River", 1, true) then deep = i end end
vim.api.nvim_set_current_win(t.left)
vim.api.nvim_win_set_cursor(t.left, { deep + 3, 0 })
vim.api.nvim_exec_autocmds("CursorMoved", { buffer = vim.api.nvim_win_get_buf(t.left) })
local ll = vim.api.nvim_win_get_cursor(t.right)[1]
local fact = lean[ll] or ""
ok(fact:match("deepRiver") or fact:match("DeepRiver"), ("the prose's deep river finds the Lean's: %q"):format(fact))

print(failed == 0 and "all passed" or (failed .. " failed"))
vim.cmd(failed == 0 and "qa!" or "cq")
