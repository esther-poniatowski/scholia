-- scholia/scripts/rewrite/files.lua
-- The files of a document for the rewrite script: the main file, and each local
-- file that it loads with \input, \include, \usepackage or \RequirePackage,
-- read in the order of TeX. A path resolves relative to the folder of the main
-- file, where TeX compiles it. A macro in a path expands from a literal
-- definition read earlier, \newcommand, \renewcommand, \providecommand or \def,
-- or from an option --define. A bare package name without a local file is a
-- package of the TeX tree, which the script records and does not read. The
-- package scholia and its modules scholia-*, loaded by a path, are the former
-- package, whose files the script records and never reads.

local scanner = require("rewrite.scanner")

local files = {}

local function exists(path)
  local file = io.open(path, "rb")
  if file then
    file:close()
    return true
  end
  return false
end

local function read(path)
  local file = assert(io.open(path, "rb"))
  local text = file:read("a")
  file:close()
  return text
end

-- Removes the segments . and the segments that a .. cancels.
function files.normalize(path)
  local absolute = path:sub(1, 1) == "/"
  local parts = {}
  for part in path:gmatch("[^/]+") do
    if part == ".." and #parts > 0 and parts[#parts] ~= ".." then
      parts[#parts] = nil
    elseif part ~= "." then
      parts[#parts + 1] = part
    end
  end
  return (absolute and "/" or "") .. table.concat(parts, "/")
end

local DEFINERS = {newcommand = true, renewcommand = true, providecommand = true, def = true}
local INPUTS = {input = true, include = true}
local PACKAGES = {usepackage = true, RequirePackage = true}

-- Expands each control word of a path from the definitions; the second result
-- names the first macro without a definition.
local function expand(path, definitions)
  local missing
  local expanded = path:gsub("\\(%a+)%s*", function(name)
    local value = definitions[name]
    if value == nil then
      missing = missing or ("\\" .. name)
      return nil
    end
    return value
  end)
  return expanded, missing
end

-- Collects the files of the document whose main file is main. The options hold
-- defines, a table of macro names and values, verbatim, a list of further
-- verbatim environments, and find, a function that finds a bare package in
-- the TeX tree (by default kpse.find_file). The result holds files, the paths
-- read, relative to the folder of the main file; packages, the bare names of
-- the packages loaded from the TeX tree; and unresolved, each load that no file
-- answers, with its file, its line and its argument.
function files.collect(main, options)
  options = options or {}
  local root = main:match("^(.*)/[^/]*$") or "."
  local definitions = {}
  for name, value in pairs(options.defines or {}) do
    definitions[name] = value
  end
  local find = options.find or function(name)
    if not files.kpse_ready then
      kpse.set_program_name("luatex")
      files.kpse_ready = true
    end
    return kpse.find_file(name, "tex")
  end
  local result = {files = {}, packages = {}, unresolved = {}}
  local seen, seen_package = {}, {}

  local function line_of(text, position)
    local _, count = text:sub(1, position):gsub("\n", "")
    return count + 1
  end

  local visit
  local function load(from, text, position, argument, kind)
    local path, missing = expand(argument, definitions)
    if missing then
      result.unresolved[#result.unresolved + 1] = {file = from, line = line_of(text, position),
        argument = argument, reason = "the macro " .. missing .. " has no literal definition"}
      return
    end
    local candidates
    if kind == "package" then
      candidates = {path .. ".sty"}
    else
      candidates = path:match("%.%w+$") and {path} or {path .. ".tex", path}
    end
    local base = path:match("([^/]+)$")
    if kind == "package" and (base == "scholia" or base:match("^scholia%-")) then
      -- The files of the former package, which the document migrates away from.
      if not seen_package[base] then
        seen_package[base] = true
        result.packages[#result.packages + 1] = base
      end
      return
    end
    for _, candidate in ipairs(candidates) do
      local relative = files.normalize(candidate)
      local full = relative:sub(1, 1) == "/" and relative or (root .. "/" .. relative)
      if exists(full) then
        visit(relative, full)
        if kind == "package" then
          local name = path:match("([^/]+)$")
          if not seen_package[name] then
            seen_package[name] = true
            result.packages[#result.packages + 1] = name
          end
        end
        return
      end
    end
    if kind == "package" and not path:find("/", 1, true) and not argument:find("\\", 1, true) then
      if find(path .. ".sty") then
        if not seen_package[path] then
          seen_package[path] = true
          result.packages[#result.packages + 1] = path
        end
        return
      end
    end
    result.unresolved[#result.unresolved + 1] = {file = from, line = line_of(text, position),
      argument = argument, reason = "no file answers the load"}
  end

  visit = function(relative, full)
    if seen[relative] then
      return
    end
    seen[relative] = true
    result.files[#result.files + 1] = relative
    local text = read(full)
    local tokens = scanner.tokenize(text, {verbatim = options.verbatim})
    local k = 1
    while k <= #tokens do
      local token = tokens[k]
      if token.kind == "cs" and DEFINERS[token.name] then
        local spec = token.name == "def" and "m" or "s m"
        local args, after = scanner.arguments(tokens, k, spec)
        local name_arg = args[#args]
        local name = scanner.value(text, name_arg)
        name = name and name:match("^\\(%a+)$")
        if name then
          local body_args, body_after = scanner.arguments(tokens, after - 1, "o o m")
          local body = scanner.value(text, body_args[3])
          if body and not body_args[1].present then
            definitions[name] = expand(body, definitions)
          end
          k = body_after
        else
          k = after
        end
      elseif token.kind == "cs" and INPUTS[token.name] then
        local args, after = scanner.arguments(tokens, k, "m")
        local argument = scanner.value(text, args[1])
        if argument and args[1].inner_first ~= args[1].first then
          load(relative, text, token.first, argument, "input")
        end
        k = after
      elseif token.kind == "cs" and PACKAGES[token.name] then
        local args, after = scanner.arguments(tokens, k, "o m")
        local list = scanner.value(text, args[2])
        if list then
          for item in list:gmatch("[^,]+") do
            local name = item:gsub("^%s+", ""):gsub("%s+$", "")
            if name ~= "" then
              load(relative, text, token.first, name, "package")
            end
          end
        end
        k = after
      else
        k = k + 1
      end
    end
  end

  local name = main:match("([^/]*)$")
  visit(name, main)
  return result
end

return files
