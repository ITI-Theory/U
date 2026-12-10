-- :UscIssues [VIEW] (the author, 29 Nov: "an issue outline/tree ... sorted by a sort order that is separate to the .md
-- file ... for a task or a process, such as UAT, or this mini-wrap"): the issues as an outline beside ISSUES.md, each
-- issue with its boxes under it, sliced by a view (docs/agent/views/NAME.md: a filter, a grouping, a sort, and a hand
-- order of its own). ISSUES.md is never reordered. Keys in the outline:
--   <CR> the box (or issue) in ISSUES.md    r read the issue, its done boxes folded (:UscRead)
--   x tick or untick it    n a dated note under it    c its chats
--   v another view    g group by    s sort by    f filter    e edit the view
--   R read again    q close    za fold a group
-- The slicing is sherlock/issue_views.py's (`usc.py view`): nothing is parsed here.
local M = {}

local ns = vim.api.nvim_create_namespace("usc-issues")
local S = { name = "author", group = "", sort = "", filter = "" }

local function run(args, on_done)
  local cmd = { "python", "sherlock/usc.py", "view" }
  vim.list_extend(cmd, args)
  vim.system(cmd, { cwd = S.root, text = true, env = { PYTHONIOENCODING = "utf-8" } }, vim.schedule_wrap(function(res)
    local ok, data = pcall(vim.json.decode, res.stdout or "")
    if not ok or type(data) ~= "table" then
      return vim.notify("USC: the view failed: " .. vim.trim(res.stderr or ""), vim.log.levels.ERROR)
    end
    on_done(data)
  end))
end

local function cut(s, n) return #s > n and (s:sub(1, n - 1) .. "…") or s end

--- The outline's lines, and for each the ISSUES.md line it goes to.
function M.lines(d)
  local L, at, kind = {}, {}, {}
  local function add(text, line, k) L[#L + 1] = text; at[#L] = line; kind[#L] = k end
  add(d.title, nil, "title")
  add(("view %s · group %s · sort %s · %d boxes in %d issues"):format(d.name, d.group, d.sort, d.counts.boxes, d.counts.issues), nil, "meta")
  add("filter: " .. table.concat(d.filter, "  |  "), nil, "meta")
  add("<CR> go  r read  x tick  n note  c chats  v view  g group  s sort  f filter  e edit the view  R reload  q close  za fold", nil, "meta")
  for _, w in ipairs(d.warnings or {}) do add("! " .. w, nil, "warn") end
  for _, g in ipairs(d.groups) do
    local n = 0
    for _, r in ipairs(g.rows) do n = n + #r.boxes end
    add("", nil, nil)
    add(("%s (%d)"):format(g.title, n), nil, "group")
    for _, r in ipairs(g.rows) do
      add(("  %s %s [%s]"):format(r.iid, cut(r.title, 70), r.status), r.line, "issue")
      for _, b in ipairs(r.boxes) do
        add(("    [%s] %s"):format(b.done and "x" or " ", cut(b.text, 150)), b.line, b.done and "done" or b.author and "author" or "box")
      end
    end
  end
  return L, at, kind
end

local HL = { title = "Title", meta = "Comment", warn = "DiagnosticWarn", group = "Statement", issue = "Identifier",
             done = "Comment", author = "DiagnosticInfo" }

local function draw(d)
  if not (S.out and vim.api.nvim_buf_is_valid(S.out)) then return end
  S.data = d
  S.name, S.group, S.sort = d.name, d.group, d.sort
  local L, at, kind = M.lines(d)
  S.at = at
  vim.bo[S.out].modifiable = true
  vim.api.nvim_buf_set_lines(S.out, 0, -1, false, L)
  vim.bo[S.out].modifiable = false
  vim.api.nvim_buf_clear_namespace(S.out, ns, 0, -1)
  for i, k in pairs(kind) do
    if HL[k] then
      local to = k == "issue" and (L[i]:find(" ", 3) or -1) or -1
      vim.api.nvim_buf_add_highlight(S.out, ns, HL[k], i - 1, 0, to)
    end
  end
end

--- Read the view again (after ISSUES.md or the view's file changed, or a new choice); on_done(data) when drawn.
function M.refresh(on_done)
  if not S.root then return end
  local args = { S.name }
  if S.group ~= "" then vim.list_extend(args, { "--group", S.group }) end
  if S.sort ~= "" then vim.list_extend(args, { "--sort", S.sort }) end
  if S.filter ~= "" then vim.list_extend(args, { "--filter", S.filter }) end
  run(args, function(d) draw(d); if on_done then on_done(d) end end)
end

--- Change the view, the grouping, the sort or the filter (each optional); "" returns to the view's own.
function M.set(opts, on_done)
  if opts.name then S.name, S.group, S.sort, S.filter = opts.name, "", "", "" end
  if opts.group then S.group = opts.group end
  if opts.sort then S.sort = opts.sort end
  if opts.filter then S.filter = opts.filter end
  M.refresh(on_done)
end

-- The window beside the outline (the one ISSUES.md is shown in, else any other), made if there is none.
local function other_win()
  for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if w ~= S.win and vim.api.nvim_buf_get_name(vim.api.nvim_win_get_buf(w)):match("ISSUES%.md$") then return w end
  end
  for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if w ~= S.win and vim.api.nvim_win_get_config(w).relative == "" then return w end
  end
  vim.cmd("rightbelow vsplit")
  local w = vim.api.nvim_get_current_win()
  vim.api.nvim_set_current_win(S.win)
  return w
end

function M.go()
  local line = S.at and S.at[vim.api.nvim_win_get_cursor(S.win)[1]]
  if not line then return end
  local w = other_win()
  vim.api.nvim_set_current_win(w)
  local file = S.root .. "/ISSUES.md"
  if vim.fs.normalize(vim.api.nvim_buf_get_name(0)) ~= vim.fs.normalize(file) then vim.cmd.edit(vim.fn.fnameescape(file)) end
  vim.api.nvim_win_set_cursor(w, { math.min(line, vim.api.nvim_buf_line_count(0)), 0 })
  vim.cmd("normal! zt")
end

-- The box the cursor's outline line stands for, checked against ISSUES.md as it is now (the outline may be older).
local function box_here()
  local row = vim.api.nvim_win_get_cursor(S.win)[1]
  local line = S.at and S.at[row]
  local text = vim.api.nvim_buf_get_lines(S.out, row - 1, row, false)[1] or ""
  local words = text:match("^    %[.%] (.-)…?$")
  if not (line and words) then return vim.notify("USC: put the cursor on a box (a [ ] line)", vim.log.levels.WARN) end
  local file = S.root .. "/ISSUES.md"
  local buf = vim.fn.bufadd(file)
  vim.fn.bufload(buf)
  local now = vim.api.nvim_buf_get_lines(buf, line - 1, line, false)[1] or ""
  -- the box's words on its first line (the outline joins its lines; a box may wrap straight after its note)
  local first = now:gsub("^%s*%- %[.%] ", ""):gsub("^%b() ?", "")
  local n = math.min(24, #first)
  local probe = words:gsub("^%b() ", "")
  if not (now:match("^%s*%- %[[ x]%]") and probe:sub(1, n) == first:sub(1, n)) then
    M.refresh()
    return vim.notify("USC: ISSUES.md has changed since the outline was read; read again and try once more", vim.log.levels.WARN)
  end
  return buf, line, now
end

-- Save ISSUES.md after a change, unless it held unsaved edits of yours (then it is left for you to :w).
local function save(buf, was_modified, what)
  if was_modified then return vim.notify("USC: " .. what .. " (ISSUES.md had unsaved edits: save it with :w)") end
  vim.api.nvim_buf_call(buf, function() vim.cmd("silent write") end)
  vim.notify("USC: " .. what .. ", saved")
end

--- x: tick the box (or untick it), in ISSUES.md.
function M.toggle()
  local buf, line, now = box_here()
  if not buf then return end
  local was = vim.bo[buf].modified
  local new = now:match("^%s*%- %[x%]") and now:gsub("%[x%]", "[ ]", 1) or now:gsub("%[ %]", "[x]", 1)
  vim.api.nvim_buf_set_lines(buf, line - 1, line, false, { new })
  save(buf, was, (new:match("%[x%]") and "ticked" or "unticked") .. " the box at line " .. line)
end

--- n: a note under the box, dated and signed, typed in ISSUES.md (insert mode at its end; Esc and :w when done).
function M.note()
  local buf, line = box_here()
  if not buf then return end
  local last = line
  local lines = vim.api.nvim_buf_get_lines(buf, line, -1, false)
  for _, l in ipairs(lines) do
    if l:match("^      %S") then last = last + 1 else break end
  end
  local stamp = ("      (%s, the author) "):format(os.date("%d %b %H:%M"):gsub("^0", ""))
  vim.api.nvim_buf_set_lines(buf, last, last, false, { stamp })
  local w = other_win()
  vim.api.nvim_set_current_win(w)
  vim.api.nvim_win_set_buf(w, buf)
  vim.api.nvim_win_set_cursor(w, { last + 1, #stamp })
  vim.cmd("startinsert!")
end

--- c: the chat threads routed to the issue under the cursor (ISS-144 job 6); the one chosen opens at its line.
function M.chats()
  local row = vim.api.nvim_win_get_cursor(S.win)[1]
  local iid
  for r = row, 1, -1 do
    iid = (vim.api.nvim_buf_get_lines(S.out, r - 1, r, false)[1] or ""):match("^  (ISS%-%d+) ")
    if iid then break end
  end
  if not iid then return vim.notify("USC: put the cursor on an issue or one of its boxes", vim.log.levels.WARN) end
  vim.system({ "python", "sherlock/usc.py", "chats-of", iid }, { cwd = S.root, text = true, env = { PYTHONIOENCODING = "utf-8" } },
    vim.schedule_wrap(function(res)
      local ok, list = pcall(vim.json.decode, res.stdout or "")
      if not ok or type(list) ~= "table" then return vim.notify("USC: chats-of failed", vim.log.levels.ERROR) end
      if #list == 0 then return vim.notify("USC: no chat thread is routed to " .. iid) end
      vim.ui.select(list, { prompt = iid .. ": the chats (" .. #list .. ")", format_item = function(x)
        return ("%s  %s  [%s]"):format(x.date, x.topic, x.disposition) end }, function(x)
        if not x then return end
        vim.api.nvim_set_current_win(other_win())
        vim.cmd.edit(vim.fn.fnameescape(x.file))
        vim.api.nvim_win_set_cursor(0, { math.min(x.line, vim.api.nvim_buf_line_count(0)), 0 })
        vim.cmd("normal! zt")
      end)
    end))
end

local function pick(what, choices, current, apply)
  vim.ui.select(choices, { prompt = what .. " (now " .. current .. ")" }, function(c) if c then apply(c) end end)
end

local function keys(buf)
  local map = function(lhs, fn, desc) vim.keymap.set("n", lhs, fn, { buffer = buf, desc = "USC issues: " .. desc }) end
  map("<CR>", M.go, "go to the box in ISSUES.md")
  map("x", M.toggle, "tick or untick the box")
  map("n", M.note, "a dated note under the box (Esc, then :w)")
  map("c", M.chats, "the chats routed to this issue")
  map("r", function()
    for row = vim.api.nvim_win_get_cursor(S.win)[1], 1, -1 do
      local id = vim.api.nvim_buf_get_lines(S.out, row - 1, row, false)[1]:match("^  (ISS%-%d+) ")
      if id then return M.read(S.root, id) end
    end
  end, "read the issue cleanly (its done boxes folded)")
  map("v", function() pick("View", S.data.views, S.name, function(c) M.set({ name = c }) end) end, "another view")
  map("g", function() pick("Group by", S.data.group_choices, S.group, function(c) M.set({ group = c }) end) end, "group by")
  map("s", function() pick("Sort by", S.data.sort_choices, S.sort, function(c) M.set({ sort = c }) end) end, "sort by")
  map("f", function()
    vim.ui.input({ prompt = "Filter (tokens; empty: the view's own): ", default = S.filter }, function(v)
      if v then M.set({ filter = vim.trim(v) }) end
    end)
  end, "filter")
  map("e", function()
    local w = other_win()
    vim.api.nvim_set_current_win(w)
    vim.cmd.edit(vim.fn.fnameescape(S.root .. "/" .. S.data.file))
  end, "edit the view (its order: move lines)")
  map("R", function() M.refresh() end, "read again")
  map("q", function() vim.api.nvim_win_close(S.win, true) end, "close")
end

function M.open(root, name)
  if not root then return vim.notify("USC: not inside the U repository (set $USC_U)", vim.log.levels.WARN) end
  S.root = root
  if name and name ~= "" then S.name, S.group, S.sort, S.filter = name, "", "", "" end
  if not (S.out and vim.api.nvim_buf_is_valid(S.out) and S.win and vim.api.nvim_win_is_valid(S.win)) then
    vim.cmd("topleft 84vnew")
    S.out, S.win = vim.api.nvim_get_current_buf(), vim.api.nvim_get_current_win()
    vim.bo[S.out].buftype, vim.bo[S.out].bufhidden, vim.bo[S.out].swapfile = "nofile", "wipe", false
    vim.bo[S.out].shiftwidth = 2
    pcall(vim.api.nvim_buf_set_name, S.out, "usc-issues")
    vim.wo[S.win].wrap, vim.wo[S.win].number, vim.wo[S.win].cursorline = false, false, true
    vim.wo[S.win].foldmethod, vim.wo[S.win].foldlevel = "indent", 99
    keys(S.out)
    vim.api.nvim_create_autocmd("BufWritePost", {
      group = vim.api.nvim_create_augroup("usc-issues", { clear = true }),
      pattern = { "ISSUES.md", "*/docs/agent/views/*.md" },
      callback = function() if S.out and vim.api.nvim_buf_is_valid(S.out) then M.refresh() end end,
    })
  end
  M.refresh()
  return S
end

--- Go to an issue by its id (ISS-81, ISS-081 or 81): its heading in ISSUES.md, in the window beside the outline or this one.
function M.jump(root, id)
  local n = tonumber(tostring(id):match("(%d+)"))
  if not n then return end
  local file = (root or S.root) .. "/ISSUES.md"
  local want = ("## ISS-%03d:"):format(n)
  for i, l in ipairs(vim.fn.readfile(file)) do
    if l:sub(1, #want) == want then
      if S.win and vim.api.nvim_win_is_valid(S.win) and vim.api.nvim_get_current_win() == S.win then
        vim.api.nvim_set_current_win(other_win())
      end
      vim.cmd.edit(vim.fn.fnameescape(file))
      vim.api.nvim_win_set_cursor(0, { i, 0 })
      vim.cmd("normal! zt")
      return i
    end
  end
  vim.notify(("USC: no ISS-%03d in ISSUES.md"):format(n), vim.log.levels.WARN)
end

--- :UscRead {n} (ISS-144 job 3: "read one item cleanly, not 200 lines with done and open mixed"): ISSUES.md at the
--- issue, each run of done boxes folded to one line, so its text and its open boxes read alone. Still the file itself,
--- so x, notes and edits work as ever; zo opens a fold, zE removes them all. Returns the folds made ({first, last}).
function M.read(root, id)
  local at = M.jump(root, id)
  if not at then return end
  local win, L = vim.api.nvim_get_current_win(), vim.api.nvim_buf_get_lines(0, 0, -1, false)
  local last = #L
  for i = at + 1, #L do if L[i]:match("^## ISS%-%d+:") then last = i - 1; break end end
  local function done(i) return L[i]:match("^%s*%- %[x%]") ~= nil end
  local runs, i = {}, at + 1
  while i <= last do
    if done(i) then
      local first = i
      repeat
        i = i + 1
        while i <= last and L[i]:match("^      ") and not L[i]:match("^%s*%- %[") do i = i + 1 end
      until i > last or not done(i)
      runs[#runs + 1] = { first, i - 1 }
    else
      i = i + 1
    end
  end
  vim.wo[win].foldmethod, vim.wo[win].foldenable = "manual", true
  vim.wo[win].foldtext = "v:lua.require'usc.issues'.foldtext()"
  vim.cmd("normal! zE")
  for _, r in ipairs(runs) do vim.cmd(("%d,%dfold"):format(r[1], r[2])) end
  vim.api.nvim_win_set_cursor(win, { at, 0 })
  vim.cmd("normal! zt")
  return runs
end

function M.foldtext()
  local n = 0
  for _, l in ipairs(vim.api.nvim_buf_get_lines(0, vim.v.foldstart - 1, vim.v.foldend, false)) do
    if l:match("^%s*%- %[x%]") then n = n + 1 end
  end
  return ("  ✓ %d done (zo opens)"):format(n)
end

--- :UscNew [since] (ISS-144 job 5): what changed since yesterday (or a date, a commit, a tag), in a split;
--- <CR> on an ISS-NNN goes to that issue.
function M.new(root, since)
  if not root then return vim.notify("USC: not inside the U repository", vim.log.levels.WARN) end
  since = (since and since ~= "") and since or "yesterday"
  vim.notify("USC: what's new since " .. since .. " (a few seconds)")
  vim.system({ "python", "sherlock/usc.py", "new", since }, { cwd = root, text = true, env = { PYTHONIOENCODING = "utf-8" } },
    vim.schedule_wrap(function(res)
      local lines = vim.split(vim.trim((res.stdout or "") .. (res.stderr or "")), "\n")
      vim.cmd("botright 20new")
      local buf = vim.api.nvim_get_current_buf()
      vim.bo[buf].buftype, vim.bo[buf].bufhidden, vim.bo[buf].swapfile = "nofile", "wipe", false
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
      vim.bo[buf].modifiable = false
      pcall(vim.api.nvim_buf_set_name, buf, "usc-new: since " .. since)
      vim.keymap.set("n", "<CR>", function()
        local id = vim.api.nvim_get_current_line():match("ISS%-%d+")
        if id then vim.cmd("wincmd p"); M.jump(root, id) end
      end, { buffer = buf, desc = "USC: go to the issue on this line" })
      vim.keymap.set("n", "q", "<Cmd>close<CR>", { buffer = buf })
    end))
end

--- The views there are, for completion.
function M.names(root)
  local out = {}
  for name, kind in vim.fs.dir((root or S.root or "") .. "/docs/agent/views") do
    if kind == "file" and name:match("%.md$") then out[#out + 1] = name:gsub("%.md$", "") end
  end
  table.sort(out)
  return out
end

M.state = S
return M
