-- scholia/tests/rewrite/run.lua
-- Runs the golden cases of cases.lua on the modules of the rewrite script, and
-- exits with 1 when a case fails.
--   texlua tests/rewrite/run.lua          from the folder scholia/

local here = arg[0]:match("^(.*)/[^/]*$") or "."
package.path = here .. "/../../scripts/?.lua;" .. package.path

local scanner = require("rewrite.scanner")
local edits = require("rewrite.edits")
local files = require("rewrite.files")
local rules = require("rewrite.rules")
local cli = require("rewrite.cli")
local data = dofile(here .. "/../../scripts/rewrite-data.lua")
local cases = dofile(here .. "/cases.lua")

local function show(value)
  if type(value) == "table" then
    local parts = {}
    for _, item in ipairs(value) do
      parts[#parts + 1] = show(item)
    end
    return "{" .. table.concat(parts, ", ") .. "}"
  end
  return string.format("%q", tostring(value))
end

local function render_tokens(tokens)
  local parts = {}
  for _, token in ipairs(tokens) do
    if token.kind == "space" or token.kind == "newline" then
      parts[#parts + 1] = token.kind
    else
      parts[#parts + 1] = token.kind .. ":" .. token.text
    end
  end
  return table.concat(parts, " ")
end

-- Applies a unified diff to a text; returns nil when a line does not match.
-- Each line keeps its own final break: a kept or deleted line has the break of
-- the old text, an added line has one unless a marker follows it.
local function patch(old, diff)
  local lines, position = {}, 1
  while position <= #old do
    local stop = old:find("\n", position, true)
    if stop then
      lines[#lines + 1] = {text = old:sub(position, stop - 1), eol = true}
      position = stop + 1
    else
      lines[#lines + 1] = {text = old:sub(position), eol = false}
      position = #old + 1
    end
  end
  local result, cursor, last = {}, 1, nil
  for line in diff:gmatch("(.-)\n") do
    local a_start = line:match("^@@ %-(%d+)")
    if a_start then
      a_start = tonumber(a_start)
      if tonumber(line:match("^@@ %-%d+,(%d+)")) == 0 then
        a_start = a_start + 1
      end
      while cursor < a_start do
        result[#result + 1] = lines[cursor]
        cursor = cursor + 1
      end
    elseif line:sub(1, 4) == "--- " or line:sub(1, 4) == "+++ " then
      last = nil
    elseif line == "\\ No newline at end of file" then
      if last then
        last.eol = false
      end
    else
      local op, content = line:sub(1, 1), line:sub(2)
      if op == " " or op == "-" then
        if not lines[cursor] or lines[cursor].text ~= content then
          return nil
        end
        if op == " " then
          last = {text = content, eol = lines[cursor].eol}
          result[#result + 1] = last
        else
          last = nil
        end
        cursor = cursor + 1
      elseif op == "+" then
        last = {text = content, eol = true}
        result[#result + 1] = last
      end
    end
  end
  while cursor <= #lines do
    result[#result + 1] = lines[cursor]
    cursor = cursor + 1
  end
  local out = {}
  for _, item in ipairs(result) do
    out[#out + 1] = item.text .. (item.eol and "\n" or "")
  end
  return table.concat(out)
end

local failures = 0
local covered = {}
local function fail(case, message)
  failures = failures + 1
  print("FAIL " .. case.name .. ": " .. message)
end

for _, case in ipairs(cases) do
  if case.kind == "tokens" then
    local got = render_tokens((scanner.tokenize(case.input, {verbatim = case.verbatim})))
    if got ~= case.expected then
      fail(case, "tokens " .. show(got) .. " instead of " .. show(case.expected))
    end
  elseif case.kind == "arguments" then
    local tokens = scanner.tokenize(case.input)
    local args = scanner.arguments(tokens, 1, case.spec)
    local got = {}
    for k, arg in ipairs(args) do
      got[k] = arg.present and case.input:sub(arg.inner_first or arg.first, arg.inner_last or arg.last) or false
    end
    if show(got) ~= show(case.expected) then
      fail(case, "arguments " .. show(got) .. " instead of " .. show(case.expected))
    end
  elseif case.kind == "apply" then
    local got = edits.apply(case.input, case.edits)
    if got ~= case.expected then
      fail(case, "text " .. show(got) .. " instead of " .. show(case.expected))
    end
  elseif case.kind == "overlap" then
    local ok = pcall(edits.apply, case.input, case.edits)
    if ok then
      fail(case, "the edits applied without an error")
    end
  elseif case.kind == "diff" then
    local got = edits.diff(case.path, case.old, case.new)
    if got ~= case.expected then
      fail(case, "diff " .. show(got) .. " instead of " .. show(case.expected))
    elseif got ~= "" and patch(case.old, got) ~= case.new then
      fail(case, "the diff does not turn the old text into the new text")
    end
  elseif case.kind == "diff-random" then
    math.randomseed(case.seed)
    local function random_text()
      local lines = {}
      for _ = 1, math.random(0, 12) do
        lines[#lines + 1] = string.char(96 + math.random(1, 4))
      end
      local text = table.concat(lines, "\n")
      if #lines > 0 and math.random() < 0.8 then
        text = text .. "\n"
      end
      return text
    end
    for _ = 1, case.count do
      local old, new = random_text(), random_text()
      if old ~= new and patch(old, edits.diff("f", old, new)) ~= new then
        fail(case, "the diff of " .. show(old) .. " and " .. show(new) .. " does not apply")
        break
      end
    end
  elseif case.kind == "files" then
    local known = {}
    for _, name in ipairs(case.known or {}) do
      known[name] = true
    end
    local got = files.collect(here .. "/" .. case.main, {
      defines = case.defines,
      find = function(name)
        return known[name]
      end,
    })
    local unresolved = {}
    for _, item in ipairs(got.unresolved) do
      unresolved[#unresolved + 1] = item.argument
    end
    for _, field in ipairs({"files", "packages"}) do
      if show(got[field]) ~= show(case.expected[field]) then
        fail(case, field .. " " .. show(got[field]) .. " instead of " .. show(case.expected[field]))
      end
    end
    if show(unresolved) ~= show(case.expected.unresolved) then
      fail(case, "unresolved " .. show(unresolved) .. " instead of " .. show(case.expected.unresolved))
    end
  elseif case.kind == "rewrite" then
    local result = rules.rewrite(case.input, data, {keep = case.keep, context = case.context})
    if result.text ~= case.expected then
      fail(case, "text " .. show(result.text) .. " instead of " .. show(case.expected))
    end
    for _, fragment in ipairs(case.notes or {}) do
      local found = false
      for _, note in ipairs(result.notes) do
        found = found or note.message:find(fragment, 1, true) ~= nil
      end
      if not found then
        fail(case, "no note holds " .. show(fragment))
      end
    end
    if not case.notes and #result.notes > 0 then
      fail(case, "unexpected note " .. show(result.notes[1].message))
    end
    local again = rules.rewrite(result.text, data, {keep = case.keep})
    if #again.edits > 0 then
      fail(case, "a second run changes the text into " .. show(again.text))
    end
    for _, name in ipairs(case.covers or {}) do
      covered[name] = true
    end
  elseif case.kind == "cli" then
    -- A copy of the tree cli/ in the folder build/rewrite-cli of the repository,
    -- where the command runs.
    local scratch = here .. "/../../../build/rewrite-cli"
    lfs.mkdir(here .. "/../../../build")
    lfs.mkdir(scratch)
    for name in lfs.dir(scratch) do
      if name ~= "." and name ~= ".." then
        os.remove(scratch .. "/" .. name)
      end
    end
    for name in lfs.dir(here .. "/cli") do
      if name:match("%.tex$") then
        local source = io.open(here .. "/cli/" .. name, "rb")
        local copy = io.open(scratch .. "/" .. name, "wb")
        copy:write(source:read("a"))
        source:close()
        copy:close()
      end
    end
    local previous = lfs.currentdir()
    lfs.chdir(scratch)
    local function capture()
      local chunks = {}
      return {write = function(_, text) chunks[#chunks + 1] = text end,
        text = function() return table.concat(chunks) end}
    end
    local out, err = capture(), capture()
    local code = cli.run(case.args, out, err, data)
    local second
    if case.files then
      local out2, err2 = capture(), capture()
      second = {code = cli.run({table.unpack(case.args, 2)}, out2, err2, data), out = out2.text()}
    end
    local written = {}
    for name in pairs(case.files or {}) do
      local file = io.open(name, "rb")
      written[name] = file and file:read("a")
      if file then
        file:close()
      end
    end
    lfs.chdir(previous)
    for name in lfs.dir(scratch) do
      if name ~= "." and name ~= ".." then
        os.remove(scratch .. "/" .. name)
      end
    end
    lfs.rmdir(scratch)
    if code ~= case.code then
      fail(case, "exit code " .. code .. " instead of " .. case.code .. "; " .. show(err.text()))
    end
    for _, fragment in ipairs(case.out or {}) do
      if not out.text():find(fragment, 1, true) then
        fail(case, "the output lacks " .. show(fragment))
      end
    end
    for _, fragment in ipairs(case.absent_out or {}) do
      if out.text():find(fragment, 1, true) then
        fail(case, "the output holds " .. show(fragment))
      end
    end
    for _, fragment in ipairs(case.err or {}) do
      if not err.text():find(fragment, 1, true) then
        fail(case, "the report lacks " .. show(fragment) .. "; it holds " .. show(err.text()))
      end
    end
    for fragment, expected in pairs(case.err_count or {}) do
      local _, count = err.text():gsub(fragment:gsub("%p", "%%%0"), "")
      if count ~= expected then
        fail(case, "the report holds " .. show(fragment) .. " " .. count .. " times instead of " .. expected)
      end
    end
    for name, expected in pairs(case.files or {}) do
      if written[name] ~= expected then
        fail(case, "the file " .. name .. " holds " .. show(written[name]))
      end
    end
    if second and (second.code ~= 0 or second.out ~= "") then
      fail(case, "a second run exits with " .. second.code .. " and prints " .. show(second.out))
    end
    for _, name in ipairs(case.covers or {}) do
      covered[name] = true
    end
  elseif case.kind == "icons" then
    local registry = io.open(here .. "/" .. case.registry, "rb"):read("a")
    local names = {}
    for name in registry:gmatch("\\semeiaDeclareIcon{([%w%-]+)}{semeia%-icon%-") do
      names[name] = true
      if not data.icons.registered[name] then
        fail(case, "the registry holds " .. name .. ", which the data file lacks")
      end
    end
    for name in pairs(data.icons.registered) do
      if not names[name] then
        fail(case, "the data file holds " .. name .. ", which the registry lacks")
      end
    end
    for stem in pairs(data.icons.colors) do
      if not (data.icons.renamed[stem] or data.icons.registered[stem]) then
        fail(case, "the colour table holds " .. stem .. ", which no name serves")
      end
    end
    for stem, name in pairs(data.icons.renamed) do
      if not (data.icons.registered[name] and data.icons.colors[stem]) then
        fail(case, "the former file " .. stem .. " lacks a registered name or a colour")
      end
    end
  else
    fail(case, "unknown kind " .. tostring(case.kind))
  end
end

-- Each name that a rule rewrites has a case.
local required = {"form-block", "title-block", "form-mark", "semeiaDeclareIcon", "centered", "box icon", "raw tcolorbox keys",
  "card title", "icon height", "icon color", "arrow keys", "halo keys", "type notion", "type autocheck",
  "outline keys", "outline frame title", "beamer keys", "typed page depth", "optional braces",
  "nested calls", "loading report", "defined former name", "project definition", "shared file",
  "keep option", "write option", "usage error", "deleted report", "undefined report", "scan note",
  "stage parameter", "stage beyond", "stage scan", "counter rename", "provisions report", "counter report",
  "internal report", "collision report", "provisions closure", "tcolorbox options"}
for _, spec in ipairs(data.inventory) do
  for _, row in ipairs(spec.rows) do
    for _, template in ipairs(row.rewrite or {}) do
      required[#required + 1] = template.environment or template.command
    end
    for _, name in ipairs(row.undefined and row.undefined.names or {}) do
      required[#required + 1] = (name:gsub("^\\", ""))
    end
  end
end
for _, duplicate in ipairs(data.deleted.duplicate_of) do
  required[#required + 1] = (duplicate.name:gsub("^\\", ""))
end
for _, name in ipairs(required) do
  if not covered[name] then
    failures = failures + 1
    print("FAIL no case covers " .. name)
  end
end

if failures > 0 then
  print(failures .. " of " .. #cases .. " rewrite case(s) failed")
  os.exit(1)
end
print("rewrite cases: " .. #cases .. " passed")
