-- build.lua
-- The build file of the repository, which holds four packages: semeia,
-- scholia, paideia and scholia-classic. Each package folder holds its own
-- build.lua; this file runs a target in each package, in the order of their
-- requirements.
--
-- Usage:
--   l3build check   - check each package from a clean build, then the gates
--                     of the repository and the examples of the manual
--   l3build ctan    - build the archive of each package from a clean build
--   l3build install - install each package into the local texmf tree
--   l3build doc     - typeset the manual of each package from a clean build
--   l3build manifest - write the file MANIFEST.md of each package
--   l3build clean   - delete the build outputs
--   l3build tag     - run the target tag in each package

module  = ""
modules = {"semeia", "scholia", "paideia", "scholia-classic"}

-- The scratch installation that the examples check reads.
local installed = "build/installed"

-- The complete documents of the manuals, each in the folder docs/manual/examples/
-- of its package; the other files of these folders hold one declaration or one
-- example each.
local manual_examples = {
  {package = "scholia", name = "report"},
  {package = "scholia", name = "slides"},
  {package = "paideia", name = "worksheet"},
}

-- The line that gives a complete document the look scholia-classic, which the
-- manual of scholia-classic states.
local look_line = "\\usepackage{scholia-classic}\n"

-- The packages share the folder build/, and l3build check never empties the
-- folder of installed requirements, so each package runs its target after the
-- target clean.
local function from_clean_build(target)
  for _, package in ipairs(modules) do
    local errorlevel = call({package}, "clean")
    if errorlevel ~= 0 then
      return errorlevel
    end
    errorlevel = call({package}, target)
    if errorlevel ~= 0 then
      return errorlevel
    end
  end
  return 0
end

local function install_scratch()
  local errorlevel = cleandir(installed)
  if errorlevel ~= 0 then
    return errorlevel
  end
  mkdir(installed .. "/texmf")
  return call(modules, "install", {texmfhome = abspath(installed .. "/texmf")})
end

local function warning_count(log, document)
  local warnings = 0
  for line in io.lines(log) do
    if string.find(line, "^LaTeX .-Warning: ") or string.find(line, "^Package %S+ Warning: ")
        or string.find(line, "^Class %S+ Warning: ") or string.find(line, "^pdfTeX warning") then
      warnings = warnings + 1
      print("Warning in " .. document .. ": " .. line)
    end
  end
  return warnings
end

-- The complete examples of the manuals load the packages by the lines that the
-- manuals print. Each compiles twice against the scratch installation with no
-- warning in its last log, once as written and once with the look line before
-- \begin{document}; every file of the four packages that an example reads lies
-- in that installation, and each package is read by an example.
local function check_examples()
  local errorlevel = install_scratch()
  if errorlevel ~= 0 then
    return errorlevel
  end
  local texmf = abspath(installed .. "/texmf")
  local prefix = texmf .. "/tex/latex/"
  local root = installed .. "/examples"
  mkdir(root)
  local read = {}
  local documents = {}
  for _, example in ipairs(manual_examples) do
    local source = example.package .. "/docs/manual/examples"
    errorlevel = cp(example.name .. ".tex", source, root)
    if errorlevel ~= 0 then
      return errorlevel
    end
    documents[#documents + 1] = example.name
    local content = io.open(source .. "/" .. example.name .. ".tex"):read("a")
    local drawn, count = string.gsub(content, "\\begin{document}", look_line .. "\n\\begin{document}", 1)
    if count ~= 1 then
      print("The example " .. example.name .. ".tex has no line \\begin{document}.")
      return 1
    end
    local file = io.open(root .. "/" .. example.name .. "-classic.tex", "w")
    file:write(drawn)
    file:close()
    documents[#documents + 1] = example.name .. "-classic"
  end
  for _, example in ipairs(documents) do
    local document = example .. ".tex"
    for _ = 1, 2 do
      errorlevel = run(root, 'TEXMFHOME="' .. texmf
        .. '" pdflatex -interaction=nonstopmode -halt-on-error -file-line-error -recorder "' .. document .. '"')
      if errorlevel ~= 0 then
        return errorlevel
      end
    end
    if warning_count(root .. "/" .. example .. ".log", document) ~= 0 then
      return 1
    end
    for line in io.lines(root .. "/" .. example .. ".fls") do
      local path = string.match(line, "^INPUT (.*)$")
      local name = path and string.match(path, "([^/]*)$")
      if name and (string.find(name, "^scholia") or string.find(name, "^paideia") or string.find(name, "^semeia")) then
        if string.sub(path, 1, #prefix) ~= prefix then
          print("The example " .. document .. " read " .. path .. " outside the installed packages.")
          return 1
        end
        read[string.match(string.sub(path, #prefix + 1), "^([^/]+)/")] = true
      end
    end
  end
  for _, package in ipairs(modules) do
    if not read[package] then
      print("No example of the manual read the installed package " .. package .. ".")
      return 1
    end
  end
  return 0
end

-- The gates that read the whole repository: the audit of the visual baselines
-- checks the coverage record against the target records and the baseline
-- records of the four packages, whose baselines cover targets of other
-- packages, and the examples check compiles the manual examples.
local function check_repository()
  local errorlevel = run(".", "ruby support/visual-baseline audit")
  if errorlevel ~= 0 then
    return errorlevel
  end
  return check_examples()
end

local targets = {
  check = function()
    local errorlevel = from_clean_build("check")
    if errorlevel ~= 0 then
      return errorlevel
    end
    return check_repository()
  end,
  ctan = function()
    return from_clean_build("ctan")
  end,
  install = function()
    return call(modules, "install")
  end,
  doc = function()
    return from_clean_build("doc")
  end,
  manifest = function()
    return call(modules, "manifest")
  end,
  clean = function()
    local errorlevel = call(modules, "clean")
    if errorlevel ~= 0 then
      return errorlevel
    end
    return cleandir(installed)
  end,
  tag = function()
    return call(modules, "tag")
  end,
}

function main(target)
  local action = targets[target]
  if not action then
    print("The repository has no target " .. tostring(target) .. "; its targets are check, ctan, install, doc, manifest, clean and tag.")
    os.exit(1)
  end
  os.exit(action() == 0 and 0 or 1)
end
