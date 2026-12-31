-- support/checks.lua
-- The steps of the check hook shared by the build files of the four packages.
-- A build file loads this file with dofile and composes the steps of its
-- package in its checkinit_hook; checks.run runs them in order and stops at
-- the first step that fails. Each step is a function that returns 0 when it
-- passes. The steps run in the package folder, from which l3build reads the
-- build file, and use the l3build functions abspath, basename, fileexists,
-- filelist, run and tree, the folder testdir and the variables checkdeps,
-- maindir and module.

local checks = {}

local function read_file(path)
  local file = assert(io.open(path, "rb"))
  local content = file:read("*all")
  file:close()
  return content
end

local function file_contains(path, fragment)
  local file = io.open(path, "r")
  if not file then
    return false
  end
  for line in file:lines() do
    if string.find(line, fragment, 1, true) then
      file:close()
      return true
    end
  end
  file:close()
  return false
end

local document_cases = assert(loadfile(maindir .. "/support/document-cases.lua"))(file_contains)

-- The search path of the check tree: the folder that l3build check empties and
-- fills with the package, the packages that it requires and the files of
-- tests/support. A build reads no other copy of the packages.
function checks.tree()
  return abspath(testdir) .. ":"
end

function checks.run(steps)
  for _, step in ipairs(steps) do
    local errorlevel = step()
    if errorlevel ~= 0 then
      return errorlevel
    end
  end
  return 0
end

-- A step that runs one command in the package folder.
function checks.command(command)
  return function()
    return run(".", command)
  end
end

-- Compiles each fixture of tests/ against the check tree. The recorder file of
-- each compilation lists every file that it read. The search path names the
-- tree relative to tests/, because a PDF records the path of each file that it
-- includes, such as an icon, and the fixture PDFs are committed. pdfTeX takes
-- the dates and the identifier of each PDF from SOURCE_DATE_EPOCH, so that a
-- compilation of an unchanged fixture writes the bytes of the committed PDF.
-- The date is the date of the builds of support/visual_baseline.rb.
function checks.fixtures(files)
  return function()
    local tree = string.find(testdir, "^/") and testdir or ("../" .. testdir)
    for _, file in ipairs(files) do
      local errorlevel = run("tests", 'SOURCE_DATE_EPOCH=946684800 FORCE_SOURCE_DATE=1 TEXINPUTS="' .. tree
        .. ':" latexmk -pdf -interaction=nonstopmode -halt-on-error -file-line-error -recorder "' .. file .. '"')
      if errorlevel ~= 0 then
        return errorlevel
      end
    end
    return 0
  end
end

