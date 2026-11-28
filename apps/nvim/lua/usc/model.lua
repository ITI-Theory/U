-- usc/model.lua (ISS-136): the Lean model beside the text, from the export.
--
-- Reads bld/usc/model.json (`make -C sherlock export`) and bld/usc/spans.json (`make -C sherlock spans`);
-- computes nothing. In a book, the course or the Atlas, each line a claim models is marked in its state's
-- colour, with the verdict of its label at the end of the line; :UscLean opens the claim's Lean in a split,
-- :UscBack goes from a claim's Lean back to the lines that state it.

local M = { on = true }
local ns = vim.api.nvim_create_namespace("usc-model")

-- The computed states (the export's k): 0 kernel-verified ... 5 inconsistent.
local HL = { [0] = "UscKernelVerified", [1] = "UscDerived", [2] = "UscFrontier", [3] = "UscOpen",
             [4] = "UscRefuted", [5] = "UscInconsistent" }
local DEFAULTS = {
  UscKernelVerified = { fg = "#5fb85f" }, UscDerived = { fg = "#5f9fd8" }, UscFrontier = { fg = "#d8a05f" },
  UscOpen = { fg = "#8a8a8a" }, UscRefuted = { fg = "#e05f5f" }, UscInconsistent = { fg = "#d85fd8", bold = true },
  UscVerdict = { link = "Comment" }, UscVerdictBad = { link = "WarningMsg" },
}
for name, spec in pairs(DEFAULTS) do
  spec.default = true
  vim.api.nvim_set_hl(0, name, spec)
end

local data -- { root, claims = { name -> claim }, by_file = { relpath -> { line -> { row ... } } } }

local function rel(root, path)
  local p = vim.fs.normalize(path):gsub("\\", "/")
  local r = vim.fs.normalize(root):gsub("\\", "/")
  if p:lower():sub(1, #r + 1) == (r .. "/"):lower() then return p:sub(#r + 2) end
  return nil
end

local function read_json(file)
  if vim.fn.filereadable(file) ~= 1 then return nil end
  local ok, v = pcall(vim.json.decode, table.concat(vim.fn.readfile(file), "\n"))
  return ok and v or nil
end

function M.load(root)
  local model = read_json(root .. "/bld/usc/model.json")
  local spans = read_json(root .. "/bld/usc/spans.json")
  if not model or not spans then
    vim.notify("usc: no model export (make -C sherlock spans)", vim.log.levels.WARN)
    return false
  end
  data = { root = root, claims = {}, by_file = {} }
  for _, c in ipairs(model.claims) do data.claims[c.name] = c end
  local verdicts = {}
  for _, l in ipairs(model.ledgers) do
    for i, r in ipairs(l.rows) do verdicts[l.name .. "#" .. i] = r end
  end
  for _, s in ipairs(spans.spans) do
    local row = verdicts[s.ledger .. "#" .. s.row] or {}
    local f = data.by_file[s.file] or {}
    f[s.line] = f[s.line] or {}
    table.insert(f[s.line], { claim = s.claim, id = s.id, labels = row.labels or {}, verdict = row.verdict })
    data.by_file[s.file] = f
  end
  return true
end

function M.mark(buf, root)
  buf = buf or vim.api.nvim_get_current_buf()
  vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
  if not M.on then return end
  if not data then
    -- Silent where there is no export (another repository, or not built yet): :UscModelReload says why.
    if not root or vim.fn.filereadable(root .. "/bld/usc/spans.json") ~= 1 or not M.load(root) then return end
  end
  local file = rel(data.root, vim.api.nvim_buf_get_name(buf))
  local rows = file and data.by_file[file]
  if not rows then return end
  local n = vim.api.nvim_buf_line_count(buf)
  for line, list in pairs(rows) do
    if line <= n then
      local worst, text = 0, {}
      for _, r in ipairs(list) do
        local c = data.claims[r.claim] or {}
        worst = math.max(worst, c.k or 3)
        local bad = r.verdict and r.verdict ~= "agrees"
        text[#text + 1] = { " " .. (r.verdict or "?") .. " · " .. (c.state or "?") .. " ",
                            bad and "UscVerdictBad" or "UscVerdict" }
      end
      vim.api.nvim_buf_set_extmark(buf, ns, line - 1, 0, {
        line_hl_group = nil, sign_text = "▍", sign_hl_group = HL[worst],
        virt_text = text, virt_text_pos = "eol", hl_mode = "combine",
      })
    end
  end
end

-- The claims on the cursor's line, in a book, the course or the Atlas.
local function here()
  if not data then return {} end
  local file = rel(data.root, vim.api.nvim_buf_get_name(0))
  local rows = file and data.by_file[file]
  return rows and rows[vim.api.nvim_win_get_cursor(0)[1]] or {}
end

local function open_split(file, line, vertical)
  vim.cmd((vertical and "vsplit " or "split ") .. vim.fn.fnameescape(data.root .. "/" .. file))
  vim.api.nvim_win_set_cursor(0, { math.max(line or 1, 1), 0 })
  vim.cmd("normal! zz")
end

-- :UscLean: the claim's Lean beside the text; with a bang, the programme's Lean its witness names.
function M.lean(bang)
  local list = here()
  if #list == 0 then
    vim.notify("usc: no modelled claim on this line", vim.log.levels.INFO)
    return
  end
  local c = data.claims[list[1].claim]
  if not c then return end
  if bang and c.lean and #c.lean > 0 then
    local items = {}
    for _, x in ipairs(c.lean) do
      if x.at and type(x.at.file) == "string" then
        items[#items + 1] = { filename = data.root .. "/" .. x.at.file, lnum = x.at.line or 1, text = x.name }
      end
    end
    vim.fn.setqflist({}, " ", { title = c.id .. ": the programme's Lean", items = items })
    if #items > 0 then open_split(c.lean[1].at.file, c.lean[1].at.line, true) end
    if #items > 1 then vim.cmd("copen") end
    return
  end
  if type(c.at.file) ~= "string" then return end
  open_split(c.at.file, c.at.line, true)
  vim.notify(c.id .. ": " .. c.state .. (list[1].verdict and (" (" .. list[1].verdict .. ")") or ""))
end

-- :UscBack: from a claim's Lean, the lines that state it.
function M.back()
  if not data then return end
  local file = rel(data.root, vim.api.nvim_buf_get_name(0))
  local line = vim.api.nvim_win_get_cursor(0)[1]
  local best
  for _, c in pairs(data.claims) do
    if c.at and c.at.file == file and c.at.line and c.at.line <= line
        and (not best or c.at.line > best.at.line) then
      best = c
    end
  end
  if not best then
    vim.notify("usc: no claim declared above the cursor", vim.log.levels.INFO)
    return
  end
  local items = {}
  for f, rows in pairs(data.by_file) do
    for l, list in pairs(rows) do
      for _, r in ipairs(list) do
        if r.claim == best.name then
          items[#items + 1] = { filename = data.root .. "/" .. f, lnum = l, text = r.id .. " (" .. (r.verdict or "") .. ")" }
        end
      end
    end
  end
  if #items == 0 then
    vim.notify("usc: " .. best.id .. " is in no document's ledger", vim.log.levels.INFO)
    return
  end
  table.sort(items, function(a, b) return a.filename < b.filename or (a.filename == b.filename and a.lnum < b.lnum) end)
  vim.fn.setqflist({}, " ", { title = best.id .. ": where it is stated", items = items })
  open_split(rel(data.root, items[1].filename), items[1].lnum, true)
  if #items > 1 then vim.cmd("copen") end
end

function M.toggle(root)
  M.on = not M.on
  if M.on and not data and root then M.load(root) end
  for _, b in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_loaded(b) then M.mark(b, root) end
  end
end

function M.reload(root)
  data = nil
  if root then M.load(root) end
  for _, b in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_loaded(b) then M.mark(b, root) end
  end
end

return M
