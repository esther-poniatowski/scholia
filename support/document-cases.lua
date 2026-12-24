-- support/document-cases.lua
-- Runs the groups of document cases of a package. The build file loads this
-- file with its function file_contains(path, fragment), and the cases of each
-- package stand in a file of their own. The runner uses the l3build functions
-- cleandir, mkdir and run, and the folder testdir.

local file_contains = ...

-- A case group compiles one small document per case. A case with the outcome
-- "error" must fail, and a case with the outcome "success" must compile. The
-- log must then hold each line fragment of `expected`, and no fragment of
-- `absent`, and the printed text must hold each fragment of `text` and, in a
-- case that gives `text`, no fragment of `absent_text`; each of the four is one
-- fragment or a list of fragments.
-- `preamble` lines precede \begin{document}, and `body` lines follow it.
local function document_case_source(group, case)
  return (case.class and ("\\documentclass{" .. case.class .. "}\n") or group.head)
    .. (case.preamble or "") .. "\n\\begin{document}\n" .. (case.body or "x") .. "\n\\end{document}\n"
end

local function fragments(value)
  if value == nil then
    return {}
  end
  return type(value) == "table" and value or {value}
end

-- The printed text of a PDF, read by pdftotext of poppler, which also supplies
-- the rasterizer of the visual baseline. Runs of white space become one space.
local function pdf_text(pdf)
  local handle = io.popen('pdftotext "' .. pdf .. '" -')
  local text = handle:read("*a")
  local ok = handle:close()
  if not ok then
    print("pdftotext could not read " .. pdf .. ".")
    return nil
  end
  return (string.gsub(text, "%s+", " "))
end

local function run_document_cases(group)
  local root = testdir .. "/" .. group.name
  local errorlevel = cleandir(root)
  if errorlevel ~= 0 then
    return errorlevel
  end
  mkdir(root)
  for _, case in ipairs(group.cases) do
    local file = assert(io.open(root .. "/" .. case.file, "w"))
    file:write(document_case_source(group, case))
    file:close()
    -- A case that loads a package synchronized through the auxiliary file,
    -- such as xsim, sets passes; the checks read the log of the last pass.
    local status
    for _ = 1, case.passes or 1 do
      status = run(
        root,
        'TEXINPUTS="' .. group.texinputs .. '" pdflatex -interaction=nonstopmode -halt-on-error "' .. case.file .. '" > /dev/null'
      )
      if status ~= 0 then
        break
      end
    end
    if case.outcome == "error" and status == 0 then
      print("Expected " .. case.file .. " to fail, but it compiled.")
      return 1
    end
    if case.outcome == "success" and status ~= 0 then
      print("Expected " .. case.file .. " to compile, but it failed.")
      return 1
    end
    local log = root .. "/" .. string.gsub(case.file, "%.tex$", ".log")
    for _, fragment in ipairs(fragments(case.expected)) do
      if not file_contains(log, fragment) then
        print("The log of " .. case.file .. " does not hold " .. fragment .. ".")
        return 1
      end
    end
    for _, fragment in ipairs(fragments(case.absent)) do
      if file_contains(log, fragment) then
        print("The log of " .. case.file .. " holds " .. fragment .. ".")
        return 1
      end
    end
    if case.text then
      local text = pdf_text(root .. "/" .. string.gsub(case.file, "%.tex$", ".pdf"))
      if not text then
        return 1
      end
      for _, fragment in ipairs(fragments(case.text)) do
        if not string.find(text, fragment, 1, true) then
          print("The text of " .. case.file .. " does not hold " .. fragment .. ".")
          return 1
        end
      end
      for _, fragment in ipairs(fragments(case.absent_text)) do
        if string.find(text, fragment, 1, true) then
          print("The text of " .. case.file .. " holds " .. fragment .. ".")
          return 1
        end
      end
    end
  end
  return 0
end

return {run = run_document_cases}
