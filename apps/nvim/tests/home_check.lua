-- usc.home()'s check: nvim --headless --clean -l apps/nvim/tests/home_check.lua (from the U repository)
vim.opt.rtp:prepend(vim.fn.getcwd() .. "/apps/nvim")
local usc = require("usc")
usc.setup()
local failed = 0
local function ok(cond, what) print((cond and "ok   " or "FAIL ") .. what); if not cond then failed = failed + 1 end end
usc.home()
for _, k in ipairs(usc.home_keys) do
  ok(vim.fn.maparg("<leader>" .. k[1], "n") ~= "" or vim.fn.mapcheck("<leader>" .. k[1], "n") ~= "", "<leader>" .. k[1] .. ": " .. k[3])
end
ok(vim.api.nvim_buf_get_name(0):match("CURRENT%.md$") ~= nil, "the current work open: " .. vim.fs.basename(vim.api.nvim_buf_get_name(0)))
ok(require("usc.model").on == true, "the model's marks on")
print(failed == 0 and "home check: PASS" or ("home check: %d FAILED"):format(failed))
vim.cmd(failed == 0 and "qa!" or "cq!")