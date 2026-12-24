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
--   l3build doc     - typeset the manual against the installed packages
--   l3build manifest - write the file MANIFEST.md of each package
--   l3build clean   - delete the build outputs
--   l3build tag     - run the target tag in each package

module  = ""
modules = {"semeia", "scholia", "paideia", "scholia-classic"}

-- The scratch installation that the examples check and the manual read.
local installed = "build/installed"

-- The documents of doc/manual/examples/ that compile alone; the other files of
-- that folder hold one declaration each.
local manual_examples = {"report", "worksheet", "slides"}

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

-- The complete examples of the manual load the packages by the lines that the
-- manual prints. Each compiles twice against the scratch installation with no
-- warning in its last log; every file of the four packages that an example
-- reads lies in that installation, and each package is read by an example.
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
  for _, example in ipairs(manual_examples) do
    local document = example .. ".tex"
    cp(document, "doc/manual/examples", root)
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

-- The gates that read the whole repository: the static gate scans each
-- production file for the syntax that its layer must not hold, and the audit of
-- the visual baselines checks the coverage record against the records of the
-- four packages.
local function check_repository()
  for _, command in ipairs({"ruby support/static-boundary check", "ruby support/visual-baseline audit"}) do
    local errorlevel = run(".", command)
    if errorlevel ~= 0 then
      return errorlevel
    end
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
    local errorlevel = install_scratch()
    if errorlevel ~= 0 then
      return errorlevel
    end
    return run("doc", 'TEXMFHOME="' .. abspath(installed .. "/texmf")
      .. '" latexmk -pdf -interaction=nonstopmode -halt-on-error -file-line-error -recorder scholia-manual.tex')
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
