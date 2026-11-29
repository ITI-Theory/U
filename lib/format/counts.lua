-- counts.lua (ISS-131): a count in prose read from the build that made it, so it is checked against `make`
-- instead of against itself.
--
--   [349]{.count of="bld/sherlock/towers.json" at="towers.#"}
--
-- `of`: a JSON file the build writes (relative to the repository); `at`: a dotted path into it, `#` its length
-- (a list's or an object's), a number an index. The span's own text is the prose's number: when the build agrees,
-- it stays as written; when not, the build's number is set (with the prose's thousands separator) and the build
-- says so on stderr; with the metadata `counts-strict: true` it stops. Without the file (not built yet) the prose
-- stands and the build says which file is missing. Nothing here counts: every number is the build's.

local root = (PANDOC_SCRIPT_FILE or ""):match("^(.-)[\\/]?lib[\\/]format[\\/]counts%.lua$") or "."
if root == "" then root = "." end
local strict = false
local cache = {}

local function read(rel)
  if cache[rel] == nil then
    local f = io.open(root .. "/" .. rel, "r")
    if not f then
      cache[rel] = false
    else
      local ok, data = pcall(pandoc.json.decode, f:read("a"), false)
      f:close()
      cache[rel] = ok and data or false
    end
  end
  return cache[rel]
end

local function length(v)
  if type(v) ~= "table" then return nil end
  local n = 0
  for _ in pairs(v) do n = n + 1 end
  return n
end

local function walk(data, at)
  local v = data
  for part in at:gmatch("[^.]+") do
    if part == "#" then return length(v) end
    if type(v) ~= "table" then return nil end
    local i = tonumber(part)
    v = (i and v[i + 1]) or v[part]
  end
  return v
end

local function digits(s) return (s:gsub("[,%s\u{202F}\u{2009}]", "")) end

local function format_like(n, prose)
  local s = tostring(math.floor(n + 0.5) == n and math.floor(n) or n)
  if prose:find(",") then
    local int, rest = s:match("^(%-?%d+)(.*)$")
    int = int:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", ""):gsub("^%-,", "-")
    s = int .. rest
  end
  return s
end

local function say(msg)
  if strict then error("counts.lua: " .. msg) end
  io.stderr:write("counts.lua: " .. msg .. "\n")
end

local function Span(el)
  if not el.classes:includes("count") then return nil end
  local of, at = el.attributes["of"], el.attributes["at"]
  local prose = pandoc.utils.stringify(el.content)
  if not of or not at then
    say("a count needs of= and at= (" .. prose .. ")")
    return nil
  end
  local data = read(of)
  if not data then
    say(of .. ": not built (the prose's " .. prose .. " stands)")
    return el.content
  end
  local v = walk(data, at)
  if type(v) ~= "number" then
    say(of .. " " .. at .. ": not a number (the prose's " .. prose .. " stands)")
    return el.content
  end
  if tonumber(digits(prose)) == v then return el.content end
  say(of .. " " .. at .. ": the prose says " .. (prose ~= "" and prose or "nothing") .. ", the build " .. tostring(v))
  return pandoc.Str(format_like(v, prose))
end

return {
  { Meta = function(meta) strict = meta["counts-strict"] == true end },
  { Span = Span },
}
