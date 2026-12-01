-- :UscChat [FILE] (ISS-129, the 20 Nov chat: "MOTHER's chat in Neovim with a live outline"): a chat as a buffer, the
-- newest in Me/chats/Inbox by default, with its outline beside it, both following the file as it grows (HAL copilot
-- save rewrites it): the offers not taken (the branch stack), the threads from its affidavit with what became of each,
-- then every prompt with its time. <CR>
-- on an outline line goes there in the chat; i on a thread opens the issue it is routed to. Tag (:UscIdea) and recall (:UscRecall) work in the chat as anywhere.
-- The outline is sherlock/chats.py's (`chats.py outline FILE`): nothing is parsed here.
local M = {}

local FATE = { implemented = "done", discarded = "dropped", parked = "parked", queued = "queued", untriaged = "open" }
local ns = vim.api.nvim_create_namespace("usc-chat")
local S = {}  -- the open chat: root, file, buf, win, out (the outline's buffer), at (outline line -> chat line), watch

local function newest(root)
  local dir = vim.fs.normalize(root .. "/../../Me/chats/Inbox")
  local best, when
  for name, kind in vim.fs.dir(dir) do
    if kind == "file" and name:match("%.md$") then
      local st = vim.uv.fs_stat(dir .. "/" .. name)
      if st and (not when or st.mtime.sec > when) then best, when = dir .. "/" .. name, st.mtime.sec end
    end
  end
  return best
end

--- The outline's lines, and for each the chat line it goes to.
function M.lines(o)
  local L, at = {}, {}
  local function add(text, line) L[#L + 1] = text; at[#L] = line end
  add(("%s  %s"):format(o.file:sub(1, 15), o.title), 1)
  add(("%d prompts, %d threads%s"):format(#o.prompts, #o.threads, o.affidavit and "" or " (no affidavit yet)"), 1)
  -- the branch stack (the 20 Nov chat's drift): offers no later prompt took, newest first; <CR> goes to the offer
  if o.branches and #o.branches > 0 then
    add("", nil)
    add(("BRANCHES NOT TAKEN (%d)"):format(#o.branches), nil)
    for _, b in ipairs(o.branches) do
      add(("  ⑂ %03d  %s"):format(b.after, b.text), b.line ~= 0 and b.line or nil)
    end
  end
  if #o.threads > 0 then
    add("", nil)
    add("THREADS", nil)
    for _, t in ipairs(o.threads) do
      local p = t.prompts[1] and (t.prompts[1] == t.prompts[2] and tostring(t.prompts[1]) or (t.prompts[1] .. "-" .. t.prompts[2])) or ""
      local iss = (t.ref or ""):match("ISS%-%d+")
      add(("  %-7s %s  (%s)%s"):format(FATE[t.disposition] or t.disposition, t.topic, p, iss and ("  → " .. iss) or ""),
        t.line ~= 0 and t.line or nil)
    end
  end
  add("", nil)
  add("PROMPTS", nil)
  for _, p in ipairs(o.prompts) do
    add(("  %03d %s  %s"):format(p.index, (p.time or ""):sub(12, 16), p.text), p.line)
  end
  return L, at
end

local function draw(o)
  if not (S.out and vim.api.nvim_buf_is_valid(S.out)) then return end
  local L, at = M.lines(o)
  S.at, S.outline = at, o
  vim.bo[S.out].modifiable = true
  vim.api.nvim_buf_set_lines(S.out, 0, -1, false, L)
  vim.bo[S.out].modifiable = false
  vim.api.nvim_buf_clear_namespace(S.out, ns, 0, -1)
  for i, l in ipairs(L) do
    local group = l:match("^%u[%u ]+") and not l:match("%l") and "Title" or l:match("^  done") and "DiagnosticOk" or l:match("^  open") and "DiagnosticWarn"
      or l:match("^  queued") and "DiagnosticInfo" or l:match("^  ⑂") and "DiagnosticHint" or l:match("^  %d%d%d ") and "Comment" or nil
    if group then vim.api.nvim_buf_add_highlight(S.out, ns, group, i - 1, 0, l:match("^  %d%d%d ") and 6 or -1) end
  end
end

--- Read the outline again (after the chat changed); on_done(outline) when it is drawn.
function M.refresh(on_done)
  if not S.file then return end
  vim.system({ "python", "sherlock/chats.py", "outline", S.file }, { cwd = S.root, text = true, env = { PYTHONIOENCODING = "utf-8" } },
    vim.schedule_wrap(function(res)
      local ok, o = pcall(vim.json.decode, res.stdout or "")
      if ok and type(o) == "table" then draw(o) end
      if on_done then on_done(ok and o or nil) end
    end))
end

-- The chat file changed: reload it (following the end if the cursor was there) and the outline.
local function changed()
  if not (S.buf and vim.api.nvim_buf_is_valid(S.buf)) then return end
  local win = S.win and vim.api.nvim_win_is_valid(S.win) and S.win or nil
  local at_end = win and vim.api.nvim_win_get_cursor(win)[1] >= vim.api.nvim_buf_line_count(S.buf) - 1
  vim.cmd("checktime " .. S.buf)
  if at_end then vim.api.nvim_win_set_cursor(win, { vim.api.nvim_buf_line_count(S.buf), 0 }) end
  M.refresh()
end

local function watch()
  if S.watch then S.watch:stop() end
  -- the folder, not the file: a save may replace the file, and a file's watch would end with it
  local dir, name, timer = vim.fs.dirname(S.file), vim.fs.basename(S.file), nil
  S.watch = vim.uv.new_fs_event()
  S.watch:start(dir, {}, function(err, fname)
    if err or (fname and fname ~= name) then return end
    if timer then timer:stop() end
    timer = vim.defer_fn(changed, 400)
  end)
end

function M.open(root, file)
  if not root then return vim.notify("USC: not inside the U repository (set $USC_U)", vim.log.levels.WARN) end
  file = (file and file ~= "") and vim.fs.normalize(vim.fn.fnamemodify(file, ":p")) or newest(root)
  if not file then return vim.notify("USC: no chat in Me/chats/Inbox", vim.log.levels.WARN) end
  S.root, S.file = root, file
  vim.cmd.edit(vim.fn.fnameescape(file))
  S.buf, S.win = vim.api.nvim_get_current_buf(), vim.api.nvim_get_current_win()
  vim.bo[S.buf].autoread = true
  if not (S.out and vim.api.nvim_buf_is_valid(S.out)) then
    vim.cmd("topleft 60vnew")
    S.out = vim.api.nvim_get_current_buf()
    vim.bo[S.out].buftype, vim.bo[S.out].bufhidden, vim.bo[S.out].swapfile = "nofile", "wipe", false
    vim.api.nvim_buf_set_name(S.out, "usc-outline")
    vim.wo.wrap, vim.wo.number, vim.wo.cursorline = false, false, true
    vim.keymap.set("n", "<CR>", function()
      local line = S.at and S.at[vim.api.nvim_win_get_cursor(0)[1]]
      if not (line and S.win and vim.api.nvim_win_is_valid(S.win)) then return end
      vim.api.nvim_set_current_win(S.win)
      vim.api.nvim_win_set_cursor(S.win, { math.min(line, vim.api.nvim_buf_line_count(S.buf)), 0 })
      vim.cmd("normal! zt")
    end, { buffer = S.out, desc = "USC: go there in the chat" })
    -- i: the issue this thread is routed to (ISS-144 job 6), opened above the chat
    vim.keymap.set("n", "i", function()
      local id = vim.api.nvim_get_current_line():match("ISS%-%d+")
      if not id then return vim.notify("USC: this line names no issue") end
      vim.api.nvim_set_current_win(S.win)
      vim.cmd("aboveleft split")
      require("usc.issues").jump(S.root, id)
    end, { buffer = S.out, desc = "USC: the issue this thread is routed to" })
    vim.cmd("wincmd p")
  end
  watch()
  M.refresh()
  return S
end

M.state = S
return M
