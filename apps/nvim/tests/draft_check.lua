-- The steering window's check (ISS-136 4): nvim --headless --clean -l apps/nvim/tests/draft_check.lua (from U).
-- A draft in a scratch folder, spelled, tagged and sent to a test sender (nothing reaches a real agent).
vim.opt.rtp:prepend(vim.fn.getcwd() .. "/apps/nvim")
local dir = vim.fn.tempname()
vim.env.USC_DRAFTS = dir
local usc = require("usc")
usc.setup()
local draft = require("usc.draft")
local failed = 0
local function ok(cond, what) print((cond and "ok   " or "FAIL ") .. what); if not cond then failed = failed + 1 end end

local file = draft.new(usc.root())
ok(file and vim.fs.normalize(vim.fs.dirname(file)) == vim.fs.normalize(dir), "a new draft in the drafts folder: " .. vim.fs.basename(file or "?"))
ok(vim.wo.spell and vim.bo.spelllang == "en_gb", "spelling on, en_GB")
ok(vim.fn.maparg("<leader>ui", "n", false, true).buffer == 1, "<leader>ui tags, on this buffer only")
ok(vim.fn.maparg("<leader>us", "n", false, true).buffer == 1, "<leader>us sends")

vim.api.nvim_buf_set_lines(0, 5, -1, false, { "Please check the colour of the claims we recieve." })
local bad = vim.fn.spellbadword("Please check the colour of the claims we recieve.")[1]
ok(bad == "recieve", "a slip found, British spelling kept: " .. tostring(bad))
usc.idea(6, 6, { "parked", "-", "steering test" })
local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
ok(lines[6]:match("^{{usc:begin id=\"IDEA%-") and lines[8]:match("^{{usc:end"), "tagged while writing (an IDEA around the line)")

local got
draft.senders.test = function(text) got = text end
ok(draft.send("test") == true, "sent")
ok(got and got:match("^{{usc:begin") and got:match("colour of the claims") and not got:match("drafted:"),
  "the prompt is the body, with its tags, without the front matter")
local saved = vim.fn.readfile(file)
ok(saved[3]:match("^sent: %d%d%d%d%-.- to test$") ~= nil, "the draft records when and where: " .. saved[3])

vim.cmd("bwipe!")
vim.cmd.edit(vim.fn.fnameescape(file))
ok(vim.fn.maparg("<leader>us", "n", false, true).buffer == 1 and vim.wo.spell, "a draft reopened is a draft again")
draft.senders.test = function() return "refused" end
ok(draft.send("test") == nil and #vim.fn.readfile(file) == #saved, "a failed send is not recorded as sent")

vim.fn.delete(dir, "rf")
print(failed == 0 and "draft check: PASS" or ("draft check: %d FAILED"):format(failed))
vim.cmd(failed == 0 and "qa!" or "cq!")