-- Inflate each Flate stream of a PDF file, so that a search also reaches the
-- objects that an object stream compresses. Returns the raw bytes followed by
-- each inflated stream.
local function pdf_texts(path)
  local data = read_file(path)
  local texts = {data}
  local position = 1
  while true do
    local first, last = data:find("stream\r?\n", position)
    if not first then
      break
    end
    local stop = data:find("endstream", last + 1, true)
    if not stop then
      break
    end
    if data:sub(math.max(1, first - 400), first):find("/FlateDecode", 1, true) then
      local ok, inflated = pcall(zlib.decompress, data:sub(last + 1, stop - 1))
      if ok and inflated then
        texts[#texts + 1] = inflated
      end
    end
    position = stop + 9
  end
  return texts
end

-- A drawing uses transparency through a constant alpha below 1, a soft mask
-- or a blend mode other than Normal; only such a drawing needs a page group.
local function pdf_uses_transparency(texts)
  for _, text in ipairs(texts) do
    for alpha in text:gmatch("/[cC][aA]%s+([%d%.]+)") do
      if tonumber(alpha) and tonumber(alpha) < 1 then
        return true
      end
    end
    for rest in text:gmatch("/SMask%s*(/?%a*)") do
      if rest ~= "/None" then
        return true
      end
    end
    for mode in text:gmatch("/BM%s*/(%a+)") do
      if mode ~= "Normal" then
        return true
      end
    end
  end
  return false
end

-- A drawing sets a colour through an operator that sets a colour or a colour
-- space: rg, RG, g, G, k, K, sc, SC, scn, SCN, cs or CS. An icon without these
-- operators takes the colour in force where \semeiaicon draws it.
local function pdf_sets_color(texts)
  local patterns = {
    "[%d%.]%s+[rR][gG]%s",
    "[%d%.]%s+[kK]%s",
    "[%d%.]%s+[gG]%s",
    "%s[sS][cC][nN]?%s",
    "/[%w%-]+%s+[cC][sS]%s",
  }
  for _, text in ipairs(texts) do
    local padded = " " .. text .. " "
    for _, pattern in ipairs(patterns) do
      if padded:find(pattern) then
        return true
      end
    end
  end
  return false
end

local function pdf_has_page_group(texts)
  for _, text in ipairs(texts) do
    if text:find("/Transparency", 1, true) then
      return true
    end
  end
  return false
end

-- The icon set of semeia registers each file with \semeiaDeclareIcon. Each
-- declaration stands alone on its line and names its file by its name alone,
-- which TeX finds in any installed layout. Returns the registered names, and
-- the registered files with the name of each.
local function registered_icons(registry)
  local names, files = {}, {}
  for line in read_file(registry):gmatch("[^\n]+") do
    local name, file = line:match("^\\semeiaDeclareIcon{([^}]*)}{([^}]*)}%s*$")
    if name then
      names[name] = true
      files[file] = name
    end
  end
  return names, files
end

local function report_problems(title, problems)
  if #problems == 0 then
    return 0
  end
  table.sort(problems)
  print(title)
  for _, message in ipairs(problems) do
    print("  " .. message)
  end
  return 1
end

-- The audit of the icon files: each registered file carries the name
-- semeia-icon-<name>.pdf and exists in the folder of the icons, each icon of
-- that folder is registered, no icon sets a colour, and no icon declares a
-- page transparency group that its drawing does not use: pdfTeX warns when one
-- page includes several files with a page group.
function checks.icon_files(registry, icon_dir)
  return function()
    local problems = {}
    local _, files = registered_icons(registry)
    for file, name in pairs(files) do
      local path = icon_dir .. "/" .. file
      if file ~= "semeia-icon-" .. name .. ".pdf" then
        problems[#problems + 1] = "icon " .. name .. " is not registered as semeia-icon-" .. name .. ".pdf: " .. file
      end
      if not fileexists(path) then
        problems[#problems + 1] = "registered icon file missing: " .. path
      else
        local texts = pdf_texts(path)
        if pdf_sets_color(texts) then
          problems[#problems + 1] = "icon sets a colour; run scripts/semeia-strip-colors on it: " .. path
        end
        if pdf_has_page_group(texts) and not pdf_uses_transparency(texts) then
          problems[#problems + 1] = "icon declares a page transparency group that its drawing does not use: " .. path
        end
      end
    end
    for _, p in ipairs(tree(icon_dir, "*.pdf")) do
      local file = string.gsub(p.src, "^%./", "")
      if not files[file] then
        problems[#problems + 1] = "shipped icon without a registered name: " .. icon_dir .. "/" .. file
      end
    end
    return report_problems("Icon audit failed:", problems)
  end
end

-- The audit of the icon references of the modules in src/: no module names a
-- PNG icon, and each icon file that a module names has a name of the registry.
-- A package that requires no icon set passes no registry, and then no module
-- may name an icon file. The registry itself is not scanned.
function checks.icon_references(registry)
  return function()
    local problems = {}
    local names = registry and registered_icons(registry) or {}
    for _, p in ipairs(tree("src", "**/*.sty")) do
      local file = "src/" .. string.gsub(p.src, "^%./", "")
      if file ~= registry then
        local content = read_file(file)
        for stem in string.gmatch(content, "([%w%-]+)%.png") do
          problems[#problems + 1] = "runtime PNG icon reference in " .. file .. ": " .. stem .. ".png"
        end
        -- A file name follows a brace, an equals sign or a space; this leaves
        -- out macro names such as \scholia@icon@name.pdf.
        for stem in string.gmatch(content, "[{=%s]([%w%-]+)%.pdf") do
          if not names[stem] then
            problems[#problems + 1] = "icon file without a registered name in " .. file .. ": " .. stem .. ".pdf"
          end
        end
      end
    end
    return report_problems("Icon reference audit failed:", problems)
  end
end

-- A document without a look reads no icon. The recorder file of each plain
-- fixture, a fixture whose name ends in -plain.tex, lists every file that its
-- compilation read, and each icon file carries the prefix semeia-icon- in any
-- folder from which TeX reads it.
function checks.plain_recorders(files)
  return function()
    local audited = 0
    for _, file in ipairs(files) do
      if string.find(file, "-plain.tex", 1, true) then
        local path = "tests/" .. string.gsub(file, "%.tex$", ".fls")
        if not fileexists(path) then
          print("Missing recorder file: " .. path)
          return 1
        end
        if file_contains(path, "semeia-icon-") then
          print("A plain fixture reads an icon: " .. path)
          return 1
        end
        audited = audited + 1
      end
    end
    if audited == 0 then
      print("The recorder audit found no plain fixture.")
      return 1
    end
    return 0
  end
end

-- The aliases of the string lookup must map every name that the installed
-- babel and polyglossia set for English and French, and name only installed
-- languages. A name with a region, such as french-ca, maps by the part before
-- its hyphen, as the string lookup does. Four installed names are exempt.
local language_exemptions = {
  french3 = "part of french.ldf, not a language option",
  francais = "deprecated; fails to compile with babel 26.4",
  frenchb = "deprecated; fails to compile with babel 26.4",
  canadien = "deprecated; fails to compile with babel 26.4",
}

local function kpse_dir(file)
  local handle = io.popen("kpsewhich " .. file)
  local path = handle:read("*l")
  handle:close()
  return path and string.match(path, "^(.*)/[^/]*$")
end

local function declared_aliases(strings_file)
  local text = string.gsub(read_file(strings_file), "%%[^\n]*", "")
  local aliases = {}
  for code, names in string.gmatch(text, "\\scholiaDeclareLanguage%s*{%s*([%w-]+)%s*}%s*(%b{})") do
    aliases[code] = code
    for name in string.gmatch(string.sub(names, 2, -2), "[^,%s]+") do
      aliases[name] = code
    end
  end
  return aliases
end

local function installed_languages()
  local names = {}
  local locale = string.match(kpse_dir("babel-fr.ini"), "^(.*)/[^/]*$")
  for code, ldf in pairs({en = "english.ldf", fr = "french.ldf"}) do
    for _, file in ipairs(filelist(locale .. "/" .. code, "babel-*.tex")) do
      names[string.match(file, "^babel%-(.*)%.tex$")] = code
    end
    for _, file in ipairs(filelist(kpse_dir(ldf), "*.ldf")) do
      names[(string.gsub(file, "%.ldf$", ""))] = code
    end
    names[string.match(ldf, "^(.*)%.ldf$")] = code
  end
  if kpse_dir("gloss-english.ldf") then names.english = "en" end
  if kpse_dir("gloss-french.ldf") then names.french = "fr" end
  return names
end

function checks.language_aliases(strings_file)
  return function()
    local aliases = declared_aliases(strings_file)
    local installed = installed_languages()
    local errorlevel = 0
    for name, code in pairs(installed) do
      local mapped = aliases[name] or aliases[string.match(name, "^([^-]+)-") or ""]
      if not language_exemptions[name] and mapped ~= code then
        print("The installed language name " .. name .. " does not map to the code " .. code .. ".")
        errorlevel = 1
      end
    end
    for name, code in pairs(aliases) do
      if name ~= code and installed[name] ~= code then
        print("The alias " .. name .. " names no installed language of the code " .. code .. ".")
        errorlevel = 1
      end
    end
    return errorlevel
  end
end

-- Each string table of a package holds the strings of its English table, which
-- the core reads as the fallback and turns into the keys strings/<string>, and
-- no other string. A braced value is dropped before the entries split at commas.
local function string_keys(path)
  local text = string.gsub(read_file(path), "%%[^\n]*", "")
  local keys = {}
  for body in string.gmatch(text, "\\scholiaDeclareStrings%s*%b{}%s*%b{}%s*(%b{})") do
    local entries = string.gsub(string.sub(body, 2, -2), "%b{}", "")
    for entry in string.gmatch(entries, "[^,]+") do
      local key = string.match(entry, "^%s*(.-)%s*=")
      if key then
        keys[key] = true
      end
    end
  end
  return keys
end

function checks.string_parity(string_dir)
  return function()
    local errorlevel = 0
    local englishes = filelist(string_dir, "*-en.tex")
    if #englishes == 0 then
      print("The folder " .. string_dir .. " holds no English string table.")
      return 1
    end
    for _, english in ipairs(englishes) do
      local prefix = string.match(english, "^(.*)%-en%.tex$")
      local reference = string_keys(string_dir .. "/" .. english)
      for _, table_file in ipairs(filelist(string_dir, prefix .. "-*.tex")) do
        local keys = string_keys(string_dir .. "/" .. table_file)
        for key in pairs(reference) do
          if not keys[key] then
            print("The string table " .. table_file .. " lacks the string " .. key .. " of " .. english .. ".")
            errorlevel = 1
          end
        end
        for key in pairs(keys) do
          if not reference[key] then
            print("The string table " .. table_file .. " holds the string " .. key .. ", absent from " .. english .. ".")
            errorlevel = 1
          end
        end
      end
    end
    return errorlevel
  end
end

-- Loads a case file with the search path of the check tree as its first
-- argument, followed by the given arguments. A case file returns its groups.
function checks.load_cases(case_file, ...)
  return assert(loadfile(case_file))(checks.tree(), ...)
end

-- Runs each group of document cases of a case file through
-- support/document-cases.lua.
function checks.cases(case_file, ...)
  local arguments = table.pack(...)
  return function()
    local cases = checks.load_cases(case_file, table.unpack(arguments, 1, arguments.n))
    for _, group in ipairs(cases.groups) do
      local errorlevel = document_cases.run(group)
      if errorlevel ~= 0 then
        return errorlevel
      end
    end
    return 0
  end
end

-- Scans each production file of the package for the syntax that its layer must
-- not hold. The skin files that its adapters must not load come from its own
-- target record and from the records of the packages named in checkdeps.
function checks.static_boundary()
  return function()
    local command = 'ruby "' .. maindir .. '/support/static-boundary" check --package ' .. module
    for _, dependency in ipairs(checkdeps) do
      command = command .. " --requires " .. basename(dependency)
    end
    return run(".", command)
  end
end

-- Checks the date tests of the package against the table requirements of its
-- build file, which names the minimum date of each package of checkdeps. Each
-- test names a module of a required package, the package of the build file
-- and the date of the table, twice; each \RequirePackage of a module of a
-- required package precedes a test of that package in its file; and each
-- required package has a test. support/tags.lua defines the form of a test.
function checks.requirement_dates(requirements)
  return function()
    local tags = dofile(maindir .. "/support/tags.lua")
    local problems = {}
    local owner = {}
    local declared = {}
    for _, dependency in ipairs(checkdeps) do
      local package = basename(dependency)
      declared[package] = true
      for _, p in ipairs(tree(dependency .. "/src", "**/*.sty")) do
        owner[(string.gsub(basename(p.src), "%.sty$", ""))] = package
      end
      if not requirements[package] then
        problems[#problems + 1] = "checkdeps names " .. package .. ", which the table requirements does not date"
      end
    end
    for package in pairs(requirements) do
      if not declared[package] then
        problems[#problems + 1] = "the table requirements dates " .. package .. ", which checkdeps does not name"
      end
    end
    local tested = {}
    for _, glob in ipairs({"**/*.sty", "**/*.tex"}) do
      for _, p in ipairs(tree("src", glob)) do
        local file = "src/" .. string.gsub(p.src, "^%./", "")
        local content = read_file(file)
        local tests = tags.date_tests(content)
        for _, test in ipairs(tests) do
          local minimum = requirements[test.required]
          if owner[test.module] ~= test.required then
            problems[#problems + 1] = file .. " tests " .. test.module .. ", which is no module of " .. test.required
          end
          if test.package ~= module then
            problems[#problems + 1] = file .. " names the requiring package " .. test.package .. " instead of " .. module
          end
          if minimum and (test.date ~= minimum or test.message_date ~= minimum) then
            problems[#problems + 1] = file .. " tests " .. test.required .. " against " .. test.date .. " and "
              .. test.message_date .. " instead of the date " .. minimum .. " of the build file"
          end
          tested[test.required] = true
        end
        for position, name in string.gmatch(content, "()\\RequirePackage%s*{%s*([%w%-]+)%s*}") do
          local package = owner[name]
          if package then
            local found = false
            for _, test in ipairs(tests) do
              if test.first > position and test.required == package then
                found = true
              end
            end
            if not found then
              problems[#problems + 1] = file .. " requires " .. name .. " of " .. package .. " without a later date test"
            end
          end
        end
      end
    end
    for package in pairs(requirements) do
      if not tested[package] then
        problems[#problems + 1] = "no module tests the date of " .. package
      end
    end
    table.sort(problems)
    return report_problems("Requirement date audit failed:", problems)
  end
end

-- Rebuilds each baseline fixture of the package against the check tree and
-- compares its pages with the committed images.
function checks.visual(package)
  return function()
    return run(".", 'ruby "' .. maindir .. '/support/visual-baseline" check --package ' .. package
      .. ' --tree "' .. abspath(testdir) .. '"')
  end
end

-- Compares a copy with its source, byte for byte, such as the image of a
-- reference page that a manual of another package prints.
function checks.same_file(source, copy)
  return function()
    if not fileexists(source) or not fileexists(copy) then
      print("The copy " .. copy .. " or its source " .. source .. " is missing.")
      return 1
    end
    if read_file(source) ~= read_file(copy) then
      print("The copy " .. copy .. " differs from its source " .. source .. "; copy the source again.")
      return 1
    end
    return 0
  end
end

return checks
