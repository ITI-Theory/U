-- The steering window (ISS-136 4): a prompt composed in a draft (Me/chats/drafts/), spelled in en_GB, tagged
-- while written (<leader>ui: an IDEA's begin and end lines, "chats at chat time"), and sent from here to the agent
-- (:UscSend): VS Code's chat (`code chat -`, the prompt on stdin) or the Copilot CLI in a terminal split. The draft
-- keeps the prompt, its tags and where and when it went (front matter): one file in the record.
local M = { send_to = "vscode", agent = { "copilot" }, dir = nil }

local function drafts_dir(root)
  if M.dir then return M.dir end
  if vim.env.USC_DRAFTS and vim.env.USC_DRAFTS ~= "" then return vim.env.USC_DRAFTS end
  return root and vim.fs.normalize(root .. "/../../Me/chats/drafts") or nil
end

local function norm(p) return (vim.fs.normalize(vim.fn.fnamemodify(p, ":p")):gsub("\\", "/")):lower() end

function M.is_draft(file)
  local dir = drafts_dir(require("usc").root())
  if not dir or not file or file == "" then return false end
  local f, d = norm(file), norm(dir):gsub("/$", "")
  return f:sub(1, #d + 1) == d .. "/" and f:match("%.md$") ~= nil
end

-- The draft's front matter (its first lines between ---) and its body, the prompt.
local function split(lines)
  if lines[1] ~= "---" then return {}, lines end
  for i = 2, #lines do
    if lines[i] == "---" then return vim.list_slice(lines, 1, i), vim.list_slice(lines, i + 1) end
  end
  return {}, lines
end

function M.body(buf)
  local _, body = split(vim.api.nvim_buf_get_lines(buf or 0, 0, -1, false))
  while body[1] == "" do table.remove(body, 1) end
  while body[#body] == "" do table.remove(body) end
  return table.concat(body, "\n")
end

-- A draft buffer: spelling on (]s and z= fix words), and its own keys, set on this buffer only.
function M.attach(buf)
  buf = buf or vim.api.nvim_get_current_buf()
  vim.api.nvim_buf_call(buf, function()
    vim.opt_local.spell = true
    vim.opt_local.spelllang = "en_gb"
    vim.opt_local.wrap, vim.opt_local.linebreak = true, true
  end)
  local usc = require("usc")
  vim.keymap.set("n", "<leader>ui", function()
    local l = vim.api.nvim_win_get_cursor(0)[1]
    usc.idea(l, l, {})
  end, { buffer = buf, desc = "USC: tag this line (an IDEA) before it is sent" })
  vim.keymap.set("x", "<leader>ui", function()
    local a, b = vim.fn.line("v"), vim.fn.line(".")
    vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "nx", false)
    usc.idea(math.min(a, b), math.max(a, b), {})
  end, { buffer = buf, desc = "USC: tag these lines (an IDEA) before they are sent" })
  vim.keymap.set("n", "<leader>us", function() M.send() end, { buffer = buf, desc = "USC: send the draft to the agent" })
end

function M.new(root)
  local dir = drafts_dir(root)
  if not dir then return vim.notify("USC: no drafts folder (Me/chats/drafts beside U, or $USC_DRAFTS)", vim.log.levels.WARN) end
  vim.fn.mkdir(dir, "p")
  local file = dir .. "/" .. os.date("%Y%m%d_%H%M%S") .. ".md"
  vim.cmd.edit(vim.fn.fnameescape(file))
  local buf = vim.api.nvim_get_current_buf()
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "---", "drafted: " .. os.date("%Y-%m-%dT%H:%M:%S"), "sent:", "---", "", "" })
  vim.api.nvim_win_set_cursor(0, { 6, 0 })
  M.attach(buf)
  return file
end

-- Where a prompt goes. Each takes the prompt and returns nil or an error; a test may add its own.
M.senders = {
  vscode = function(text)
    local exe = vim.fn.exepath("code")
    if exe == "" then return "VS Code's `code` is not on PATH" end
    local cmd = vim.fn.has("win32") == 1 and { "cmd", "/c", "code", "chat", "-r", "-" } or { exe, "chat", "-r", "-" }
    local res = vim.system(cmd, { stdin = text, text = true }):wait()
    if res.code ~= 0 then return "code chat: " .. vim.trim((res.stderr or "") .. (res.stdout or "")) end
  end,
  terminal = function(text)
    if not (M.term_chan and pcall(vim.fn.jobpid, M.term_chan)) then
      vim.cmd("botright vsplit")
      vim.cmd.terminal(table.concat(M.agent, " "))
      M.term_chan = vim.bo.channel
      vim.cmd("wincmd p")
    end
    -- Bracketed paste: the CLI takes the lines as one prompt rather than sending at the first newline.
    vim.fn.chansend(M.term_chan, "\27[200~" .. text .. "\27[201~\r")
  end,
}

function M.send(to, buf)
  buf = buf or vim.api.nvim_get_current_buf()
  to = (to and to ~= "") and to or M.send_to
  local sender = M.senders[to]
  if not sender then return vim.notify("USC: send to vscode or terminal", vim.log.levels.WARN) end
  local text = M.body(buf)
  if text == "" then return vim.notify("USC: the draft is empty", vim.log.levels.WARN) end
  local err = sender(text)
  if err then return vim.notify("USC: not sent: " .. err, vim.log.levels.ERROR) end
  local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
  local head = split(lines)
  local stamp = "sent: " .. os.date("%Y-%m-%dT%H:%M:%S") .. " to " .. to
  for i, l in ipairs(head) do
    if l:match("^sent:") then
      vim.api.nvim_buf_set_lines(buf, i - 1, i, false, { l == "sent:" and stamp or l .. "; " .. stamp:sub(7) })
      break
    end
  end
  if vim.api.nvim_buf_get_name(buf) ~= "" then vim.api.nvim_buf_call(buf, function() vim.cmd("silent write") end) end
  vim.notify("USC: sent to " .. to)
  return true
end

return M
