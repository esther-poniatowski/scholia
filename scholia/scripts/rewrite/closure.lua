-- scholia/scripts/rewrite/closure.lua
-- The loads that the files of the TeX tree make in turn, for the rewrite
-- script. A load is a string kind:name, with the kinds class, package, tikz and
-- tcolorbox. The file of a load is name.cls, name.sty, tikzlibraryname.code.tex
-- or tcbname.code.tex. The closure reads each file that the TeX tree holds and
-- adds the loads of its lines \RequirePackage, \RequirePackageWithOptions,
-- \usepackage, \usetikzlibrary and \tcbuselibrary, whose arguments are literal
-- names. A load under a condition counts as made, and an argument that holds a
-- macro, such as the option list of tcolorbox, counts as no load.

local closure = {}

local FILES = {
  class = function(name) return name .. ".cls" end,
  package = function(name) return name .. ".sty" end,
  tikz = function(name) return "tikzlibrary" .. name .. ".code.tex" end,
  tcolorbox = function(name) return "tcb" .. name .. ".code.tex" end,
}
local COMMANDS = {RequirePackage = "package", RequirePackageWithOptions = "package", usepackage = "package",
  usetikzlibrary = "tikz", tcbuselibrary = "tcolorbox"}

local cache = {}

local function default_find(name)
  if not closure.kpse_ready then
    kpse.set_program_name("luatex")
    closure.kpse_ready = true
  end
  return kpse.find_file(name, "tex")
end

-- The loads written in the text of one file, comments removed.
function closure.loads_of(text)
  local plain = text:gsub("\\%%", "  "):gsub("%%[^\n]*", "")
  local result = {}
  for start, command in plain:gmatch("()\\(%a+)") do
    local kind = COMMANDS[command]
    if kind then
      local rest = plain:sub(start + #command + 1)
      rest = rest:gsub("^%s*%b[]", "", 1)
      local list = rest:match("^%s*(%b{})")
      if list and not list:find("[\\#]") then
        for item in list:sub(2, -2):gmatch("[^,]+") do
          local name = item:gsub("^%s+", ""):gsub("%s+$", "")
          if name ~= "" then
            result[#result + 1] = kind .. ":" .. name
          end
        end
      end
    end
  end
  return result
end

-- Adds to the set loads each load that its members make, transitively. The
-- function find returns the path of a file of the TeX tree, or nil; it defaults
-- to kpse.find_file.
function closure.expand(loads, find)
  find = find or default_find
  local queue = {}
  for load in pairs(loads) do
    queue[#queue + 1] = load
  end
  while #queue > 0 do
    local load = table.remove(queue)
    local kind, name = load:match("^(%a+):(.+)$")
    local file = kind and FILES[kind] and FILES[kind](name)
    if file then
      if cache[file] == nil then
        local path = find(file)
        local handle = path and io.open(path, "rb")
        if handle then
          cache[file] = closure.loads_of(handle:read("a"))
          handle:close()
        else
          cache[file] = false
        end
      end
      for _, made in ipairs(cache[file] or {}) do
        if not loads[made] then
          loads[made] = true
          queue[#queue + 1] = made
        end
      end
    end
  end
  return loads
end

return closure
