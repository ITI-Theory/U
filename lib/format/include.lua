-- include.lua: the documents a document pulls in, read before anything else runs. It must be the first filter, so
-- what it brings in is expanded like the document's own text by the filters after it (TTLib's {{Eq}}, {{Val}},
-- {{When}}, {{Level}}, {{Levels}} and {{Book}} by ttlib.lua, {{Visualize}} by visualize.lua): it reads each file with the
-- macros protected exactly as the book reader does (visualize-reader.lua). Found 10 Dec: run after those filters,
-- in macros.lua, every included paper and the cheat sheets' shared body printed the macros raw.
--
--   {{AddPaper path}}       a paper, its headers prefixed with its id, up to its References
--   {{AddFile path}}        a file's blocks, relative to the document
--   {{AddSection file#id}}  one section (a header with that id, down to the next of its level) or fenced div
--   {{BookletBody}}         the cheat sheets' shared body (booklet/booklet_body.md), as a div of class booklet-body,
--                           which macros.lua lays out; {{BookletBody file}} a domain sheet's own body (ISS-169)

local path = require "pandoc.path"
local system = require "pandoc.system"

local here = (PANDOC_SCRIPT_FILE or ""):match("^(.*)[/\\]") or "."
local protect = dofile(path.join({ here, "visualize-reader.lua" })).protect

local function read(content)
  return pandoc.read(protect(content), "markdown", PANDOC_READER_OPTIONS)
end

local function paper_id(file)
  return path.filename(file):gsub("%.md$", ""):gsub("[^%w]+", "-")
end

local function heading_id(header)
  local identifier = header.identifier
  if identifier == "" then
    identifier = pandoc.utils.stringify(header):lower():gsub("[^%w]+", "-")
  end
  return identifier:gsub("^-", ""):gsub("-$", "")
end

local function format_paper(blocks, file)
  local prefix = paper_id(file) .. "-"
  -- A figure's context naming one of the paper's sections follows the section's new id.
  local sections = {}
  pandoc.walk_block(pandoc.Div(blocks), { Header = function(header) sections[heading_id(header)] = true end })

  local filter = {
    Header = function(header)
      header.identifier = prefix .. heading_id(header)
      return header
    end,
    RawInline = function(raw)
      if raw.format ~= "visualize" then return nil end
      local head, context, rest = raw.text:match("^({{%s*Visualize%s*|%s*)([^|]-)(%s*|.*)$")
      if context and sections[context] then raw.text = head .. prefix .. context .. rest end
      return raw
    end,
    CodeBlock = function(code)
      if code.attributes.include and path.is_relative(code.attributes.include) then
        code.attributes.include = path.normalize(
          path.join({ path.directory(file), code.attributes.include })
        )
      end
      return code
    end,
    Image = function(image)
      if path.is_relative(image.src) then
        local source = path.normalize(path.join({ path.directory(file), image.src }))
        local handle = io.open(source)
        if handle then
          handle:close()
        elseif image.src:match("^figures/") then
          source = path.normalize(
            path.join({ path.directory(file), "..", "..", image.src })
          )
        end
        image.src = source:gsub("\\", "/")
      end
      return image
    end,
  }

  local result = pandoc.List:new()
  for _, block in ipairs(blocks) do
    if block.t == "Header" and block.level <= 2
      and pandoc.utils.stringify(block) == "References" then
      break
    end
    result:insert(block)
  end
  return pandoc.walk_block(pandoc.Div(result), filter).content
end

local function add_paper(file)
  local handle, message = io.open(file)
  if not handle then
    error("Cannot read AddPaper source " .. file .. ": " .. message)
  end

  local content = handle:read("*a")
  handle:close()

  local document = system.with_working_directory(path.directory(file), function()
    return read(content)
  end)

  local title = pandoc.utils.stringify(document.meta.title or paper_id(file))
  local blocks = pandoc.List:new({ pandoc.Header(1, title) })
  blocks:extend(format_paper(document.blocks, file))
  return blocks
end

local function add_file(file)
  local input = PANDOC_STATE.input_files[1]
  local source = path.normalize(path.join({ path.directory(input), file }))
  local handle, message = io.open(source)
  if not handle then
    error("Cannot read AddFile source " .. source .. ": " .. message)
  end

  local content = handle:read("*a")
  handle:close()
  return system.with_working_directory(path.directory(source), function()
    return read(content).blocks
  end)
end

-- {{AddSection file#id}}: one chapter or section of another document (the header with that id, down to the next
-- header of its level or above; or a fenced div with that id), so a one-off selection quotes a book rather than copying it
local function add_section(spec)
  local file, id = spec:match("^(.-)#([%w%-_:%.]+)$")
  if not file then
    error("AddSection needs file#id, got " .. spec)
  end
  local blocks = add_file(file)
  local result, level = pandoc.List:new(), nil
  for _, block in ipairs(blocks) do
    if level then
      if block.t == "Header" and block.level <= level then
        break
      end
      result:insert(block)
    elseif block.t == "Div" and block.identifier == id then
      return block.content
    elseif block.t == "Header" and block.identifier == id then
      level = block.level
      result:insert(block)
    end
  end
  if not level then
    error("AddSection: no header #" .. id .. " in " .. file)
  end
  return result
end

local function booklet_body(file)
  local input = PANDOC_STATE.input_files[1]
  local body_path = file ~= "" and path.normalize(path.join({ path.directory(input), file }))
    or path.normalize(path.join({ path.directory(input), "..", "booklet", "booklet_body.md" }))
  local handle, message = io.open(body_path)
  if not handle then
    error("Cannot read shared booklet body " .. body_path .. ": " .. message)
  end
  local document = read(handle:read("*a"))
  handle:close()
  return pandoc.Div(document.blocks, pandoc.Attr("", { "booklet-body" }))
end

function Para(element)
  local text = pandoc.utils.stringify(element)
  local paper = text:match("^{{AddPaper%s+(.+)}}$")
  if paper then return add_paper(paper) end
  local file = text:match("^{{AddFile%s+(.+)}}$")
  if file then return add_file(file) end
  local section = text:match("^{{AddSection%s+(.+)}}$")
  if section then return add_section(section) end
  local body = text:match("^{{BookletBody%s*(.-)%s*}}$")
  if body then return booklet_body(body) end
end
