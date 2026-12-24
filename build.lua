-- build.lua for scholia package
-- l3build configuration for CTAN distribution
--
-- Usage:
--   l3build ctan    - Create CTAN distribution archive
--   l3build install - Install to local texmf tree
--
-- Note: Regression fixtures live in tests/ as standalone .tex documents rather
-- than .lvt/.tlg pairs, so `l3build check` uses the check phase as a hook host
-- for the standalone suite instead of the stock log-comparison harness.

module = "scholia"

local regression_test_files = {
  "test-blocks-classic.tex",
  "test-blocks-plain.tex",
  "test-callouts.tex",
  "test-cards.tex",
  "test-competencies-classic.tex",
  "test-competencies-plain.tex",
  "test-core.tex",
  "test-disclosure-classic.tex",
  "test-disclosure-plain.tex",
  "test-exercises-classic.tex",
  "test-exercises-plain.tex",
  "test-grading-classic.tex",
  "test-grading-plain.tex",
  "test-pages-classic.tex",
  "test-pages-plain.tex",
  "test-resources-classic.tex",
  "test-resources-plain.tex",
  "test-semeia.tex",
  "test-sequence-beamer.tex",
  "test-sequence-classic.tex",
  "test-sequence-plain.tex",
  "test-typedpagefull.tex",
}

-- Package metadata
packageversion = "0.2.0"
packagedate    = "2026-03-20"

-- Source files - include all subdirectories
sourcefiles    = {
  "semeia/*.sty",
  "semeia/*.tex",
  "semeia/icons/*.pdf",
  "scholia/*.sty",
  "scholia/core/*.sty",
  "scholia/core/*.tex",
  "scholia/blocks/*.sty",
  "scholia/blocks/*.tex",
  "scholia/math/*.sty",
  "scholia/sequence/*.sty",
  "scholia/sequence/*.tex",
  "scholia/skins/*.sty",
  "scholia/i18n/*.tex",
  "scholia-classic/*.sty",
  "scholia-classic/*.tex",
  "scholia-classic/chromata.yml",
  "scholia-classic/palette/*.yml",
  "scholia-classic/skins/*.tex",
  "paideia/*.sty",
  "paideia/adapters/*.sty",
  "paideia/i18n/*.tex",
  "paideia/skins/*.tex",
}

checkfiles     = {}
testfiledir    = "tests"

-- Installation files
-- l3build unpacks installfiles into a flat temporary directory. Keep only the
-- modules of semeia there, apart from its folder svg/, then install the icons
-- and the folders of the three other packages with tdsdirs.
installfiles   = {"semeia-*.sty", "semeia-base.tex"}

-- Documentation
-- A documentation hook below stages the manual and the nested runtime tree.
-- Keeping this list empty avoids l3build flattening the package directories.
typesetfiles   = {}
docfiles       = {
  "README.md",
  "CHANGES.md",
  "CREDITS.md",
  "MANIFEST.md",
  "doc/scholia-manual.tex",
  "doc/manual/*.tex",
  "doc/manual/examples/*.tex",
  "doc/scholia-manual.pdf",
  "tests/*.tex",
  "tests/*.pdf",
}
textfiles      = {"LICENSE"}

-- Exclude from distribution
excludefiles   = {
  "semeia/svg/*",   -- SVG sources not distributed
  "build.lua",      -- Build script not distributed
}

-- Keep directory structure in TDS
flatten        = false
flattentds     = false

tdsdirs = {
  -- tdsdirs copies a folder with its subfolders, so the SVG sources of semeia
  -- sit in semeia/svg/, outside the folder of the icons.
  ["semeia/icons"] = "tex/latex/scholia/semeia/icons",
  ["scholia"] = "tex/latex/scholia/scholia",
  ["scholia-classic"] = "tex/latex/scholia/scholia-classic",
  ["paideia"] = "tex/latex/scholia/paideia",
}

-- checkinit_hook below runs the standalone regression documents, recorder
-- audits, and installed-use smoke test directly. A real engine is still needed
-- so that l3build enters the check phase and executes the hook.
checkengines   = {"pdftex"}
checkruns      = 0

-- CTAN configuration
ctanpkg        = "scholia"
ctanreadme     = "README.md"
ctanzip        = "scholia"

uploadconfig = {
  pkg          = "scholia",
  version      = packageversion,
  author       = "Esther Poniatowski",
  uploader     = "Esther Poniatowski",
  email        = "esther.poniatowski@ens.psl.eu",
  license      = "lppl1.3c",
  summary      = "Semantic blocks for documents and teaching material",
  description  = [[
    Scholia provides blocks that state their meaning, such as warnings,
    definitions and exercises, and a separate package that draws them.
    The package paideia adds teaching features: exercises, solutions,
    grading scales, answers to fill in and typed pages. The labels follow
    the language of the document, English or French.
  ]],
  topic        = {"class", "education"},
  ctanPath     = "/macros/latex/contrib/scholia",
  repository   = "https://github.com/esther-poniatowski/scholia",
  bugtracker   = "https://github.com/esther-poniatowski/scholia/issues",
}

-- Manifest generation for the nested source tree. The stock l3build manifest
-- walker only lists files in a single directory, so subdirectories such as
-- scholia/core/ and semeia/icons/ must be grouped explicitly.
local manifest_code_layout = {
  {
    name = "Semeia modules (`semeia/`)",
    dir = "semeia",
    files = {"*.sty", "*.tex"},
  },
  {
    name = "Semeia icon set (`semeia/icons/`)",
    dir = "semeia/icons",
    files = {"*.pdf"},
  },
  {
    name = "Scholia entry point (`scholia/`)",
    dir = "scholia",
    files = {"*.sty"},
  },
  {
    name = "Scholia core modules (`scholia/core/`)",
    dir = "scholia/core",
    files = {"*.sty", "*.tex"},
  },
  {
    name = "Scholia block grammar and roles (`scholia/blocks/`)",
    dir = "scholia/blocks",
    files = {"*.sty", "*.tex"},
  },
  {
    name = "Scholia roles of mathematical exposition (`scholia/math/`)",
    dir = "scholia/math",
    files = {"*.sty"},
  },
  {
    name = "Scholia sequences and their plain skin (`scholia/sequence/`)",
    dir = "scholia/sequence",
    files = {"*.sty", "*.tex"},
  },
  {
    name = "Scholia skins (`scholia/skins/`)",
    dir = "scholia/skins",
    files = {"*.sty"},
  },
  {
    name = "Scholia string tables (`scholia/i18n/`)",
    dir = "scholia/i18n",
    files = {"*.tex"},
  },
  {
    name = "Classic look (`scholia-classic/`)",
    dir = "scholia-classic",
    files = {"*.sty", "*.tex", "*.yml"},
  },
  {
    name = "Classic palette records (`scholia-classic/palette/`)",
    dir = "scholia-classic/palette",
    files = {"*.yml"},
  },
  {
    name = "Classic skins (`scholia-classic/skins/`)",
    dir = "scholia-classic/skins",
    files = {"*.tex"},
  },
  {
    name = "Paideia (`paideia/`)",
    dir = "paideia",
    files = {"*.sty"},
  },
  {
    name = "Paideia adapters (`paideia/adapters/`)",
    dir = "paideia/adapters",
    files = {"*.sty"},
  },
  {
    name = "Paideia string tables (`paideia/i18n/`)",
    dir = "paideia/i18n",
    files = {"*.tex"},
  },
  {
    name = "Paideia plain skins (`paideia/skins/`)",
    dir = "paideia/skins",
    files = {"*.tex"},
  },
}

local manifest_doc_layout = {
  {
    name = "Manual sources (`doc/`)",
    dir = "doc",
    files = {"*.tex"},
  },
  {
    name = "Manual preamble and chapters (`doc/manual/`)",
    dir = "doc/manual",
    files = {"*.tex"},
  },
  {
    name = "Manual examples (`doc/manual/examples/`)",
    dir = "doc/manual/examples",
    files = {"*.tex"},
  },
  {
    name = "Documentation PDFs (`doc/`)",
    dir = "doc",
    files = {"*.pdf"},
  },
  {
    name = "Regression tests (`tests/`)",
    dir = "tests",
    files = {"*.tex", "*.pdf"},
  },
  {
    name = "Package metadata",
    dir = ".",
    files = {"README.md", "CHANGES.md", "CREDITS.md", "MANIFEST.md"},
  },
  {
    name = "License",
    dir = ".",
    files = {"LICENSE"},
  },
}

local manifest_repo_only_layout = {
  {
    name = "Build support",
    dir = ".",
    files = {"build.lua", "environment.yml"},
    exclude = {},
  },
  {
    name = "Semeia SVG icon sources (`semeia/svg/`)",
    dir = "semeia/svg",
    files = {"*.svg"},
    exclude = {},
  },
}

local function manifest_dir(root, dir)
  if root == "." or root == "" then
    return dir
  end
  if dir == "." or dir == "" then
    return root
  end
  return root .. "/" .. dir
end

local function manifest_add_layout(groups, root, layout)
  for _, entry in ipairs(layout) do
    groups[#groups + 1] = {
      name = entry.name,
      description = entry.description or "",
      dir = manifest_dir(root, entry.dir),
      files = entry.files,
      exclude = entry.exclude,
      skipfiledescription = true,
      -- l3build would mark a file as delivered by looking for its name at the
      -- top of the trees that the last build left, not in their subfolders.
      flag = false,
    }
  end
end

function manifest_setup()
  local groups = {
    {
      subheading = "Repository manifest",
      description = [[
The following groups list the files included in the development repository of the package.
]],
    },
  }

  manifest_add_layout(groups, ".", manifest_code_layout)
  manifest_add_layout(groups, ".", manifest_doc_layout)
  manifest_add_layout(groups, ".", manifest_repo_only_layout)

  groups[#groups + 1] = {
    subheading = "TDS manifest",
    description = [[
The following groups list the files included in the TeX Directory Structure used to install
the package into a TeX distribution.
]],
  }

  -- Derive the shipped TDS layout from the repository tree rather than the
  -- generated build/distrib tree. This keeps `l3build manifest` accurate even
  -- from a clean checkout before `l3build ctan` has populated build outputs.
  manifest_add_layout(groups, ".", manifest_code_layout)
  manifest_add_layout(groups, ".", manifest_doc_layout)

  groups[#groups + 1] = {
    subheading = "CTAN manifest",
    description = [[
The following groups list the files included in the CTAN package.
]],
  }

  -- The CTAN archive preserves the same repository subtrees as the packaged
  -- source/doc payload, so the manifest can reuse the declared layout directly.
  manifest_add_layout(groups, ".", manifest_code_layout)
  manifest_add_layout(groups, ".", manifest_doc_layout)

  return groups
end

local stock_install_files = install_files

local function copyfiles_preserving_tree(file_globs, source, target_root)
  for _, file_glob in pairs(file_globs) do
    for _, p in ipairs(tree(source, file_glob)) do
      local relpath = string.gsub(p.src, "^%./", "")
      local relroot = dirname(relpath)
      local target = target_root
      if relroot ~= "." and relroot ~= "" then
        target = target .. "/" .. relroot
      end
      mkdir(target)
      cp(relpath, source, target)
    end
  end
end

local function run_release_latexmk(source, filename)
  local command = string.format(
    'TEXINPUTS="..//:" latexmk -pdf -interaction=nonstopmode -halt-on-error -file-line-error -recorder "%s"',
    filename
  )
  return run(source, command)
end

function typeset_demo_tasks()
  copyfiles_preserving_tree(sourcefiles, sourcefiledir, typesetdir)
  cp("doc/scholia-manual.tex", docfiledir, typesetdir)
  copyfiles_preserving_tree({"manual/*.tex", "manual/examples/*.tex"}, "doc", typesetdir)
  local errorlevel = run_release_latexmk(typesetdir, "scholia-manual.tex")
  if errorlevel ~= 0 then
    return errorlevel
  end
  cp("scholia-manual.pdf", typesetdir, "doc")
  return 0
end

local function typeset_regression_documents()
  for _, filename in ipairs(regression_test_files) do
    local errorlevel = run_release_latexmk("tests", filename)
    if errorlevel ~= 0 then
      return errorlevel
    end
  end
  return 0
end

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

-- semeia-icons registers each file of its icon set with \semeiaDeclareIcon.
-- The audit checks that each registered file is shipped under the name
-- semeia-icon-<name>.pdf, that each shipped icon is registered, that each icon
-- file named by a module of Scholia has a registered name, that no module
-- names a PNG icon, that no icon sets a colour, and that no icon declares a
-- page transparency group that its drawing does not use: pdfTeX warns when one
-- page includes several files with a page group.
local function audit_runtime_icons()
  local registry = "semeia/semeia-icons.sty"
  local registered_names = {}
  local registered_files = {}

  local problems = {}
  local function report(message)
    problems[#problems + 1] = message
  end

  -- Each declaration of the icon set stands alone on its line, and names its
  -- file by its name alone, which TeX finds in any installed layout.
  for line in read_file(registry):gmatch("[^\n]+") do
    local name, file = line:match("^\\semeiaDeclareIcon{([^}]*)}{([^}]*)}%s*$")
    if name then
      registered_names[name] = true
      registered_files["semeia/icons/" .. file] = true
      if file ~= "semeia-icon-" .. name .. ".pdf" then
        report("icon " .. name .. " is not registered as semeia-icon-" .. name .. ".pdf: " .. file)
      end
    end
  end

  for file in pairs(registered_files) do
    if not fileexists(file) then
      report("registered icon file missing: " .. file)
    else
      local texts = pdf_texts(file)
      if pdf_sets_color(texts) then
        report("icon sets a colour; run scripts/semeia-strip-colors on it: " .. file)
      end
      if pdf_has_page_group(texts) and not pdf_uses_transparency(texts) then
        report("icon declares a page transparency group that its drawing does not use: " .. file)
      end
    end
  end
  for _, p in ipairs(tree(sourcefiledir, "semeia/icons/*.pdf")) do
    local file = string.gsub(p.src, "^%./", "")
    if not registered_files[file] then
      report("shipped icon without a registered name: " .. file)
    end
  end

  for _, file_glob in ipairs(sourcefiles) do
    if file_glob:match("%.sty$") then
      for _, p in ipairs(tree(sourcefiledir, file_glob)) do
        local file = string.gsub(p.src, "^%./", "")
        if file ~= registry then
          local content = read_file(p.src)
          for stem in string.gmatch(content, "([%w%-]+)%.png") do
            report("runtime PNG icon reference in " .. file .. ": " .. stem .. ".png")
          end
          -- A file name follows a brace, an equals sign or a space; this
          -- leaves out macro names such as \scholia@icon@name.pdf.
          for stem in string.gmatch(content, "[{=%s]([%w%-]+)%.pdf") do
            if not registered_names[stem] then
              report("icon file without a registered name in " .. file .. ": " .. stem .. ".pdf")
            end
          end
        end
      end
    end
  end

  if #problems > 0 then
    table.sort(problems)
    print("Icon audit failed:")
    for _, message in ipairs(problems) do
      print("  " .. message)
    end
    return 1
  end
  return 0
end

-- A document without a look reads no icon. The recorder files of the plain
-- fixtures list every file that their compilation read, and each icon file
-- carries the prefix semeia-icon- in any folder from which TeX reads it.
local function audit_plain_recorders()
  local audited = 0
  for _, filename in ipairs(regression_test_files) do
    if string.find(filename, "-plain.tex", 1, true) then
      local path = "tests/" .. string.gsub(filename, "%.tex$", ".fls")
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
    print("The icon audit found no plain fixture.")
    return 1
  end
  return 0
end

local function write_semeia_smoke_doc(dir, filename)
  local file = assert(io.open(dir .. "/" .. filename, "w"))
  file:write([[\documentclass{article}
\usepackage{semeia-icons}
\usepackage{semeia-shapes}

\begin{document}
Icon \semeiaicon{goal}, badge \semeiabadge{goal}, arrow \semeiaarrow,
number \semeiacircled{3}.
\end{document}
]])
  file:close()
end

local function write_core_smoke_doc(dir, filename)
  local file = assert(io.open(dir .. "/" .. filename, "w"))
  file:write([[\documentclass{article}
\usepackage{scholia-core}
\scholiaDeclareRegistry{role}{required={color}}
\scholiaDeclareEntry{role}{warning}{color=red}

\begin{document}
Entry warning: \scholiaEntryProperty{role}{warning}{color}.
\end{document}
]])
  file:close()
end

local function write_blocks_smoke_doc(dir, filename)
  local file = assert(io.open(dir .. "/" .. filename, "w"))
  file:write([[\documentclass{article}
\usepackage{scholia-blocks,scholia-plain}

\begin{document}
\begin{tipbox}[title=Smoke]Body.\end{tipbox}
\tipmark
Inline \tiptag.
\end{document}
]])
  file:close()
end

local function write_sequence_smoke_doc(dir, filename)
  local file = assert(io.open(dir .. "/" .. filename, "w"))
  file:write([[\documentclass{article}
\usepackage{scholia-sequence}
\scholiaDeclareSequence{smoke}{}
\scholiaDeclareStage{smoke}{1}{title=First}
\scholiaDeclareStage{smoke}{2}{title=Second}
\scholiaDeclareLink{smoke}{1}{2}{}

\begin{document}
\scholiasequence[current=2]{smoke}
\end{document}
]])
  file:close()
end

local function write_classic_smoke_doc(dir, filename)
  local file = assert(io.open(dir .. "/" .. filename, "w"))
  file:write([[\documentclass{article}
\usepackage{scholia-blocks,scholia-plain,scholia-math,scholia-classic}
\usepackage{scholia-sequence}
\scholiaDeclareSequence{smoke}{}
\scholiaDeclareStage{smoke}{1}{title=First, engine/tikz={at={(0,0)}}}
\scholiaDeclareStage{smoke}{2}{title=Second, engine/tikz={at={(4,0)}}}
\scholiaDeclareLink{smoke}{1}{2}{}

\begin{document}
\scholiasequence[current=2]{smoke}
\scholiasequence[form=diagram, current=2]{smoke}
\begin{tipbox}[title=Smoke]Body.\end{tipbox}
\begin{tipbox}[skin=classic-attached, title=Smoke]Body.\end{tipbox}
\begin{tipbox}[skin=classic-card, title=Smoke]Body.\end{tipbox}
\begin{summarybox}[title=Smoke]Body.\end{summarybox}
\begin{examplebox}Body.\end{examplebox}
\begin{proofbox}[title=Smoke]Body.\end{proofbox}
\tipmark[title=Smoke]
\summarymark[title=Smoke]
\methodmark[skin=classic-run-in, title=Smoke]
\begin{methodbox}[skin=classic-run-in]Body.\end{methodbox}
Inline \tiptag{} and \tipbadge.
\end{document}
]])
  file:close()
end

local function write_paideia_smoke_doc(dir, filename)
  local file = assert(io.open(dir .. "/" .. filename, "w"))
  file:write([[\documentclass{article}
\usepackage{paideia}

\begin{document}
\paideiaresource[number=M3, title=Smoke]{method}
\paideiaresource[arrow]{knowledge}
\begin{typedpage}[type=summary, reference=smoke-1, chapter=Smoke, title=Summary]
The typed page loads the page style of the article adapter.
\end{typedpage}
\begin{incolumns}[rule]
\begin{exercisebox}[title=Smoke, kind=guided, level=2]Body.\end{exercisebox}
\begin{solutionbox}[number=1]Body.\end{solutionbox}
\end{incolumns}
\begin{competencies}\competencygroup{Smoke}\competency{Statement.}{Resources.}\end{competencies}
\begin{resourceindex}{method}\resource{M1}{Smoke}\end{resourceindex}
\end{document}
]])
  file:close()
end

-- Compile a smoke document against the installed tree in `passes` runs, then
-- fail on any warning line of the last log, so that the smoke documents keep
-- a zero warning baseline. A document with labels or a PDF outline needs two
-- passes before its log settles.
local function compile_smoke_doc(root, tds, filename, passes)
  local errorlevel = 0
  for _ = 1, passes do
    errorlevel = run(
      root,
      'TEXMFHOME="' .. abspath(tds) .. '" pdflatex -interaction=nonstopmode -halt-on-error -file-line-error -recorder "' .. filename .. '"'
    )
    if errorlevel ~= 0 then
      return errorlevel
    end
  end
  local log = root .. "/" .. string.gsub(filename, "%.tex$", ".log")
  local file = io.open(log, "r")
  if not file then
    print("Missing smoke log: " .. log)
    return 1
  end
  local warnings = 0
  for line in file:lines() do
    if string.find(line, "^LaTeX .-Warning: ") or string.find(line, "^Package %S+ Warning: ")
        or string.find(line, "^Class %S+ Warning: ") or string.find(line, "^pdfTeX warning") then
      warnings = warnings + 1
      print("Smoke warning in " .. filename .. ": " .. line)
    end
  end
  file:close()
  return warnings == 0 and 0 or 1
end

-- The documents of doc/manual/examples/ that compile alone; the other files of
-- that folder hold one declaration each.
local manual_example_documents = {"report", "worksheet", "slides"}

local function run_installed_smoke_check()
  local smoke_root = testdir .. "/installed-use"
  local smoke_tds = smoke_root .. "/tds"
  local errorlevel = cleandir(smoke_root)
  if errorlevel ~= 0 then
    return errorlevel
  end
  mkdir(smoke_root)

  errorlevel = stock_install_files(smoke_tds, false, false)
  if errorlevel ~= 0 then
    return errorlevel
  end

  -- The complete example documents of the manual load the packages by the
  -- lines that the manual prints, through the entry points scholia and paideia.
  for _, example in ipairs(manual_example_documents) do
    cp(example .. ".tex", "doc/manual/examples", smoke_root)
    errorlevel = compile_smoke_doc(smoke_root, smoke_tds, example .. ".tex", 2)
    if errorlevel ~= 0 then
      return errorlevel
    end
    local example_fls = smoke_root .. "/" .. example .. ".fls"
    for _, path in ipairs({
      "tds/tex/latex/scholia/scholia/scholia.sty",
      "tds/tex/latex/scholia/scholia/core/scholia-core.sty",
      "tds/tex/latex/scholia/scholia/blocks/scholia-blocks.sty",
      "tds/tex/latex/scholia/scholia/skins/scholia-plain.sty",
    }) do
      if not file_contains(example_fls, path) then
        print("The example " .. example .. " did not load " .. path .. " from the generated TDS tree.")
        return 1
      end
    end
  end

  -- semeia loads without Scholia, and finds its icons in its own folder.
  local semeia_file = "semeia-installed-smoke.tex"
  local semeia_fls = smoke_root .. "/semeia-installed-smoke.fls"
  write_semeia_smoke_doc(smoke_root, semeia_file)
  errorlevel = compile_smoke_doc(smoke_root, smoke_tds, semeia_file, 1)
  if errorlevel ~= 0 then
    return errorlevel
  end
  if not file_contains(semeia_fls, "tds/tex/latex/scholia/semeia-shapes.sty") then
    print("Installed smoke did not load semeia-shapes.sty from the generated TDS tree.")
    return 1
  end
  if file_contains(semeia_fls, "scholia.sty") then
    print("Installed smoke of semeia loaded Scholia.")
    return 1
  end
  if not file_contains(semeia_fls, "tds/tex/latex/scholia/semeia/icons/semeia-icon-goal.pdf") then
    print("Installed smoke of semeia did not load its icon from the generated TDS tree.")
    return 1
  end

  -- scholia-core loads by its bare name from its nested folder, without the
  -- entry point of Scholia.
  local core_file = "core-installed-smoke.tex"
  local core_fls = smoke_root .. "/core-installed-smoke.fls"
  write_core_smoke_doc(smoke_root, core_file)
  errorlevel = compile_smoke_doc(smoke_root, smoke_tds, core_file, 1)
  if errorlevel ~= 0 then
    return errorlevel
  end
  if not file_contains(core_fls, "tds/tex/latex/scholia/scholia/core/scholia-core.sty") then
    print("Installed smoke did not load scholia-core.sty from the generated TDS tree.")
    return 1
  end
  if file_contains(core_fls, "scholia.sty") then
    print("Installed smoke of scholia-core loaded the entry point of Scholia.")
    return 1
  end

  -- The block grammar, its plain skins and its string tables load by their
  -- bare names from their nested folders, without the entry point of Scholia.
  local blocks_file = "blocks-installed-smoke.tex"
  local blocks_fls = smoke_root .. "/blocks-installed-smoke.fls"
  write_blocks_smoke_doc(smoke_root, blocks_file)
  errorlevel = compile_smoke_doc(smoke_root, smoke_tds, blocks_file, 1)
  if errorlevel ~= 0 then
    return errorlevel
  end
  for _, path in ipairs({
    "tds/tex/latex/scholia/scholia/blocks/scholia-blocks.sty",
    "tds/tex/latex/scholia/scholia/blocks/scholia-blocks-roles.tex",
    "tds/tex/latex/scholia/scholia/skins/scholia-plain.sty",
    "tds/tex/latex/scholia/scholia/i18n/scholia-strings-en.tex",
  }) do
    if not file_contains(blocks_fls, path) then
      print("Installed smoke of the blocks did not load " .. path .. " from the generated TDS tree.")
      return 1
    end
  end
  if file_contains(blocks_fls, "scholia.sty") then
    print("Installed smoke of the blocks loaded the entry point of Scholia.")
    return 1
  end

  -- The sequences load by their bare name and input their plain skin from
  -- their nested folder, without the block grammar or the entry point.
  local sequence_file = "sequence-installed-smoke.tex"
  local sequence_fls = smoke_root .. "/sequence-installed-smoke.fls"
  write_sequence_smoke_doc(smoke_root, sequence_file)
  errorlevel = compile_smoke_doc(smoke_root, smoke_tds, sequence_file, 1)
  if errorlevel ~= 0 then
    return errorlevel
  end
  for _, path in ipairs({
    "tds/tex/latex/scholia/scholia/sequence/scholia-sequence.sty",
    "tds/tex/latex/scholia/scholia/sequence/scholia-sequence-plain.tex",
  }) do
    if not file_contains(sequence_fls, path) then
      print("Installed smoke of the sequences did not load " .. path .. " from the generated TDS tree.")
      return 1
    end
  end
  for _, fragment in ipairs({"scholia.sty", "scholia-blocks.sty"}) do
    if file_contains(sequence_fls, fragment) then
      print("Installed smoke of the sequences loaded " .. fragment .. ".")
      return 1
    end
  end

  -- The classic look and scholia-math load by their bare names, and the look
  -- inputs its colours and skins from its nested folder.
  local classic_file = "classic-installed-smoke.tex"
  local classic_fls = smoke_root .. "/classic-installed-smoke.fls"
  write_classic_smoke_doc(smoke_root, classic_file)
  errorlevel = compile_smoke_doc(smoke_root, smoke_tds, classic_file, 1)
  if errorlevel ~= 0 then
    return errorlevel
  end
  for _, path in ipairs({
    "tds/tex/latex/scholia/scholia-classic/scholia-classic.sty",
    "tds/tex/latex/scholia/scholia-classic/scholia-classic-colors.tex",
    "tds/tex/latex/scholia/scholia-classic/scholia-classic-color-values.tex",
    "tds/tex/latex/scholia/scholia-classic/scholia-classic-color-scholia.tex",
    "tds/tex/latex/scholia/scholia-classic/scholia-classic-color-paideia.tex",
    "tds/tex/latex/scholia/scholia-classic/scholia-classic-color-resources.tex",
    "tds/tex/latex/scholia/scholia-classic/scholia-classic-color-marks.tex",
    "tds/tex/latex/scholia/scholia-classic/skins/scholia-classic-titlebar.tex",
    "tds/tex/latex/scholia/scholia-classic/skins/scholia-classic-attached.tex",
    "tds/tex/latex/scholia/scholia-classic/skins/scholia-classic-mark.tex",
    "tds/tex/latex/scholia/scholia-classic/skins/scholia-classic-outlined.tex",
    "tds/tex/latex/scholia/scholia-classic/skins/scholia-classic-caption.tex",
    "tds/tex/latex/scholia/scholia-classic/skins/scholia-classic-card.tex",
    "tds/tex/latex/scholia/scholia-classic/skins/scholia-classic-tag.tex",
    "tds/tex/latex/scholia/scholia-classic/skins/scholia-classic-run-in.tex",
    "tds/tex/latex/scholia/scholia-classic/skins/scholia-classic-sequence-list.tex",
    "tds/tex/latex/scholia/scholia-classic/skins/scholia-classic-sequence-diagram.tex",
    "tds/tex/latex/scholia/scholia/math/scholia-math.sty",
    "tds/tex/latex/scholia/semeia/icons/semeia-icon-lightbulb.pdf",
  }) do
    if not file_contains(classic_fls, path) then
      print("Installed smoke of the classic look did not load " .. path .. " from the generated TDS tree.")
      return 1
    end
  end
  if file_contains(classic_fls, "scholia.sty") then
    print("Installed smoke of the classic look loaded the entry point of Scholia.")
    return 1
  end

  -- paideia loads by its bare name, with the entry point of scholia, its
  -- defaults, its string tables, its plain skins and its article adapter from
  -- their nested folders.
  local paideia_file = "paideia-installed-smoke.tex"
  local paideia_fls = smoke_root .. "/paideia-installed-smoke.fls"
  write_paideia_smoke_doc(smoke_root, paideia_file)
  errorlevel = compile_smoke_doc(smoke_root, smoke_tds, paideia_file, 1)
  if errorlevel ~= 0 then
    return errorlevel
  end
  for _, path in ipairs({
    "tds/tex/latex/scholia/scholia/scholia.sty",
    "tds/tex/latex/scholia/paideia/paideia.sty",
    "tds/tex/latex/scholia/paideia/paideia-resources.sty",
    "tds/tex/latex/scholia/paideia/paideia-pages.sty",
    "tds/tex/latex/scholia/paideia/paideia-exercises.sty",
    "tds/tex/latex/scholia/paideia/paideia-numbering.sty",
    "tds/tex/latex/scholia/paideia/paideia-grading.sty",
    "tds/tex/latex/scholia/paideia/paideia-competencies.sty",
    "tds/tex/latex/scholia/paideia/paideia-disclosure.sty",
    "tds/tex/latex/scholia/paideia/paideia-defaults.sty",
    "tds/tex/latex/scholia/paideia/adapters/paideia-article.sty",
    "tds/tex/latex/scholia/paideia/i18n/paideia-strings-en.tex",
    "tds/tex/latex/scholia/paideia/skins/paideia-plain.tex",
    "tds/tex/latex/scholia/paideia/skins/paideia-tables.tex",
  }) do
    if not file_contains(paideia_fls, path) then
      print("Installed smoke of paideia did not load " .. path .. " from the generated TDS tree.")
      return 1
    end
  end
  return 0
end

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

-- semeia rejects a file name as an icon name, and an unknown setup key. Its
-- icon files carry the prefix semeia-icon-, so a figure of a document that
-- shares the name of an icon is not replaced by that icon.
local function semeia_cases()
  return {
    name = "semeia-errors",
    head = "\\documentclass{article}\n\\usepackage{semeia-shapes}\n",
    texinputs = abspath(".") .. "/semeia//:",
    cases = {
      {
        file = "semeia-error-filename.tex",
        outcome = "error",
        body = [[\semeiaicon{goal.pdf}]],
        expected = "\\semeiaDeclareIcon",
      },
      {
        file = "semeia-error-key.tex",
        outcome = "error",
        body = [[\semeiasetup{icon/size=2em}]],
        expected = "/semeia/icon/size",
      },
      {
        file = "semeia-error-figure-name.tex",
        outcome = "error",
        body = [[\includegraphics{star}]],
        expected = "File `star' not found",
      },
    },
  }
end

-- scholia-core rejects each malformed declaration and each unknown name, and
-- loads the adapter of the loaded class or the fallback. tests/support holds
-- the test package coreprobe, which declares one adapter of each kind.
local core_registry = [[
\usepackage{scholia-core}
\scholiaDeclareRegistry{role}{required={color}, optional={counter}}
\scholiaDeclareEntry{role}{warning}{color=red}
]]

local function core_error(file, preamble, expected)
  return {file = file, outcome = "error", preamble = core_registry .. preamble, expected = expected}
end

-- The key scheme: the test package coretest has the setup command \coresetup
-- and the component box. A case without an error checks the warning on the
-- engines that received a group but have no registered skin.
local core_keys = [[
\scholiaDeclareSetup{\coresetup}{coretest}
\scholiaDeclareComponent{coretest}{box}{kind=plain}
]]

-- The names of constructs: a component note holds the name of an environment
-- and of a command. Each code reports the name that the core appends.
local core_names = [[
\scholiaDeclareComponent{coretest}{note}{name=memo, mark name=memomark}
\newcommand\memodefine[2]{\newenvironment{#2}{\typeout{BEGIN=#1}}{}}
\newcommand\memomarkdefine[1]{\newcommand#1{\typeout{MARK=\string#1}}}
\scholiaDeclareName{coretest}{note/name}{environment}{memo environment}{\memodefine{memo}}
\scholiaDeclareName{coretest}{note/mark name}{command}{memo mark}{\memomarkdefine}
]]

local function core_key_error(file, preamble, body, expected)
  return {
    file = file,
    outcome = "error",
    preamble = core_registry .. core_keys .. preamble,
    body = body,
    expected = expected,
  }
end

local function core_engine_warning(file, preamble, body, expected, absent)
  return {
    file = file,
    outcome = "success",
    preamble = core_registry .. core_keys .. preamble,
    body = body,
    expected = expected,
    absent = absent,
  }
end

local function core_adapter(class, expected, absent)
  return {
    file = "core-adapter-" .. class .. ".tex",
    class = class,
    outcome = "success",
    preamble = "\\usepackage{coreprobe}",
    expected = "CoreProbe adapter: " .. expected,
    absent = "CoreProbe adapter: " .. absent,
  }
end

local function core_cases()
  return {
    name = "core-checks",
    head = "\\documentclass{article}\n",
    texinputs = abspath(".") .. "/scholia//:" .. abspath(".") .. "/tests/support//:",
    cases = {
      core_error("core-unknown-registry.tex", [[\scholiaDeclareEntry{ghost}{a}{color=red}]],
        "The registry 'ghost' is not declared"),
      core_error("core-unknown-property.tex", [[\scholiaDeclareEntry{role}{a}{color=red, size=2}]],
        "declares no property 'size'"),
      core_error("core-missing-property.tex", [[\scholiaDeclareEntry{role}{a}{counter=x}]],
        "required property 'color'"),
      core_error("core-property-without-value.tex", [[\scholiaDeclareEntry{role}{a}{color}]],
        "registry 'role' needs a value"),
      core_error("core-property-repeated.tex", [[\scholiaDeclareEntry{role}{a}{color=red, color=blue}]],
        "property 'color' twice"),
      core_error("core-name-slash.tex", [[\scholiaDeclareEntry{role}{a/b}{color=red}]],
        "The entry name 'a/b' must be non-empty"),
      core_error("core-name-empty.tex", [[\scholiaDeclareEntry{role}{}{color=red}]],
        "The entry name '' must be non-empty"),
      core_error("core-registry-twice.tex", [[\scholiaDeclareRegistry{role}{required={icon}}]],
        "The registry 'role' is already declared"),
      core_error("core-property-twice.tex",
        [[\scholiaDeclareRegistry{other}{required={color}, optional={color}}]],
        "The property 'color' is listed twice"),
      core_error("core-registry-key.tex", [[\scholiaDeclareRegistry{other}{mandatory={color}}]],
        "The registry 'other' takes the keys required and"),
      core_error("core-reader-entry.tex", [[\edef\x{\scholiaEntryProperty{role}{ghost}{color}}]],
        "No entry 'ghost' in 'role'."),
      core_error("core-reader-property.tex", [[\edef\x{\scholiaEntryProperty{role}{warning}{size}}]],
        "No property 'size' in 'role'."),
      core_error("core-reader-registry.tex", [[\edef\x{\scholiaEntryProperty{ghost}{warning}{color}}]],
        "No registry 'ghost'."),
      core_error("core-map-registry.tex", [[\scholiaMapEntries{ghost}{\relax}]],
        "The registry 'ghost' is not declared"),
      core_error("core-adapter-outside.tex", [[\scholiaDeclareAdapter{article}{coreprobe-article}]],
        "\\scholiaDeclareAdapter must be used in the"),
      core_key_error("core-key-setup-component.tex", [[\coresetup{ghost/kind=x}]], nil,
        "The package 'coretest' declares no component"),
      core_key_error("core-key-instance-component.tex", "", [[\scholiaSetKeys{coretest}{ghost}{}]],
        "The package 'coretest' declares no component"),
      core_key_error("core-key-no-component.tex", [[\coresetup{kind=x}]], nil,
        "The key 'kind' of \\coresetup names no component"),
      core_key_error("core-key-component-alone.tex", [[\coresetup{box=x}]], nil,
        "The key 'box' of \\coresetup names a component"),
      core_key_error("core-key-setup-unknown.tex", [[\coresetup{box/size=2}]], nil,
        "takes no key 'size'."),
      core_key_error("core-key-instance-unknown.tex", "", [[\scholiaSetKeys{coretest}{box}{size=2}]],
        "takes no key 'size'."),
      core_key_error("core-key-path.tex", "", [[\scholiaSetKeys{coretest}{box}{kind/x=2}]],
        "takes no key 'kind/x'."),
      core_key_error("core-key-engine-depth.tex", "",
        [[\scholiaSetKeys{coretest}{box}{engine/a/b={x}}]],
        "The key 'engine/a/b' of the component 'box' must"),
      core_key_error("core-key-engine-name.tex", "", [[\scholiaSetKeys{coretest}{box}{engine={x}}]],
        "The key 'engine' of the component 'box' must"),
      core_key_error("core-key-choice.tex", "",
        [[\scholiaSetKeys{coretest}{box}{title align=middle}]],
        "The key 'title align' takes one of left, center,"),
      core_key_error("core-key-boolean.tex", [[\coresetup{box/breakable=yes}]], nil,
        "not 'yes'."),
      -- A declared key with the default true or false is boolean: alone it
      -- means true, and it takes no other value.
      {
        file = "core-key-declared-boolean.tex",
        outcome = "success",
        preamble = core_registry .. core_keys .. [[\scholiaDeclareComponent{coretest}{flag}{draft=false, size=2}]],
        body = [[{\scholiaSetKeys{coretest}{flag}{draft}\typeout{V1=\scholiaKeyValue{draft}}}]]
          .. [[{\scholiaSetKeys{coretest}{flag}{}\typeout{V2=\scholiaKeyValue{draft}}}]]
          .. [[{\scholiaSetKeys{coretest}{flag}{size}\typeout{V3=[\scholiaKeyValue{size}]}}]],
        expected = {"V1=true", "V2=false", "V3=[]"},
      },
      core_key_error("core-key-declared-boolean-value.tex",
        [[\scholiaDeclareComponent{coretest}{flag}{draft=false}]],
        [[\scholiaSetKeys{coretest}{flag}{draft=maybe}]],
        "The key 'draft' takes one of true, false"),
      -- A component of settings takes its declared keys, also one that bears the
      -- name of a portable key, and neither the portable keys nor an engine group.
      {
        file = "core-key-settings.tex",
        outcome = "success",
        preamble = core_registry .. core_keys .. [[\scholiaDeclareComponent*{coretest}{sizes}{length=2, width=3}]]
          .. [[\coresetup{sizes/width=4}]],
        body = [[{\scholiaSetKeys{coretest}{sizes}{}\typeout{V1=\scholiaKeyValue{length}\scholiaKeyValue{width}}}]],
        expected = "V1=24",
      },
      core_key_error("core-key-settings-portable.tex",
        [[\scholiaDeclareComponent*{coretest}{sizes}{length=2}\coresetup{sizes/color=red}]], nil,
        "takes no key 'color'."),
      core_key_error("core-key-settings-engine.tex",
        [[\scholiaDeclareComponent*{coretest}{sizes}{length=2}\coresetup{sizes/engine/tikz={draw}}]], nil,
        "takes no key 'engine/tikz'."),
      core_key_error("core-key-reserved.tex",
        [[\scholiaDeclareComponent{coretest}{note}{engine=x}]], nil,
        "'engine', which the core reserves."),
      core_key_error("core-key-twice.tex",
        [[\scholiaDeclareComponent{coretest}{note}{kind=a, kind=b}]], nil,
        "The component 'note' declares the key 'kind'"),
      core_key_error("core-component-twice.tex", [[\scholiaDeclareComponent{coretest}{box}{}]], nil,
        "The package 'coretest' already declares the"),
      core_key_error("core-setup-twice.tex", [[\scholiaDeclareSetup{\othersetup}{coretest}]], nil,
        "command \\coresetup."),
      core_key_error("core-key-reader.tex", [[\edef\x{\scholiaKeyValue{ghost}}]], nil,
        "No key 'ghost' here."),
      -- The reader of a setup value expands, follows the last setup, and reads a
      -- component from inside the instance of another one.
      {
        file = "core-key-setup-value.tex",
        outcome = "success",
        preamble = core_registry .. core_keys .. [[\scholiaDeclareComponent*{coretest}{sizes}{length=2}]],
        body = [[\edef\x{\scholiaSetupValue{coretest}{sizes}{length}}\typeout{V1=\x}]]
          .. [[\coresetup{sizes/length=5}{\scholiaSetKeys{coretest}{box}{}]]
          .. [[\typeout{V2=\scholiaSetupValue{coretest}{sizes}{length}}}]],
        expected = {"V1=2", "V2=5"},
      },
      -- TeX cuts the message of an expandable error at the width of an error line.
      core_key_error("core-key-setup-reader.tex", [[\edef\x{\scholiaSetupValue{coretest}{box}{ghost}}]], nil,
        "No setup key 'coretest/box/"),
      core_key_error("core-component-outside.tex", "", [[\scholiaDeclareComponent{coretest}{late}{}]],
        "Can be used only in preamble."),
      -- The core defines a declared name at the end of the preamble, after a
      -- setup may have renamed it. A taken name, an undeclared key, a wrong kind,
      -- a setup in the body and the key of one instance raise errors.
      {
        file = "core-name.tex",
        outcome = "success",
        preamble = core_registry .. core_keys .. core_names .. [[\coresetup{note/mark name=sketchmark}]],
        body = [[\begin{memo}\end{memo}\sketchmark\typeout{FREE=\ifdefined\memomark n\else y\fi}]],
        expected = {"BEGIN=memo", "MARK=\\sketchmark", "FREE=y"},
      },
      core_key_error("core-name-taken.tex", core_names .. [[\newenvironment{memo}{}{}]], nil,
        {"The name 'memo' of the memo environment is", "already taken. Rename it with the key",
          "note/name of the setup of 'coretest'."}),
      -- The end of an environment takes a name too, though not the name of a command.
      core_key_error("core-name-taken-end.tex", core_names .. [[\def\endmemo{}]], nil,
        "The name 'memo' of the memo environment is"),
      {
        file = "core-name-free-end.tex",
        outcome = "success",
        preamble = core_registry .. core_keys .. core_names .. [[\def\endmemomark{}]],
        body = [[\memomark]],
        expected = "MARK=\\memomark",
      },
      core_key_error("core-name-empty.tex", core_names .. [[\coresetup{note/name=}]], nil,
        {"The key note/name of the setup of 'coretest' is", "empty, but the memo environment needs a name."}),
      core_key_error("core-name-empty-command.tex", core_names .. [[\coresetup{note/mark name}]], nil,
        "The key note/mark name of the setup of"),
      core_key_error("core-name-key.tex",
        [[\scholiaDeclareName{coretest}{box/name}{environment}{box}{\relax}]], nil,
        "takes no key 'name'."),
      core_key_error("core-name-kind.tex",
        [[\scholiaDeclareName{coretest}{box/kind}{macro}{box}{\relax}]], nil,
        {"The name of the key box/kind is of kind", "environment or command, not 'macro'."}),
      core_key_error("core-name-late.tex", core_names, [[\coresetup{note/name=other}]],
        {"The key note/name belongs to the preamble: the", "name is defined at \\begin{document}."}),
      core_key_error("core-name-instance.tex", core_names,
        [[\scholiaSetKeys{coretest}{note}{name=other}]],
        {"The key 'name' does not apply to one instance.", "Set the key note/name of the setup of",
          "'coretest' in the preamble."}),
      core_engine_warning("core-engine-inactive.tex", "",
        [[\scholiaSetKeys{coretest}{box}{engine/ghost={x=1}}x]],
        "No skin is registered for the engines ghost,", nil),
      core_engine_warning("core-engine-noted.tex", "", [[\scholiaNoteEngineGroup{ghost}x]],
        "No skin is registered for the engines ghost,", nil),
      core_engine_warning("core-engine-none.tex", "", [[\scholiaSetKeys{coretest}{box}{kind=a}x]],
        "Output written on core-engine-none.pdf", "No skin is registered"),
      core_engine_warning("core-engine-active.tex",
        "\\ExplSyntaxOn\n\\__scholia_engine_activate:n { ghost }\n\\ExplSyntaxOff",
        [[\scholiaSetKeys{coretest}{box}{engine/ghost={x=1}}x]],
        "Output written on core-engine-active.pdf", "No skin is registered"),
      core_adapter("beamer", "beamer", "fallback"),
      core_adapter("report", "fallback", "article"),
      core_adapter("memoir", "fallback", "article"),
      core_adapter("scrartcl", "fallback", "article"),
    },
  }
end

-- The string lookup of scholia-core selects the table of the document
-- language. tests/support holds the test package stringprobe, whose English
-- and French tables live in files. A case without an error prints three
-- strings, or the information message of a fallback to English.
local string_show = [[\AtBeginDocument{\typeout{S=[\scholiaString{stringprobe}{hello}|]]
  .. [[\scholiaString{stringprobe}{question}]}}]]

local function string_case(file, preamble, expected, absent)
  return {
    file = file,
    outcome = "success",
    preamble = preamble .. "\n" .. string_show,
    expected = expected,
    absent = absent,
  }
end

local function string_error(file, preamble, body, expected)
  return {
    file = file,
    outcome = "error",
    preamble = "\\usepackage{stringprobe}\n" .. preamble,
    body = body,
    expected = expected,
  }
end

local function string_cases()
  return {
    name = "core-strings",
    head = "\\documentclass{article}\n",
    texinputs = abspath(".") .. "/scholia//:" .. abspath(".") .. "/tests/support//:",
    cases = {
      string_case("strings-default.tex", [[\usepackage{stringprobe}]], "S=[Hello|Why?]",
        "Package scholia-core Info"),
      string_case("strings-french.tex", [[\usepackage[french]{babel}\usepackage{stringprobe}]],
        "S=[Bonjour|Pourquoi ?]", "Package scholia-core Info"),
      string_case("strings-before-babel.tex",
        [[\usepackage{stringprobe}\usepackage[french]{babel}]], "S=[Bonjour|Pourquoi ?]"),
      string_case("strings-british.tex", [[\usepackage[british]{babel}\usepackage{stringprobe}]],
        "S=[Hello|Why?]", "Package scholia-core Info"),
      string_case("strings-region.tex", [[\usepackage[french-ca]{babel}\usepackage{stringprobe}]],
        "S=[Bonjour|Pourquoi ?]"),
      string_case("strings-key.tex",
        [[\usepackage[english]{babel}\usepackage{stringprobe}\scholiasetup{strings/language=french}]],
        "S=[Bonjour|Pourquoi ?]"),
      string_case("strings-override.tex",
        [[\usepackage[french]{babel}\usepackage{stringprobe}\stringprobesetup{strings/hello=Salut}]],
        "S=[Salut|Pourquoi ?]"),
      string_case("strings-unknown.tex", [[\usepackage[ngerman]{babel}\usepackage{stringprobe}]],
        "No strings for the language 'ngerman', so the"),
      string_case("strings-partial.tex",
        [[\usepackage[ngerman]{babel}\usepackage{stringprobe}\scholiaDeclareLanguage{de}{ngerman}]]
          .. [[\scholiaDeclareStrings{stringprobe}{de}{hello=Hallo}]],
        "The language 'de' lacks stringprobe/question,"),
      string_case("strings-partial-value.tex",
        [[\usepackage[ngerman]{babel}\usepackage{stringprobe}\scholiaDeclareLanguage{de}{ngerman}]]
          .. [[\scholiaDeclareStrings{stringprobe}{de}{hello=Hallo}]],
        "S=[Hallo|Why?]"),
      string_error("string-unknown-override.tex", [[\stringprobesetup{strings/ghost=x}]], nil,
        "The package 'stringprobe' declares no string"),
      string_error("string-language-key.tex", [[\stringprobesetup{strings/language=fr}]], nil,
        "The key strings/language belongs to"),
      string_error("string-without-value.tex", [[\stringprobesetup{strings/hello}]], nil,
        "The string 'hello' needs a value."),
      string_error("string-component-alone.tex", [[\stringprobesetup{strings=x}]], nil,
        "The key 'strings' of \\stringprobesetup names a"),
      string_error("string-early.tex", [[\edef\x{\scholiaString{stringprobe}{hello}}]], nil,
        "String 'hello' before document."),
      string_error("string-language-late.tex", "", [[\scholiasetup{strings/language=french}]],
        "The key strings/language belongs to the"),
      -- The test of a string finds the English text of the fallback, and no
      -- text for an undeclared string.
      {file = "string-test.tex", outcome = "success", preamble = "\\usepackage{stringprobe}\n",
        body = [[\typeout{IF=\scholiaIfStringTF{stringprobe}{hello}{y}{n}\scholiaIfStringTF{stringprobe}{ghost}{y}{n}}]],
        expected = "IF=yn"},
      string_error("string-reader.tex", "", [[\edef\x{\scholiaString{stringprobe}{ghost}}]],
        "No string 'ghost' in"),
      string_error("string-reserved-component.tex",
        [[\scholiaDeclareComponent{stringprobe}{strings}{}]], nil,
        "component 'strings', which the core reserves."),
      string_error("string-named-language.tex",
        [[\scholiaDeclareStrings{stringprobe}{en}{language=x}]], nil,
        "No package declares a string 'language'"),
      string_error("string-no-english.tex", [[\scholiaDeclareStringFiles{ghostpkg}{ghost-strings}]],
        nil, "The package 'ghostpkg' has no English strings;"),
    },
  }
end

-- The skin interface resolves the skin of each instance and hands it the
-- record. tests/support holds the test package skinprobe, the minimal test
-- skin of the contract gate: the forms probebox and probetag, the plain skin
-- probe-plain and the skins probe-frame, probe-card and probe-chip. Each skin
-- writes RECORD=[skin|form|role|label|title|engine|breakable] to the log, and
-- each block skin writes END=<skin> at its end.
local skin_body = [[
\begin{probeblock}{tip}body\end{probeblock}
\begin{probeblock}{idea}body\end{probeblock}
\begin{probeblock}[skin=probe-card, breakable, engine/tikz={x=1}]{tip}%
\begin{probeblock}{idea}inner\end{probeblock}after\end{probeblock}
\probetag{idea} \probetag[engine/tcolorbox={arc=0pt}]{tip}]]

local skin_alpha = [[\scholiaDeclareTheme{alpha}{form/probebox=probe-frame, role/idea=probe-card}]]
local skin_beta = [[\scholiaDeclareTheme{beta}{form/probebox=probe-card, form/probetag=probe-chip}]]

-- An instance whose feature draws a second form inside the first one.
local skin_inner = [[
\NewDocumentCommand{\outerprobe}{O{}}{{\scholiaSetKeys{skinprobe}{box}{#1}%
\scholiaSkinBegin{probebox}{}\scholiaSkinUse{probetag}{label=inner}\scholiaSkinEnd{probebox}}}]]

local function skin_case(file, preamble, expected, absent)
  return {
    file = file,
    outcome = "success",
    preamble = "\\usepackage{skinprobe}\n" .. preamble,
    body = skin_body,
    expected = expected,
    absent = absent,
  }
end

local function skin_error(file, preamble, body, expected)
  return {
    file = file,
    outcome = "error",
    preamble = "\\usepackage{skinprobe}\n" .. preamble,
    body = body,
    expected = expected,
  }
end

local function skin_cases()
  return {
    name = "core-skins",
    head = "\\documentclass{article}\n",
    texinputs = abspath(".") .. "/scholia//:" .. abspath(".") .. "/tests/support//:",
    cases = {
      skin_case("skin-key.tex", "", "RECORD=[probe-card|probebox|tip|Label tip|Ttip|x=1|true]",
        "No skin is registered"),
      skin_case("skin-plain.tex", "", "RECORD=[probe-plain|probetag|tip|tip|||]"),
      skin_case("skin-nested.tex", "", "END=card"),
      skin_case("skin-theme-form.tex", skin_alpha, "RECORD=[probe-frame|probebox|tip|"),
      skin_case("skin-theme-role.tex", skin_alpha, "RECORD=[probe-card|probebox|idea|"),
      skin_case("skin-role-without-form.tex", skin_alpha, "RECORD=[probe-plain|probetag|idea|"),
      -- A default skin of the setup that does not draw a form leaves that form
      -- to the theme, and the log names the pair; an unknown default skin
      -- still raises an error.
      skin_case("skin-default-without-form.tex", skin_beta .. [[\skinprobesetup{box/skin=probe-frame}]],
        {"RECORD=[probe-frame|probebox|tip|", "RECORD=[probe-chip|probetag|idea|",
          "The default skin 'probe-frame' does not"}),
      skin_error("skin-default-unknown.tex", [[\skinprobesetup{box/skin=ghost}]], [[\probetag{tip}]],
        "No skin 'ghost' is declared."),
      -- The instance draws the main form probebox, then the inner form probetag
      -- with the same keys. The skin of the instance does not implement the
      -- inner form, which takes the skin of the theme. The inner form takes the
      -- skin that implements it, and a skin that its own call gives must
      -- implement it. New keys open another instance, whose skin must
      -- implement its main form.
      {
        file = "skin-inner.tex",
        outcome = "success",
        preamble = "\\usepackage{skinprobe}\n" .. skin_beta .. skin_inner,
        body = [=[\outerprobe[skin=probe-frame]\outerprobe[skin=probe-plain]]=],
        expected = {"RECORD=[probe-frame|probebox|", "RECORD=[probe-chip|probetag|",
          "RECORD=[probe-plain|probetag|", "The skin 'probe-frame' of the instance"},
        absent = "Error",
      },
      skin_error("skin-inner-main.tex", skin_inner, [=[\outerprobe[skin=probe-chip]]=],
        "The skin 'probe-chip' does not implement the"),
      skin_error("skin-inner-call.tex", "",
        [[{\scholiaSetKeys{skinprobe}{box}{}\scholiaSkinUse{probetag}{}\scholiaSkinUse{probetag}{skin=probe-frame}}]],
        "The skin 'probe-frame' does not implement the"),
      skin_error("skin-inner-next.tex", "",
        [[\begin{probeblock}[skin=probe-frame]{tip}\probetag[skin=probe-frame]{tip}\end{probeblock}]],
        "The skin 'probe-frame' does not implement the"),
      skin_case("skin-next-theme.tex",
        skin_alpha .. skin_beta .. [[\scholiasetup{skins/theme={alpha, beta}}]],
        "RECORD=[probe-chip|probetag|idea|"),
      skin_case("skin-theme-order.tex",
        skin_alpha .. skin_beta .. [[\scholiasetup{skins/theme={beta, alpha}}]],
        "RECORD=[probe-card|probebox|tip|Label tip|Ttip||]", "probe-frame"),
      skin_case("skin-engine-group.tex", skin_beta, "RECORD=[probe-chip|probetag|tip|tip||arc=0pt|]"),
      -- A display form ends the paragraph in progress, so its code runs in vertical mode.
      {
        file = "skin-display.tex",
        outcome = "success",
        preamble = "\\usepackage{skinprobe}",
        body = "before \\probemark{idea} after",
        expected = {"MODE=v", "RECORD=[probe-plain|probemark|idea|idea|||]"},
        absent = "MODE=h",
      },
      -- A command form declared with box=false runs its code on the line in
      -- progress, outside a box; without the key, or with box=true, in a box.
      {
        file = "skin-unboxed.tex",
        outcome = "success",
        preamble = [[\usepackage{skinprobe}
\scholiaDeclareForm{probeline}{kind=command, box=false, plain=probe-plain}
\scholiaDeclareForm{probeinline}{kind=command, box=true, plain=probe-plain}
\scholiaDeclareSkinForm{probe-plain}{probeline}{code={\ifinner\typeout{LINE=y}\else\typeout{LINE=n}\fi}}
\scholiaDeclareSkinForm{probe-plain}{probeinline}{code={\ifinner\typeout{BOX=y}\else\typeout{BOX=n}\fi}}]],
        body = [[before \scholiaSkinUse{probeline}{} \scholiaSkinUse{probeinline}{} after]],
        expected = {"LINE=n", "BOX=y"},
        absent = "LINE=y",
      },
      skin_error("skin-form-box-kind.tex",
        [[\scholiaDeclareForm{f}{kind=display, box=false, plain=probe-plain}]], nil,
        "The key box of the form 'f' takes true or false,"),
      skin_error("skin-form-box-value.tex",
        [[\scholiaDeclareForm{f}{kind=command, box=no, plain=probe-plain}]], nil,
        "The key box of the form 'f' takes true or false,"),
      skin_error("skin-themes-without-order.tex", skin_alpha .. skin_beta, nil,
        "The document declares the themes alpha, beta;"),
      skin_error("skin-order-unknown.tex", skin_alpha .. [[\scholiasetup{skins/theme={alpha, ghost}}]],
        nil, "No theme 'ghost' is declared."),
      skin_error("skin-order-owner.tex", [[\skinprobesetup{skins/theme=alpha}]], nil,
        "The key skins/theme belongs to \\scholiasetup."),
      -- The core reads the order once, so a later setup of the key raises an error.
      skin_error("skin-order-late.tex", skin_alpha, [[\scholiasetup{skins/theme=alpha}]],
        {"The key skins/theme belongs to the preamble: the", "order of the themes is read at"}),
      skin_error("skin-skins-key.tex", [[\scholiasetup{skins/order=alpha}]], nil,
        "The key 'skins/order' is unknown;"),
      skin_error("skin-reserved-component.tex", [[\scholiaDeclareComponent{skinprobe}{skins}{}]], nil,
        "component 'skins', which the core reserves."),
      skin_error("skin-form-twice.tex",
        [[\scholiaDeclareForm{probebox}{kind=command, plain=probe-plain}]], nil,
        "The form 'probebox' is already declared."),
      skin_error("skin-form-key.tex", [[\scholiaDeclareForm{f}{kind=command, plain=probe-plain, size=2}]],
        nil, "The form 'f' takes the keys kind, fields, plain"),
      skin_error("skin-form-kind.tex", [[\scholiaDeclareForm{f}{kind=box, plain=probe-plain}]], nil,
        "The kind of the form 'f' is environment, command"),
      skin_error("skin-form-plain.tex", [[\scholiaDeclareForm{f}{kind=command}]], nil,
        "The form 'f' needs a plain skin:"),
      skin_error("skin-field-portable.tex",
        [[\scholiaDeclareForm{f}{kind=command, fields={color}, plain=probe-plain}]], nil,
        "The form 'f' cannot declare the field 'color',"),
      skin_error("skin-field-core.tex",
        [[\scholiaDeclareForm{f}{kind=command, fields={role}, plain=probe-plain}]], nil,
        "The form 'f' cannot declare the field 'role',"),
      skin_error("skin-twice.tex", [[\scholiaDeclareSkin{probe-card}{tikz}]], nil,
        "The skin 'probe-card' is already declared."),
      skin_error("skin-part-key.tex", [[\scholiaDeclareSkinForm{probe-card}{probetag}{draw={x}}]], nil,
        "begin, end and code, not 'draw'."),
      skin_error("skin-undeclared.tex", [[\scholiaDeclareSkinForm{ghost}{probetag}{code={x}}]], nil,
        "No skin 'ghost' is declared."),
      skin_error("skin-theme-twice.tex", [[\scholiaDeclareTheme{a}{}\scholiaDeclareTheme{a}{}]], nil,
        "The theme 'a' is already declared."),
      -- A theme extended after its declaration assigns the added skin; without
      -- the extension, the tag of the role idea takes the plain skin.
      skin_case("skin-theme-extend.tex",
        skin_alpha .. [[\scholiaExtendTheme{alpha}{form/probetag=probe-chip}]],
        "RECORD=[probe-chip|probetag|idea|"),
      skin_error("skin-theme-extend-unknown.tex", [[\scholiaExtendTheme{ghost}{form/probetag=probe-chip}]],
        nil, "No theme 'ghost' is declared."),
      skin_error("skin-theme-key.tex", [[\scholiaDeclareTheme{a}{probebox=probe-card}]], nil,
        "The theme 'a' takes keys form/<form> and"),
      skin_error("skin-plain-unknown.tex", [[\scholiaDeclareForm{f}{kind=command, plain=ghost}]], nil,
        "No skin 'ghost' is declared."),
      skin_error("skin-plain-without-form.tex",
        [[\scholiaDeclareForm{f}{kind=command, plain=probe-card}]], nil,
        "The skin 'probe-card' does not implement the"),
      skin_error("skin-parts.tex", [[\scholiaDeclareSkinForm{probe-chip}{probebox}{code={x}}]], nil,
        "The skin 'probe-chip' draws the environment form"),
      skin_error("skin-parts-display.tex", [[\scholiaDeclareSkinForm{probe-chip}{probemark}{begin={x}}]], nil,
        "The skin 'probe-chip' draws the display form"),
      skin_error("skin-part-form.tex", [[\scholiaDeclareSkinForm{probe-chip}{ghost}{code={x}}]], nil,
        "No form 'ghost' is declared."),
      skin_error("skin-theme-form-unknown.tex", [[\scholiaDeclareTheme{a}{form/ghost=probe-card}]], nil,
        "No form 'ghost' is declared."),
      skin_error("skin-theme-skin.tex", [[\scholiaDeclareTheme{a}{form/probebox=ghost}]], nil,
        "No skin 'ghost' is declared."),
      skin_error("skin-theme-skin-form.tex", [[\scholiaDeclareTheme{a}{form/probebox=probe-chip}]], nil,
        "The skin 'probe-chip' does not implement the"),
      skin_error("skin-theme-role-unknown.tex", [[\scholiaDeclareTheme{a}{role/idea=ghost}]], nil,
        "No skin 'ghost' is declared."),
      skin_error("skin-call-form.tex", "", [[\scholiaSkinUse{ghost}{}]], "No form 'ghost' is declared."),
      skin_error("skin-call-environment.tex", "", [[\scholiaSkinUse{probebox}{}]],
        "The form 'probebox' is of kind environment; call"),
      skin_error("skin-call-command.tex", "", [[\scholiaSkinBegin{probetag}{}]],
        "The form 'probetag' is of kind command; call"),
      skin_error("skin-call-display.tex", "", [[\scholiaSkinBegin{probemark}{}]],
        "The form 'probemark' is of kind display; call"),
      skin_error("skin-call-field.tex", "", [[\scholiaSkinUse{probetag}{size=2}]],
        "The form 'probetag' has no field 'size'."),
      skin_error("skin-call-bare.tex", "", [[\scholiaSkinUse{probetag}{label}]],
        "The field 'label' needs a value."),
      skin_error("skin-call-skin.tex", "", [[\begin{probeblock}[skin=ghost]{tip}x\end{probeblock}]],
        "No skin 'ghost' is declared."),
      skin_error("skin-call-skin-form.tex", "",
        [[\begin{probeblock}[skin=probe-chip]{tip}x\end{probeblock}]],
        "The skin 'probe-chip' does not implement the"),
      skin_error("skin-call-end.tex", "", [[\scholiaSkinEnd{probebox}]],
        "\\scholiaSkinEnd{probebox} closes no instance of"),
      skin_error("skin-reader.tex", "", [[\edef\x{\scholiaField{ghost}}]], "No field 'ghost' here."),
    },
  }
end

-- The block grammar with its plain skins. The search path holds neither semeia
-- nor the entry point of Scholia: a role names its icon, and loads nothing.
local blocks_load = [[\usepackage{scholia-blocks,scholia-plain}]]

local function blocks_case(file, preamble, body, text, expected)
  return {
    file = file,
    outcome = "success",
    preamble = (preamble or blocks_load),
    body = body,
    text = text,
    expected = expected,
    absent = "Warning:",
  }
end

local function blocks_error(file, preamble, body, expected)
  return {file = file, outcome = "error", preamble = preamble, body = body, expected = expected}
end

local function blocks_cases()
  return {
    name = "blocks",
    head = "\\documentclass{article}\n",
    texinputs = abspath(".") .. "/scholia//:",
    cases = {
      -- Each form prints its label, then its number, its provisional mark and
      -- its title; the mark stands in a paragraph of its own, and the badge
      -- omits the title.
      blocks_case("blocks-plain.tex", nil,
        [[\begin{tipbox}[title=First tip]Body of the tip.\end{tipbox}
\begin{warningbox}Untitled warning.\end{warningbox}
Before \tipmark[title=A mark] after. Inline \questiontag[title=why] and \remarktag.
\begin{tipbox}[provisional, number=7]Seven.\end{tipbox}
\begin{tipbox}[provisional, title=T]Eight.\end{tipbox}
\begin{tipbox}[title row=false]Bare.\end{tipbox}
Numbered \tiptag[number=3].
Badges: \tipbadge, \warningbadge[provisional, title=T] and \tipbadge[number=5].]],
        {"Tip (First tip). Body of the tip.", "Warning. Untitled warning.", "Before Tip (A mark) after.",
          "[Question (why)] and [Remark].", "Tip 7 Provisional", "Tip Provisional (T). Eight. Bare.",
          "Numbered [Tip 3].", "Badges: Tip, Warning Provisional and Tip 5."}),
      blocks_case("blocks-french.tex", [[\usepackage[T1]{fontenc}\usepackage[french]{babel}]] .. blocks_load,
        [[\begin{tipbox}x\end{tipbox}\questiontag]], {"Astuce. x", "[Question]"}),
      -- A role with a counter steps it at each instance, unless the call
      -- gives the number.
      blocks_case("blocks-counter.tex",
        blocks_load .. [[\newcounter{claimctr}\scholiaDeclareRole{scholia}{claim}{icon=pin, counter=claimctr}]]
          .. [[\scholiaDeclareStrings{scholia}{en}{claim=Claim}]],
        [[\begin{claimbox}a\end{claimbox}\begin{claimbox}[number=X]b\end{claimbox}
\begin{claimbox}c\end{claimbox}\claimtag]],
        {"Claim 1. a", "Claim X. b", "Claim 2. c", "[Claim 3]"}),
      -- A role declares further keys of its component and a command that
      -- prepares each instance; the fields that the command gives replace the
      -- empty extras, which the plain heading prints after the title.
      blocks_case("blocks-prepare.tex",
        blocks_load .. [[\newcommand\claimprepare{\scholiaBlockFields{extras={[\scholiaKeyValue{stance}]}}}]]
          .. [[\scholiaDeclareRole{scholia}{claim}{icon=pin, keys={stance=open}, prepare=\claimprepare}]]
          .. [[\scholiaDeclareStrings{scholia}{en}{claim=Claim}]],
        [=[\begin{claimbox}[title=T]a\end{claimbox}\begin{claimbox}[stance=firm]b\end{claimbox}
\claimtag[stance=weak]]=],
        {"Claim (T) [open]. a", "Claim [firm]. b", "[Claim [weak]]"}),
      blocks_case("blocks-rename.tex",
        blocks_load .. [[\scholiasetup{tip/block name=astuce, tip/tag name=astucetag, tip/badge name=astucebadge}]],
        [[\begin{astuce}r\end{astuce}\astucetag\astucebadge
\typeout{TIPBOX=\ifdefined\tipbox defined\else free\fi}]],
        {"Tip. r", "[Tip]Tip"}, "TIPBOX=free"),
      -- A consumer changes a body through its hooks, or redefines it once
      -- the document begins.
      blocks_case("blocks-hooks.tex",
        blocks_load .. [[\AddToHook{env/tipbox/begin}{\typeout{HOOK=begin}}]]
          .. [[\AtBeginDocument{\renewenvironment{remarkbox}{\typeout{RENEW=remark}}{}}]],
        [[\begin{tipbox}h\end{tipbox}\begin{remarkbox}z\end{remarkbox}]],
        nil, {"HOOK=begin", "RENEW=remark"}),
      blocks_case("blocks-verbatim.tex", nil,
        [[\begin{tipbox}[title=Code]\verb|a_b%c| and
\begin{verbatim}
x_{1} % y
\end{verbatim}
\end{tipbox}]],
        {"Tip (Code). a_b%c and", "x_{1} % y"}),
      blocks_error("blocks-renew-preamble.tex", blocks_load .. [[\renewenvironment{tipbox}{}{}]], nil,
        "Environment tipbox undefined"),
      blocks_error("blocks-name-before.tex", [[\newenvironment{tipbox}{}{}]] .. blocks_load, nil,
        "The name 'tipbox' of the block form of the"),
      blocks_error("blocks-name-after.tex", blocks_load .. [[\newcommand\tipmark{}]], nil,
        "The name 'tipmark' of the mark form of"),
      blocks_error("blocks-name-badge.tex", blocks_load .. [[\newcommand\tipbadge{}]], nil,
        "The name 'tipbadge' of the badge form of"),
      blocks_error("blocks-name-renamed.tex", blocks_load .. [[\scholiasetup{tip/tag name=center}]], nil,
        "The name 'center' of the tag form of"),
      -- A name belongs to the preamble and to the document: a setup in the body
      -- and the key of one instance raise errors.
      blocks_error("blocks-name-late.tex", blocks_load, [[\scholiasetup{tip/block name=astuce}]],
        {"The key tip/block name belongs to the preamble:", "the name is defined at \\begin{document}."}),
      blocks_error("blocks-name-instance.tex", blocks_load, [[\begin{tipbox}[block name=astuce]x\end{tipbox}]],
        {"The key 'block name' does not apply to one", "instance. Set the key tip/block name of the"}),
      blocks_error("blocks-role-key.tex", blocks_load .. [[\scholiaDeclareRole{scholia}{claim}{icon=pin, colour=red}]],
        nil, "The role 'claim' takes the keys icon,"),
      blocks_error("blocks-role-icon.tex", blocks_load .. [[\scholiaDeclareRole{scholia}{claim}{label=claim}]],
        nil, "The role 'claim' needs an icon"),
      blocks_error("blocks-role-label.tex", blocks_load .. [[\scholiaDeclareRole{scholia}{claim}{icon=pin}]],
        nil, "The role 'claim' has no English label."),
      blocks_error("blocks-role-exists.tex", blocks_load .. [[\scholiaDeclareRole{scholia}{tip}{icon=pin}]],
        nil, "The role 'tip' is already declared."),
      blocks_error("blocks-call-key.tex", blocks_load, [[\begin{tipbox}[colour=red]x\end{tipbox}]],
        "The component 'tip' of the package 'scholia'"),
    },
  }
end

-- The sequences with their plain skin. A probe skin of the engine tikz prints
-- the form, the current stage, the engine group and the state of each stage, so
-- that the order of the keys and the readers show in the text. The probe also
-- registers the engine of the groups of the shared stages and links, so that
-- the core does not warn about them.
local sequence_probe = [[\scholiaDeclareSkin{probe}{tikz}
\newcommand\probestate[1]{#1=\scholiaStageState{#1};}
\scholiaDeclareSkinForm{probe}{sequence list}{code={L:\scholiaField{current}:\scholiaField{engine}:%
\scholiaMapStages{\scholiaField{sequence}}{\probestate}}}
\scholiaDeclareSkinForm{probe}{sequence diagram}{code={D:\scholiaField{current}:\scholiaField{engine}:%
\scholiaMapStages{\scholiaField{sequence}}{\probestate}}}
]]
local sequence_load = [[\usepackage{scholia-sequence}
\scholiaDeclareSequence{talk}{form=diagram}
\scholiaDeclareStage{talk}{1}{title=Model, subtitle=Micro\\dynamics, engine/tikz={at=0}}
\scholiaDeclareStage{talk}{2}{title=Second}
\scholiaDeclareLink{talk}{1}{2}{engine/tikz={bend}}
]] .. sequence_probe

local function sequence_case(file, preamble, body, text, expected)
  return {
    file = file,
    outcome = "success",
    preamble = sequence_load .. (preamble or ""),
    body = body,
    text = text,
    expected = expected,
    absent = "Warning:",
  }
end

local function sequence_engine_warning(file, preamble, expected)
  return {file = file, outcome = "success", preamble = sequence_load .. preamble, body = "x",
    expected = expected}
end

local function sequence_error(file, preamble, body, expected)
  return {file = file, outcome = "error", preamble = sequence_load .. (preamble or ""), body = body,
    expected = expected}
end

local function sequence_cases()
  return {
    name = "sequence",
    head = "\\documentclass{article}\n",
    texinputs = abspath(".") .. "/scholia//:",
    cases = {
      -- The plain skin numbers the stages and sets a subtitle in parentheses,
      -- with its line break as a space; a stage declared again keeps its place.
      sequence_case("sequence-plain.tex",
        [[\scholiaDeclareStage{talk}{1}{title=Model again}]],
        [[\scholiasequence[current=2]{talk}
\scholiaDeclareSequence{course}{}\scholiaDeclareStage{course}{s}{title=Session}
\scholiasequence{course}]],
        {"1. Model again 2. Second", "1. Session"}),
      -- The setup, then the sequence, then the drawing set the keys, and the
      -- engine groups join in that order.
      sequence_case("sequence-keys.tex",
        [[\scholiasetup{sequence/form=list, sequence/skin=probe, sequence/engine/tikz={s}}
\scholiaDeclareSequence{deck}{form=diagram, engine/tikz={a}}
\scholiaDeclareStage{deck}{1}{title=One}\scholiaDeclareStage{deck}{2}{title=Two}]],
        [[\scholiasequence[current=1]{deck}
\scholiasequence[form=list, engine/tikz={b}]{deck}]],
        {"D:1:s,a:1=current;2=other;", "L::s,a,b:1=neutral;2=neutral;"}),
      -- The readers give each property, and an absent optional one is empty.
      sequence_case("sequence-readers.tex", nil,
        [[(\scholiaStageProperty{talk}{2}{number})(\scholiaStageProperty{talk}{1}{engine/tikz})%
(\scholiaStageProperty{talk}{2}{subtitle})(\scholiaLinkProperty{talk}{1}{to})%
(\scholiaLinkProperty{talk}{1}{engine/tikz})(\scholiaStageState{1})
\newcommand\link[1]{[#1:\scholiaLinkProperty{talk}{#1}{from}]}\scholiaMapLinks{talk}{\link}]],
        {"(2)(at=0)()(2)(bend)(neutral)", "[1:1]"}),
      -- The core warns about the engine of a group of a stage or of a link when
      -- no skin of that engine is registered.
      sequence_engine_warning("sequence-engine-stage.tex",
        [[\scholiaDeclareStage{talk}{3}{title=Third, engine/ghost={at=1}}]],
        "No skin is registered for the engines ghost,"),
      sequence_engine_warning("sequence-engine-link.tex",
        [[\scholiaDeclareLink{talk}{2}{1}{engine/ghost={bend}}]],
        "No skin is registered for the engines ghost,"),
      sequence_error("sequence-unknown.tex", nil, [[\scholiasequence{other}]],
        "No sequence 'other' is declared"),
      sequence_error("sequence-exists.tex", [[\scholiaDeclareSequence{talk}{}]], nil,
        "The sequence 'talk' is already declared."),
      sequence_error("sequence-slash.tex", [[\scholiaDeclareStage{talk}{a/b}{title=x}]], nil,
        "The name of a stage must be non-empty and"),
      sequence_error("sequence-stage-key.tex", [[\scholiaDeclareStage{talk}{3}{title=x, colour=red}]], nil,
        "The stage '3' takes the keys title,"),
      sequence_error("sequence-stage-title.tex", [[\scholiaDeclareStage{talk}{3}{subtitle=x}]], nil,
        "The stage '3' needs a title"),
      sequence_error("sequence-link-key.tex", [[\scholiaDeclareLink{talk}{1}{2}{bend=left}]], nil,
        "A link of the sequence 'talk' takes only"),
      sequence_error("sequence-form-declared.tex", [[\scholiaDeclareSequence{other}{form=table}]], nil,
        "The key form takes list or diagram, not"),
      sequence_error("sequence-form-drawn.tex", nil, [[\scholiasequence[form=table]{talk}]],
        "The key form takes list or diagram, not"),
      sequence_error("sequence-current.tex", nil, [[\scholiasequence[current=9]{talk}]],
        "The sequence 'talk' has no stage '9'."),
      sequence_error("sequence-link-end.tex", [[\scholiaDeclareLink{talk}{2}{7}{}]],
        [[\scholiasequence{talk}]], "The sequence 'talk' has no stage '7'."),
      sequence_error("sequence-reader-stage.tex", nil, [[\scholiaStageProperty{talk}{9}{title}]],
        "No stage '9'."),
      sequence_error("sequence-reader-property.tex", nil, [[\scholiaStageProperty{talk}{1}{colour}]],
        "No property 'colour'."),
    },
  }
end

-- The sequence skins of the classic look. The theme classic takes them in
-- either load order of scholia-classic and scholia-sequence; the plain skin
-- would print "1. Session", which no case may show. The diagram names each
-- node after its stage, so a path that names a stage node compiles.
local classic_blocks = "\\usepackage{scholia-blocks,scholia-plain}\n"
local classic_sequence = [[
\scholiaDeclareSequence{deck}{}
\scholiaDeclareStage{deck}{1}{title=Session, engine/tikz={at={(0,0)}}}
\scholiaDeclareStage{deck}{2}{title=Model, subtitle=Micro\\dynamics, color=red, engine/tikz={at={(4,-2)}}}
\scholiaDeclareLink{deck}{1}{2}{engine/tikz={path={|- (2.west) --}, dashed}}
]]
local classic_after = classic_blocks .. "\\usepackage{scholia-classic}\n\\usepackage{scholia-sequence}\n"
  .. classic_sequence

local function classic_sequence_case(file, preamble, body, text, expected)
  return {
    file = file,
    outcome = "success",
    preamble = preamble,
    body = body,
    text = text,
    absent_text = {"1. Session", "2. Model"},
    expected = expected,
    absent = "Warning:",
  }
end

local function classic_sequence_cases()
  return {
    name = "classic-sequence",
    head = "\\documentclass{article}\n",
    texinputs = abspath(".") .. "/scholia//:" .. abspath(".") .. "/scholia-classic//:"
      .. abspath(".") .. "/semeia//:",
    cases = {
      classic_sequence_case("classic-sequence-after.tex", classic_after,
        [[\scholiasequence[form=list, current=2]{deck}]], {"Session", "Model (Micro dynamics)"}),
      classic_sequence_case("classic-sequence-before.tex",
        classic_blocks .. "\\usepackage{scholia-sequence}\n\\usepackage{scholia-classic}\n" .. classic_sequence,
        [[\scholiasequence[form=list]{deck}]], "Session"),
      -- The diagram reads the setup keys of the look: a font key that writes to
      -- the log shows that each box takes the key stage font.
      classic_sequence_case("classic-sequence-diagram.tex",
        classic_after .. [[\scholiaclassicsetup{sequence/stage font={\typeout{STAGE-FONT}\scriptsize}}]],
        [[\scholiasequence[form=diagram, current=1]{deck}\scholiasequence[form=diagram]{deck}]],
        {"Session", "Model"}, "STAGE-FONT"),
      {
        file = "classic-sequence-setup-key.tex",
        outcome = "error",
        preamble = classic_after .. [[\scholiaclassicsetup{sequence/box width=3cm}]],
        expected = "The component 'sequence' of the package",
      },
      -- The setup of the look holds sizes: the colour is a key of the sequence.
      {
        file = "classic-sequence-setup-color.tex",
        outcome = "error",
        preamble = classic_after .. [[\scholiaclassicsetup{sequence/color=red}]],
        expected = "takes no key 'color'.",
      },
    },
  }
end

-- The resource types of paideia, with the plain skin of the form resource tag.
-- The search path holds neither semeia nor the entry point of Scholia: a type
-- names its icon, and loads nothing.
local resources_load = "\\usepackage{paideia}\n"

local function resources_case(file, preamble, body, text, absent_text)
  return {
    file = file,
    outcome = "success",
    preamble = resources_load .. (preamble or ""),
    body = body,
    text = text,
    absent_text = absent_text,
    absent = "Warning:",
  }
end

local function resources_error(file, preamble, body, expected)
  return {file = file, outcome = "error", preamble = preamble or resources_load, body = body,
    expected = expected}
end

local function resources_cases()
  return {
    name = "resources",
    head = "\\documentclass{article}\n",
    texinputs = abspath(".") .. "/scholia//:" .. abspath(".") .. "/paideia//:",
    cases = {
      -- The tag prints the label of the type, then the number, the title and
      -- the arrow that the keys give.
      resources_case("resources-plain.tex", nil,
        [[\paideiaresource{knowledge} \paideiaresource[number=M3, title=Draw a graph]{method}
\paideiaresource[arrow, number=2]{exercise}]],
        {"[Notions] [Method M3 (Draw a graph)]", "→ [Exercises 2]"}),
      -- The setup gives the default of a key, and an instance replaces it.
      resources_case("resources-setup.tex", [[\paideiasetup{resource/arrow=true}]],
        [[\paideiaresource{knowledge} \paideiaresource[arrow=false]{method}]],
        "→ [Notions] [Method]", "→ [Method]"),
      -- The setup replaces a label string, and the French table gives the
      -- labels in French.
      resources_case("resources-string.tex",
        [[\paideiasetup{strings/resource knowledge=Theory}]],
        [[\paideiaresource{knowledge}]], "[Theory]"),
      resources_case("resources-french.tex", [[\scholiasetup{strings/language=french}]],
        [[\paideiaresource{solution} \paideiaresource{diagnostic}]],
        "[Corrections] [Diagnostic individuel]"),
      -- A redeclared type takes its new label and keeps its place in the order
      -- of the types; a type of the document follows the eleven defaults.
      resources_case("resources-redeclare.tex",
        [[\scholiaDeclareStrings{paideia}{en}{resource guide=Study Guide, resource lab=Lab Sessions}
\paideiaDeclareResourceType{summary}{icon=clipboard-check, label=resource guide}
\paideiaDeclareResourceType{lab}{icon=cog}]],
        [[\paideiaresource{summary} \paideiaresource{lab}
\newcommand\type[1]{#1, }\scholiaMapEntries{resource type}{\type}]],
        {"[Study Guide] [Lab Sessions]",
          "knowledge, exercise, solution, selfcheck, method, assessment, summary, keypoint, research, "
            .. "presentation, diagnostic, lab,"}),
      -- The load key defaults=false omits the eleven types.
      resources_error("resources-no-defaults.tex", "\\usepackage[defaults=false]{paideia}\n",
        [[\paideiaresource{knowledge}]], "No resource type 'knowledge' is declared;"),
      resources_error("resources-unknown.tex", nil, [[\paideiaresource{lesson}]],
        "No resource type 'lesson' is declared;"),
      resources_error("resources-instance-key.tex", nil, [[\paideiaresource[points=2]{method}]],
        "The component 'resource' of the package"),
      resources_error("resources-type-key.tex",
        resources_load .. [[\paideiaDeclareResourceType{lab}{icon=cog, colour=red}]], nil,
        "The resource type 'lab' takes the keys icon and"),
      resources_error("resources-type-icon.tex",
        resources_load .. [[\paideiaDeclareResourceType{lab}{label=resource lab}]], nil,
        "The resource type 'lab' needs an icon:"),
      -- A type without an English label raises one error at \begin{document},
      -- also when the document never draws the type.
      resources_error("resources-type-label.tex",
        resources_load .. [[\paideiaDeclareResourceType{lab}{icon=cog}]], "Text.",
        {"The resource type 'lab' has no English label. Declare", "\\scholiaDeclareStrings{paideia}{en}{resource",
          "lab=<label>}."}),
    },
  }
end

-- The resource tag of the classic look. The theme classic takes the skin
-- classic-tag for the form in either load order of scholia-classic and
-- paideia; the plain skin would print brackets, which no case may show.
local function classic_resources_case(file, preamble)
  return {
    file = file,
    outcome = "success",
    preamble = preamble,
    body = [[\paideiaresource[number=M3, title=Draw a graph]{method}]],
    text = "Method M3 – Draw a graph",
    absent_text = "[",
    absent = "Warning:",
  }
end

local function classic_resources_cases()
  return {
    name = "classic-resources",
    head = "\\documentclass{article}\n",
    texinputs = abspath(".") .. "/scholia//:" .. abspath(".") .. "/scholia-classic//:"
      .. abspath(".") .. "/semeia//:" .. abspath(".") .. "/paideia//:",
    cases = {
      classic_resources_case("classic-resources-after.tex",
        classic_blocks .. "\\usepackage{scholia-classic}\n\\usepackage{paideia}\n"),
      classic_resources_case("classic-resources-before.tex",
        "\\usepackage{paideia}\n\\usepackage{scholia-classic}\n"),
    },
  }
end

-- The typed pages of paideia, with the plain skins and the page style of the
-- article adapter, which the core loads for the class article. The typed page
-- of the default body spans two pages, and a page of the document follows it.
local pages_body = [[\begin{typedpage}[type=knowledge, reference=ch1-n1, chapter=Functions,
    title=Limits]
First page.\newpage Second page.
\end{typedpage}
After the typed page.]]

local function pages_case(file, preamble, body, text, absent_text)
  return resources_case(file, preamble, body or pages_body, text, absent_text)
end

local function pages_cases()
  return {
    name = "pages",
    head = "\\documentclass{article}\n",
    texinputs = abspath(".") .. "/scholia//:" .. abspath(".") .. "/paideia//:",
    cases = {
      -- The banner prints the label of the type, the chapter and the title;
      -- the header prints the reference and the chapter, and the footer the
      -- metadata and the number of each page within the typed page. The page
      -- after the typed page takes the page style of the document again.
      pages_case("pages-plain.tex",
        [[\paideiasetup{typedpage/author=A. Teacher, typedpage/year=2026}]], nil,
        {"Ref.:", "ch1-n1", "Notions", "Functions", "Limits", "A. Teacher, 2026", "Page 1",
          "Page 2"},
        "Page 3"),
      -- headings=false omits the header and the footer.
      pages_case("pages-headings.tex", nil,
        [[\begin{typedpage}[type=knowledge, reference=ch1-n1, title=Limits, headings=false]
Body.
\end{typedpage}]],
        "Limits", {"Ref.:", "Page 1"}),
      -- The footer prints one value of the metadata without a comma.
      pages_case("pages-metadata.tex", [[\paideiasetup{typedpage/author=A. Teacher}]], nil,
        "A. Teacher", "A. Teacher,"),
      -- The French table gives the label and the words of the header.
      pages_case("pages-french.tex",
        "\\usepackage[T1]{fontenc}\n\\scholiasetup{strings/language=french}\n",
        [[\begin{typedpage}[type=summary, reference=ch1-s1, title=Bilan]
Corps.
\end{typedpage}]],
        {"Réf.:", "Sommaire", "Page 1"}),
      -- The document may set its own pages with fancyhdr, which the adapter
      -- does not load; a typed page keeps its header, and the pages of the
      -- document keep theirs.
      pages_case("pages-fancyhdr.tex",
        "\\usepackage{fancyhdr}\n\\pagestyle{fancy}\n\\fancyhead[L]{Own header}\n", nil,
        {"Own header", "Ref.: ch1-n1", "Page 2"}, "Page 3"),
      -- A header higher than \headheight raises a warning that names it.
      {file = "pages-height.tex", outcome = "success",
        preamble = resources_load .. "\\setlength{\\headheight}{5pt}\n",
        body = [[\begin{typedpage}[type=knowledge, reference=ch1-n1]a\end{typedpage}]],
        expected = "The header of the typed page is", absent = "fancyhdr.sty"},
      -- A taken name raises an error that names the renaming key, and the key
      -- gives a free name.
      resources_error("pages-taken.tex", resources_load .. [[\newenvironment{typedpage}{}{}]], nil,
        {"The name 'typedpage' of the typed page is", "already taken. Rename it with the key",
          "typedpage/name of the setup of 'paideia'."}),
      pages_case("pages-renamed.tex", [[\paideiasetup{typedpage/name=sheet}]],
        [[\begin{sheet}[type=summary, title=T]x\end{sheet}]], "Summary"),
      resources_error("pages-no-type.tex", nil,
        [[\begin{typedpage}[reference=ch1-n1] Body. \end{typedpage}]],
        "A typed page needs a resource type:"),
      resources_error("pages-unknown-type.tex", nil,
        [[\begin{typedpage}[type=lesson] Body. \end{typedpage}]],
        "No resource type 'lesson' is declared;"),
      resources_error("pages-key.tex", nil,
        [[\begin{typedpage}[type=knowledge, topic=Limits] Body. \end{typedpage}]],
        "The component 'typedpage' of the package"),
    },
  }
end

-- The typed pages of the classic look. In either load order of
-- scholia-classic and paideia, the package hook inputs the skin classic-page,
-- and a framed typed page compiles without a warning.
local function classic_pages_case(file, preamble)
  return {
    file = file,
    outcome = "success",
    preamble = preamble,
    body = [[\begin{typedpage}[type=knowledge, reference=ch1-n1, chapter=Functions,
    title=Limits, frame]
Body.
\end{typedpage}]],
    text = {"Notions", "Functions", "Limits"},
    expected = "scholia-classic-page.tex",
    absent = "Warning:",
  }
end

local function classic_pages_cases()
  return {
    name = "classic-pages",
    head = "\\documentclass{article}\n",
    texinputs = abspath(".") .. "/scholia//:" .. abspath(".") .. "/scholia-classic//:"
      .. abspath(".") .. "/semeia//:" .. abspath(".") .. "/paideia//:",
    cases = {
      classic_pages_case("classic-pages-after.tex",
        classic_blocks .. "\\usepackage{scholia-classic}\n\\usepackage{paideia}\n"),
      classic_pages_case("classic-pages-before.tex",
        "\\usepackage{paideia}\n\\usepackage{scholia-classic}\n"),
    },
  }
end

-- The entry point scholia draws a block without a look, and rejects an option,
-- because the packages read the language and the class from the document. The
-- packages scholia-math and scholia-classic each work alone.
local function entry_cases()
  return {
    name = "entry",
    head = "\\documentclass{article}\n",
    texinputs = abspath(".") .. "/scholia//:" .. abspath(".") .. "/scholia-classic//:"
      .. abspath(".") .. "/semeia//:" .. abspath(".") .. ":",
    cases = {
      {file = "entry-plain.tex", outcome = "success", preamble = "\\usepackage{scholia}\n",
        body = "\\begin{tipbox}[title=Units]Body.\\end{tipbox}", text = "Tip (Units). Body.",
        absent = {"Warning:", "tcolorbox.sty", "tikz.sty", "graphicx.sty"}},
      {file = "entry-option.tex", outcome = "error", preamble = "\\usepackage[french]{scholia}\n",
        expected = "Unknown option"},
      {file = "entry-math.tex", outcome = "success", preamble = "\\usepackage{scholia-math}\n",
        body = "\\begin{theorembox}[title=Units]Body.\\end{theorembox}", text = "Theorem (Units). Body.",
        absent = {"Warning:", "tcolorbox.sty", "tikz.sty", "graphicx.sty"}},
      {file = "entry-classic.tex", outcome = "success", preamble = "\\usepackage{scholia-classic}\n",
        body = "\\begin{tipbox}[title=Units]Body.\\end{tipbox}\\tipmark\\tiptag\\tipbadge", text = {"Units", "Body."},
        absent = "Warning:"},
    },
  }
end

-- The class exam defines \lhead, the environment solutionbox and, within its
-- own questions, \question. paideia loads, names its block of solutions with a
-- free name, and sets a typed page, its questions and its solutions beside
-- those of the class, in both looks. #name is the name of the block, and the
-- setup gives it when the document replaces the name of the adapter.
local function exam_case(file, look, name, setup)
  return {
    file = file,
    outcome = "success",
    preamble = "\\usepackage{paideia}\n" .. look .. (setup or "") .. "\\printanswers\n",
    body = [[\begin{typedpage}[type=assessment, reference=ch1-a1, chapter=Functions, title=Limits]
\begin{exercisebox}\question First item.\end{exercisebox}
\begin{]] .. name .. [[}The answer.\end{]] .. name .. [[}
\end{typedpage}
\begin{questions}\question[5] Second item.\begin{solutionbox}{2cm}The box of the class.\end{solutionbox}\end{questions}]],
    text = {"Ref.: ch1-a1", "Limits", "First item.", "The answer.", "Page 1", "(5 points) Second item.",
      "Solution: The box of the class."},
    absent = "Warning:",
    passes = 2,
  }
end

local function exam_cases()
  return {
    name = "exam",
    head = "\\documentclass{exam}\n",
    texinputs = abspath(".") .. "/scholia//:" .. abspath(".") .. "/scholia-classic//:"
      .. abspath(".") .. "/semeia//:" .. abspath(".") .. "/paideia//:" .. abspath(".") .. ":",
    cases = {
      exam_case("exam-plain.tex", "", "paideiasolutionbox"),
      exam_case("exam-classic.tex", "\\usepackage{scholia-classic}\n", "paideiasolutionbox"),
      exam_case("exam-renamed.tex", "", "answerbox", "\\paideiasetup{solution/block name=answerbox}\n"),
      -- The name of the class stays taken when the document asks for it.
      {file = "exam-name-taken.tex", outcome = "error", body = "x",
        preamble = "\\usepackage{paideia}\n\\paideiasetup{solution/block name=solutionbox}\n",
        expected = "solution/block name"},
    },
  }
end

-- The exercises of paideia, with the plain skins. The default body holds an
-- exercise of each kind, with and without a level, and two solutions, which
-- follow the numbering of the exercises unless the key number gives it.
local exercises_body = [=[\begin{exercisebox}[title=Limits, kind=guided]a\end{exercisebox}
\begin{exercisebox}[level=2]b\end{exercisebox}
\begin{exercisebox}[kind=modeling, level=0]c\end{exercisebox}
\begin{solutionbox}[title=Limits]d\end{solutionbox}
\begin{solutionbox}[number=1]e\end{solutionbox}
\exercisemark[level=1]]=]

local function exercises_case(file, preamble, body, text, absent_text)
  return resources_case(file, preamble, body or exercises_body, text, absent_text)
end

-- The blocks exercisebox and solutionbox leave the names of xsim free, in
-- either load order. xsim writes the properties of its exercises to the
-- auxiliary file and warns until a second pass reads them.
local function exercises_xsim(file, preamble)
  local case = {
    file = file,
    outcome = "success",
    preamble = preamble,
    body = [[\begin{exercisebox}a\end{exercisebox}\begin{solutionbox}b\end{solutionbox}]],
    text = {"Exercise 1. a", "Exercise 2. b"},
    absent = "Warning:",
    passes = 2,
  }
  return case
end

-- The plain heading breaks like the words of a paragraph, so a heading longer
-- than the line or than a column raises no overfull box.
local function exercises_long_heading()
  local case = exercises_case("exercises-long-heading.tex", nil, [=[
\begin{exercisebox}[title=An exercise with a title long enough to break the heading across two lines, level=3]a\end{exercisebox}
\begin{incolumns}\begin{exercisebox}[title=A heading much wider than the column that holds it]b\end{exercisebox}\end{incolumns}]=],
    {"Exercise 1 (An exercise with a title", "Exercise 2 (A heading much wider"})
  case.absent = {"Warning:", "Overfull"}
  return case
end

-- A document declares its own items on the item mechanism, as the steps of a
-- method with nested substeps numbered in capital roman numerals.
local exercises_items_declared = [[\newcounter{step}
\paideiaDeclareItem{step}{counter=step, marker=squared}
\newcounter{substep}
\paideiaDeclareItem{substep}{counter=substep, marker=parenthesized, parent=step, numbering=Roman}
]]

-- The field joined tells a skin that a nested item directly follows the opening
-- of its parent, also after a label, whose anchor and spaces leave the line
-- unchanged. The labels need a second pass.
local function exercises_joined()
  local case = exercises_case("exercises-items-joined.tex", [[\usepackage{hyperref}
\scholiaDeclareSkin{probe}{}
\scholiaDeclareSkinForm{probe}{item}{begin={\leavevmode(\scholiaField{joined})}, end={\par}}
\paideiasetup{question/skin=probe, subquestion/skin=probe}
]],
    [[\question\label{q} \subquestion\label{p} A.\subquestion B.\question Text.\subquestion C.]],
    "(false)(true)A.(false)B.(false)Text.(false)C.")
  case.passes = 2
  return case
end

local function exercises_cases()
  return {
    name = "exercises",
    head = "\\documentclass{article}\n",
    texinputs = abspath(".") .. "/scholia//:" .. abspath(".") .. "/paideia//:",
    cases = {
      -- The plain heading prints the label, the number, the title and one
      -- star per level; level 0 prints no star.
      exercises_case("exercises-plain.tex", nil, nil,
        {"Exercise 1 (Limits). a", "Exercise 2 ⋆⋆. b", "Exercise 3. c", "Exercise 4 (Limits). d",
          "Exercise 1. e", "Exercise 5 ⋆"}),
      -- The French table gives the label.
      exercises_case("exercises-french.tex",
        "\\usepackage[T1]{fontenc}\n\\scholiasetup{strings/language=french}\n",
        [[\begin{exercisebox}a\end{exercisebox}]], "Exercice 1. a"),
      -- A document declares a further kind with the command of the core.
      exercises_case("exercises-kind.tex", [[\scholiaDeclareEntry{exercise kind}{project}{icon=rocket}]],
        [[\begin{exercisebox}[kind=project]a\end{exercisebox}]], "Exercise 1. a"),
      -- The column layout sets its content in columns, under a name that the
      -- setup renames.
      exercises_case("exercises-columns.tex", [[\paideiasetup{columns/name=cols}]],
        [[\begin{cols}[columns=3, rule]\begin{exercisebox}a\end{exercisebox}\end{cols}]],
        "Exercise 1. a"),
      -- The approaches restart at each solution, also at a solution numbered
      -- by the key number, which leaves the counter of the exercises
      -- unchanged; the hint prints its label before its body.
      exercises_case("exercises-approach.tex", nil, [=[
\begin{solutionbox}\approachmark[title=A]\approachmark[title=B]\end{solutionbox}
\begin{solutionbox}[number=5]\approachmark[title=C]\end{solutionbox}
\begin{solutionbox}\approachmark[title=D]\end{solutionbox}
\begin{hintbox}h\end{hintbox}]=],
        {"Exercise 1. Approach 1 (A) Approach 2 (B)", "Exercise 5. Approach 1 (C)",
          "Exercise 2. Approach 1 (D)", "Hint. h"}),
      exercises_case("exercises-french-approach.tex",
        "\\usepackage[T1]{fontenc}\n\\scholiasetup{strings/language=french}\n",
        [[\approachmark\begin{hintbox}h\end{hintbox}]], {"Approche 1", "Indication. h"}),
      -- The questions restart at each exercise and each solution, and a
      -- question called bare within a block leaves the block its record, so
      -- the block closes. The subquestions are lettered; the approaches
      -- restart at each question and each subquestion; the key statement
      -- prints the statement before the answer. pdftotext reads the numbers
      -- of the first lines as a column, so the fragments start lower.
      exercises_case("exercises-items.tex", nil, [=[
\begin{question}First question.\end{question}
\begin{question}\begin{subquestion}First part.\end{subquestion}\begin{subquestion}Second part.\end{subquestion}\end{question}
\begin{exercisebox}\question Bare question. \question Next question.\end{exercisebox}
\begin{solutionbox}\question[statement=The statement.]The answer.\end{solutionbox}
\begin{solutionbox}\question\approachmark\approachmark\subquestion\approachmark\question\approachmark\end{solutionbox}]=],
        {"a. First part. b. Second part.", "Exercise 1. 1. Bare question. 2. Next question.",
          "Exercise 2. 1. The statement. The answer.",
          "Exercise 3. 1. Approach 1 Approach 2 a. Approach 1 2. Approach 1"}),
      exercises_case("exercises-declared-items.tex", exercises_items_declared,
        [[\begin{step}[title=Title]Step text.\begin{substep}Substep text.\end{substep}\end{step}]],
        "1. Title Step text. I. Substep text."),
      exercises_joined(),
      -- The setup renames an item whose name is taken.
      exercises_case("exercises-items-renamed.tex",
        "\\newcommand{\\question}{}\n\\paideiasetup{question/name=exquestion}\n",
        [[\begin{exquestion}Renamed question.\end{exquestion}]],
        "1. Renamed question."),
      -- The plain skins of grading: the grade box prints its label and its
      -- title, a line of the scale its label and its points, the points of a
      -- question close its line in brackets, and the rubric, here renamed,
      -- prints its header and its criteria. pdftotext reads the cells of a
      -- table column by column.
      exercises_case("grading.tex", "\\paideiasetup{rubric/name=grille}\n", [=[
\begin{gradebox}[title=Exercise 1]\gradeitem{Question 1}{2 points}\gradetotal{2 points}\end{gradebox}
\begin{exercisebox}\question Solve. \gradepoints{1,5 pt}\end{exercisebox}
\begin{grille}\criterion{1.a}{The definition is stated.}{1}\criterion{1.b}{The method is named.}{2}\end{grille}]=],
        {"Grading Scale (Exercise 1).", "Question 1 Total 2 points 2 points", "Solve.", "[1,5 pt]",
          "Success Criteria The definition is stated. The method is named."}),
      -- A title and a group row longer than the line wrap in every table. The text
      -- is set once, so that a counter in it steps once.
      {file = "table-wrap.tex", outcome = "success",
        preamble = "\\usepackage{paideia}\n\\newcounter{probe}\n",
        body = [[\begin{rubric}[title={\stepcounter{probe}Competencies of the chapter on functions, their images, their antecedents, their graphs and their equations}]\criterion{1}{a}{1}\end{rubric}
\begin{competencies}[title={\stepcounter{probe}Competencies of the chapter on functions, their images, their antecedents, their graphs and their equations}]
\competencygroup{\stepcounter{probe}Competencies of the chapter on functions, their images, their antecedents, their graphs and their equations}\competency{b}{c}\end{competencies}
\begin{resourceindex}[title={\stepcounter{probe}Competencies of the chapter on functions, their images, their antecedents, their graphs and their equations}]{method}\resource{M1}{a}\end{resourceindex}
\typeout{PROBE=\arabic{probe}.}]],
        expected = "PROBE=4.",
        absent = {"Warning:", "Overfull"}},
      -- No page breaks after a title, a header or a group row. The space above
      -- leaves room for the title and the header of the first table, for the title
      -- of the second one and of the index, and for the group row of the grid.
      {file = "table-foot.tex", outcome = "success",
        preamble = "\\usepackage{paideia}\n",
        body = [[\clearpage\setcounter{page}{1}\vspace*{\dimexpr\textheight-62pt\relax}x\par
\begin{rubric}[title={T\write16{ATITLE=\thepage.}}]\criterion{a\write16{AROW=\thepage.}}{b}{1}\end{rubric}
\clearpage\setcounter{page}{1}\vspace*{\dimexpr\textheight-50pt\relax}x\par
\begin{rubric}[title={T\write16{BTITLE=\thepage.}}]\criterion{a\write16{BROW=\thepage.}}{b}{1}\end{rubric}
\clearpage\setcounter{page}{1}\vspace*{\dimexpr\textheight-86pt\relax}x\par
\begin{competencies}\competency{a}{b}\competency{a}{b}\competencygroup{G\write16{CGROUP=\thepage.}}\competency{a\write16{CROW=\thepage.}}{b}\end{competencies}
\clearpage\setcounter{page}{1}\vspace*{\dimexpr\textheight-50pt\relax}x\par
\begin{resourceindex}[title={T\write16{DTITLE=\thepage.}}]{method}\resource{M1}{a\write16{DROW=\thepage.}}\end{resourceindex}]],
        expected = {"ATITLE=2.", "AROW=2.", "BTITLE=2.", "BROW=2.", "CGROUP=2.", "CROW=2.", "DTITLE=2.", "DROW=2."},
        absent = {"ATITLE=1.", "BTITLE=1.", "CGROUP=1.", "DTITLE=1.", "Warning:"}},
      -- The label column of a rubric widens to the word Question of its header in
      -- a column of half a page.
      {file = "table-narrow.tex", outcome = "success",
        preamble = "\\usepackage{paideia}\n",
        body = [[\begin{incolumns}\begin{rubric}\criterion{1}{a}{1}\criterion{2}{b}{1}\end{rubric}\end{incolumns}]],
        absent = {"Warning:", "Overfull"}},
      -- Every table breaks between its rows in two columns, in incolumns and in
      -- multicols. A float in the column of a table keeps its place.
      {file = "table-columns.tex", outcome = "success",
        preamble = "\\usepackage{paideia}\n\\usepackage{multicol}\\ExplSyntaxOn\\cs_new_eq:NN\\Repeat\\prg_replicate:nn\\ExplSyntaxOff\n\\AtBeginDocument{\\twocolumn}\n",
        body = [[x\begin{figure}[t]\rule{1cm}{5cm}\end{figure}y\par
\begin{rubric}[title=T]\criterion{a\write16{AFIRST=\thepage.}}{b}{1}\Repeat{98}{\criterion{a}{b}{1}}\criterion{a\write16{ALAST=\thepage.}}{b}{1}\end{rubric}
z\begin{figure}[t]\rule{1cm}{5cm}\end{figure}\Repeat{900}{word }
\onecolumn\setcounter{page}{1}
\begin{incolumns}\begin{competencies}\competencygroup{G\write16{BFIRST=\thepage.}}\Repeat{98}{\competency{a}{b}}\competency{a\write16{BLAST=\thepage.}}{b}\end{competencies}\end{incolumns}
\clearpage\setcounter{page}{1}
\begin{multicols}{2}\begin{resourceindex}{method}\resource{M}{a\write16{CFIRST=\thepage.}}\Repeat{98}{\resource{M}{a}}\resource{M}{a\write16{CLAST=\thepage.}}\end{resourceindex}\end{multicols}]],
        expected = {"AFIRST=1.", "ALAST=2.", "BFIRST=1.", "BLAST=2.", "CFIRST=1.", "CLAST=2."},
        absent = {"Warning:", "Overfull \\vbox"}},
      -- The French table gives the label of the grade box and the words of
      -- the tables.
      -- The plain skin of the competency grid prints its header, its group
      -- rows and its competencies after an empty square, and the setup renames
      -- the environment; the French table gives the words of its header.
      exercises_case("competencies.tex", "\\paideiasetup{competencies/name=skillgrid}\n", [=[
\begin{skillgrid}\competencygroup{1. Functions}\competency{Define a function.}{N1}\end{skillgrid}]=],
        {"Competency 1. Functions □ Define a function.", "Resources N1"}),
      exercises_case("competencies-french.tex",
        "\\usepackage[T1]{fontenc}\n\\scholiasetup{strings/language=french}\n",
        [[\begin{competencies}\competency{a}{b}\end{competencies}]],
        {"Compétence", "Ressources à consulter"}),
      -- The plain skin of the resource index prints the label of the type as
      -- its title, then the number and the title of each resource; the key
      -- title replaces the label, and the setup renames the environment.
      exercises_case("resource-index.tex", "\\paideiasetup{resource index/name=resources}\n", [=[
\begin{resources}{knowledge}\resource{N1}{Functions}\resource{N2}{Graphs}\end{resources}
\begin{resources}[title=Methods to know]{method}\resource{M1}{Images}\end{resources}]=],
        {"Notions N1 N2 Functions Graphs", "Methods to know M1 Images"}, "Method M1"),
      exercises_case("grading-french.tex",
        "\\usepackage[T1]{fontenc}\n\\scholiasetup{strings/language=french}\n",
        [[\begin{gradebox}\gradetotal{2 pts}\end{gradebox}\begin{rubric}\criterion{1.a}{a}{1}\end{rubric}]],
        {"Barème.", "Critères de réussite", "__/1"}),
      -- The disclosure prints a placeholder under the default policy blank,
      -- and the answer under the policy shown of the setup; an instance with
      -- policy=blank keeps its placeholder. pdftotext reads an underlined
      -- line as a gap.
      exercises_case("disclosure-blank.tex", nil, [[a \answer[width=2cm]{Paris} b \answer[placeholder=dots, count=2]{42} c \answer[placeholder=dots, count=2, policy=blank]{} d]],
        {"a b ...... c ...... d"}, "Paris"),
      exercises_case("disclosure-shown.tex", "\\paideiasetup{disclosure/policy=shown}\n", [[a \answer[width=2cm]{Paris} b \answer[placeholder=dots, count=2]{42} c \answer[placeholder=dots, count=2, policy=blank]{} d]],
        {"a Paris b 42 c . . . . . . d"}),
      -- A build that defines \ForceSolutions prints the answers over the
      -- default of the document, not over the key of an instance.
      {
        file = "disclosure-force.tex",
        outcome = "success",
        preamble = "\\def\\ForceSolutions{}\n" .. resources_load .. "\\paideiasetup{disclosure/policy=blank}\n",
        body = [[a \answer[width=2cm]{Paris} b \answer[placeholder=dots, count=2]{42} c \answer[placeholder=dots, count=2, policy=blank]{} d]],
        text = {"a Paris b 42 c . . . . . . d"},
        absent = "Warning:",
      },
      exercises_case("disclosure-renamed.tex",
        "\\newcommand{\\answer}{}\n\\paideiasetup{disclosure/name=reponse}\n",
        [[a \reponse[policy=shown]{Paris} b]], {"a Paris b"}),
      -- The line of a placeholder spans 3cm, 85.35826pt, unless the instance
      -- gives its width.
      exercises_case("disclosure-width.tex", nil,
        [[\setbox0\hbox{\answer{x}}W\the\wd0{} \setbox0\hbox{\answer[width=2cm]{x}}V\the\wd0]],
        {"W85.35826pt V56.9055pt"}),
      -- In a presentation, each policy prints as in an article. The class
      -- beamer defines the environment solution, which the block solutionbox
      -- leaves free. Beamer rewrites its outline file, hence the second pass.
      {
        file = "disclosure-beamer.tex",
        outcome = "success",
        class = "beamer",
        preamble = resources_load,
        body = [[\begin{frame}
a \answer[width=2cm]{Paris} b \answer[placeholder=dots, count=2]{42} c
\paideiasetup{disclosure/policy=shown}
e \answer[width=2cm]{Paris} f \answer[placeholder=dots, count=2]{42} g
\end{frame}]],
        text = {"b . . . . . . c e Paris f 42 g"},
        absent_text = "a Paris",
        absent = "Warning:",
        passes = 2,
      },
      resources_error("exercises-unknown-kind.tex", nil,
        [[\begin{exercisebox}[kind=easy]a\end{exercisebox}]], "No exercise kind 'easy' is declared;"),
      resources_error("exercises-level.tex", nil,
        [[\begin{exercisebox}[level=two]a\end{exercisebox}]],
        {"The key level of an exercise takes a whole number,", "not 'two'."}),
      -- The name check of the items, and the checks of an item declaration.
      resources_error("exercises-item-taken.tex", resources_load .. "\\newcommand{\\question}{}\n", nil,
        {"The name 'question' of the item 'question' is", "already taken. Rename it with the key",
          "question/name of the setup of 'paideia'."}),
      resources_error("exercises-item-exists.tex",
        resources_load .. "\\paideiaDeclareItem{question}{counter=paideia-question, marker=circled}\n",
        nil, "The item 'question' is already declared."),
      resources_error("exercises-item-key.tex",
        resources_load .. "\\newcounter{c}\\paideiaDeclareItem{x}{counter=c, marker=m, colour=red}\n",
        nil, {"The item 'x' takes the keys counter, marker, parent", "and numbering, not 'colour'."}),
      resources_error("exercises-item-marker.tex",
        resources_load .. "\\newcounter{c}\\paideiaDeclareItem{x}{counter=c}\n",
        nil, "The item 'x' needs a marker: write marker=<marker>."),
      resources_error("exercises-item-parent.tex",
        resources_load .. "\\newcounter{c}\\paideiaDeclareItem{x}{counter=c, marker=m, parent=y}\n",
        nil, "The parent 'y' of the item 'x' is not a declared"),
      resources_error("exercises-item-nested.tex",
        resources_load .. "\\newcounter{c}\\paideiaDeclareItem{x}{counter=c, marker=m, parent=subquestion}\n",
        nil, {"The item 'x' cannot nest in 'subquestion', which", "nests in another item."}),
      resources_error("exercises-item-numbering.tex",
        resources_load .. "\\newcounter{c}\\paideiaDeclareItem{x}{counter=c, marker=m, numbering=greek}\n",
        nil, {"The key numbering of the item 'x' takes arabic, alph,", "Alph, roman or Roman, not 'greek'."}),
      resources_error("exercises-columns-taken.tex",
        resources_load .. [[\newenvironment{incolumns}{}{}]], nil,
        {"The name 'incolumns' of the column layout is", "already taken. Rename it with the key",
          "columns/name of the setup of 'paideia'."}),
      resources_error("disclosure-name-taken.tex", resources_load .. "\\newcommand{\\answer}{}\n", nil,
        {"The name 'answer' of the disclosure command is", "already taken. Rename it with the key", "disclosure/name of the setup of 'paideia'."}),
      resources_error("disclosure-policy.tex", nil, [[\answer[policy=hidden]{x}]],
        {"The key policy of the disclosure takes blank or", "shown, not 'hidden'."}),
      resources_error("disclosure-placeholder.tex", nil, [[\answer[placeholder=box]{x}]],
        {"The key placeholder of the disclosure takes line or", "dots, not 'box'."}),
      resources_error("grading-rubric-taken.tex",
        resources_load .. [[\newenvironment{rubric}{}{}]], nil,
        {"The name 'rubric' of the rubric is already", "taken. Rename it with the key rubric/name of",
          "the setup of 'paideia'."}),
      resources_error("grading-points-taken.tex", resources_load .. "\\newcommand{\\gradepoints}{}\n", nil,
        {"The name 'gradepoints' of the points command is", "points/name of the setup of 'paideia'."}),
      resources_error("grading-item-taken.tex", resources_load .. "\\newcommand{\\gradeitem}{}\n", nil,
        {"The name 'gradeitem' of the line of the scale is", "scale/item name of the setup of 'paideia'."}),
      resources_error("grading-total-taken.tex", resources_load .. "\\newcommand{\\gradetotal}{}\n", nil,
        {"The name 'gradetotal' of the total of the scale", "scale/total name of the setup of 'paideia'."}),
      resources_error("grading-rubric-late.tex", nil, [[\paideiasetup{rubric/name=grille}]],
        {"The key rubric/name belongs to the preamble: the", "name is defined at \\begin{document}."}),
      resources_error("exercises-item-late.tex", nil, [[\paideiasetup{question/name=exquestion}]],
        "The key question/name belongs to the preamble:"),
      exercises_case("grading-renamed.tex",
        "\\paideiasetup{points/name=worth, scale/item name=scaleline, scale/total name=scaletotal}\n",
        [[\begin{gradebox}\scaleline{Method}{2}\scaletotal{7}\end{gradebox}Solve. \worth{1 pt}]],
        {"Method", "7", "[1 pt]"}),
      resources_error("competencies-taken.tex",
        resources_load .. [[\newenvironment{competencies}{}{}]], nil,
        {"The name 'competencies' of the competency grid", "is already taken. Rename it with the key", "competencies/name of the setup of 'paideia'."}),
      resources_error("resource-index-taken.tex",
        resources_load .. [[\newenvironment{resourceindex}{}{}]], nil,
        {"The name 'resourceindex' of the resource index", "is already taken. Rename it with the key", "resource index/name of the setup of 'paideia'."}),
      resources_error("resource-index-unknown.tex", nil,
        [[\begin{resourceindex}{lesson}\resource{L1}{x}\end{resourceindex}]],
        "No resource type 'lesson' is declared;"),
      -- A taken block name raises an error that names the renaming key, and
      -- the key block name gives a free name.
      resources_error("exercises-block-taken.tex", resources_load .. "\\newenvironment{exercisebox}{}{}\n", nil,
        {"The name 'exercisebox' of the block form of the", "role 'exercise' is already taken. Rename it",
          "with the key exercise/block name of the setup"}),
      exercises_case("exercises-renamed.tex",
        "\\paideiasetup{exercise/block name=task, solution/block name=answers}\n",
        [[\begin{task}a\end{task}\begin{answers}b\end{answers}]], {"Exercise 1. a", "Exercise 2. b"}),
      exercises_xsim("exercises-xsim-before.tex", "\\usepackage{xsim}\n" .. resources_load),
      exercises_xsim("exercises-xsim-after.tex", resources_load .. "\\usepackage{xsim}\n"),
      exercises_long_heading(),
    },
  }
end

-- The exercises of the classic look. In either load order of scholia-classic
-- and paideia, the package hook inputs the skins classic-exercise and
-- classic-columns and assigns classic-run-in to the approach and the hint,
-- and an exercise in columns compiles without a warning.
local function classic_exercises_case(file, preamble)
  return {
    file = file,
    outcome = "success",
    preamble = preamble,
    body = [[\begin{incolumns}[rule]
\begin{exercisebox}[title=Limits, kind=guided, level=2]a\end{exercisebox}
\begin{solutionbox}[number=1]b\end{solutionbox}
\end{incolumns}
\begin{solutionbox}\approachmark[title=Ratio]\end{solutionbox}
\begin{hintbox}h\end{hintbox}
\begin{solutionbox}\question[statement=The statement.]The answer.
\begin{question}\begin{subquestion}First part.\end{subquestion}\end{question}\end{solutionbox}
\begin{gradebox}\gradeitem{Method}{2}\end{gradebox}
Solve. \gradepoints{1 pt}
\begin{rubric}\criterion{1.a}{c}{1}\end{rubric}]],
    -- pdftotext reads the stars of the boxed title after the body, and the
    -- circle of a marker after the text of its line. The theme assigns
    -- classic-run-in to the approach and the hint: the mark sets the title
    -- after the frame, without the parentheses of the plain skin. The theme
    -- assigns classic-numbering to the items, which print the number without
    -- the full stop of the plain skin. The theme assigns classic-grading to
    -- the role grade and the points, whose heading leads with the label, and
    -- classic-tables to the tables. pdftotext reads the column of the points
    -- of the rubric after its other columns.
    text = {"Exercise 1 – Limits", "⋆⋆", "Exercise 1 b", "Approach 1 Ratio", "Hint. h",
      "1 The statement.", "The answer. 2", "a First part.", "Grading Scale Method 2",
      "Solve. [1 pt]", "Question Success Criteria 1.a c"},
    expected = {"scholia-classic-exercises.tex", "scholia-classic-columns.tex",
      "scholia-classic-run-in.tex", "scholia-classic-numbering.tex",
      "scholia-classic-grading.tex", "scholia-classic-tables.tex",
      "scholia-classic-disclosure.tex"},
    absent = "Warning:",
  }
end

local function classic_exercises_cases()
  return {
    name = "classic-exercises",
    head = "\\documentclass{article}\n",
    texinputs = abspath(".") .. "/scholia//:" .. abspath(".") .. "/scholia-classic//:"
      .. abspath(".") .. "/semeia//:" .. abspath(".") .. "/paideia//:",
    cases = {
      classic_exercises_case("classic-exercises-after.tex",
        classic_blocks .. "\\usepackage{scholia-classic}\n\\usepackage{paideia}\n"),
      classic_exercises_case("classic-exercises-before.tex",
        "\\usepackage{paideia}\n\\usepackage{scholia-classic}\n"),
      -- The fixtures set a sans-serif document font, so this document keeps the
      -- serif default, and the log shows the family in which each heading of
      -- the look sets its title.
      {file = "classic-heading-family.tex", outcome = "success",
        preamble = "\\usepackage{paideia}\n\\usepackage{scholia-sequence}\n\\usepackage{scholia-classic}\n"
          .. "\\NewDocumentCommand\\family{m}{\\typeout{#1-\\csname f@family\\endcsname}#1}\n"
          .. "\\scholiaDeclareSequence{deck}{form=list}\\scholiaDeclareStage{deck}{1}{title=\\family{stage}}\n",
        body = [[\family{body}
\begin{tipbox}[title=\family{titlebar}]a\end{tipbox}
\begin{tipbox}[skin=classic-attached, title=\family{attached}]a\end{tipbox}
\begin{tipbox}[skin=classic-card, title=\family{card}]a\end{tipbox}
\tipmark[title=\family{mark}]
\begin{gradebox}[title=\family{grade}]a\end{gradebox}
\begin{resourceindex}[title=\family{index}]{method}\resource{M1}{a}\end{resourceindex}
\scholiasequence{deck}
\begin{typedpage}[type=knowledge, title=\family{page}]a\end{typedpage}]],
        expected = {"body-cmr", "titlebar-cmss", "attached-cmss", "card-cmss", "mark-cmss", "grade-cmss",
          "index-cmss", "stage-cmss", "page-cmss"},
        absent = "Warning:"},
      -- The stars of the level form an inner form of the exercise: under a skin
      -- that does not draw them, each form of the role takes the stars of the theme.
      {file = "classic-inner-level.tex", outcome = "success",
        preamble = "\\usepackage{paideia}\n\\usepackage{scholia-classic}\n",
        body = [=[\begin{exercisebox}[skin=classic-outlined, level=2]Body.\end{exercisebox}
\exercisemark[skin=classic-run-in, level=3]
\exercisetag[skin=classic-tag, level=1]]=],
        text = {"⋆⋆", "⋆⋆⋆"}, expected = "inner form 'exercise level'", absent = "Warning:"},
      -- The key title align places the line of the run-in mark, which the skin
      -- leaves justified without the key. The title writes the skips in force.
      {file = "classic-run-in-align.tex", outcome = "success",
        preamble = "\\usepackage{paideia}\n\\usepackage{scholia-classic}\n"
          .. "\\newcommand\\skips[1]{\\typeout{#1=\\the\\leftskip/\\the\\rightskip}Title}\n",
        body = [[\methodmark[skin=classic-run-in, title=\skips{none}]
\methodmark[skin=classic-run-in, title align=left, title=\skips{left}]
\methodmark[skin=classic-run-in, title align=center, title=\skips{center}]
\approachmark[title align=right, title=\skips{right}]
\methodmark[skin=classic-run-in, title=\skips{after}] ]],
        expected = {"none=0.0pt/0.0pt", "left=0.0pt/0.0pt plus 1.0fil",
          "center=0.0pt plus 1.0fil/0.0pt plus 1.0fil", "right=0.0pt plus 1.0fil/0.0pt", "after=0.0pt/0.0pt"},
        absent = "Warning:"},
      -- The rubric and the competency grid print their title, also one that the
      -- setup gives, and a title longer than the line wraps.
      {file = "classic-table-titles.tex", outcome = "success",
        preamble = "\\usepackage{paideia}\n\\usepackage{scholia-classic}\n"
          .. "\\paideiasetup{rubric/title=Marking}\n",
        body = [[\begin{rubric}\criterion{1}{a}{1}\end{rubric}
\begin{competencies}[title={Competencies of the chapter on functions, their images, their antecedents, their graphs and their equations}]
\competency{b}{c}\end{competencies}]],
        text = {"Marking", "Competencies of the chapter on functions", "their equations"},
        absent = {"Warning:", "Overfull"}},
      -- The title of an index and a group row wrap too. The text is set once, so
      -- that a counter in it steps once.
      {file = "classic-table-wrap.tex", outcome = "success",
        preamble = "\\usepackage{paideia}\n\\usepackage{scholia-classic}\n\\newcounter{probe}\n",
        body = [[\begin{resourceindex}[title={\stepcounter{probe}Competencies of the chapter on functions, their images, their antecedents, their graphs and their equations}]{method}\resource{M1}{a}\end{resourceindex}
\begin{competencies}\competencygroup{\stepcounter{probe}Competencies of the chapter on functions, their images, their antecedents, their graphs and their equations}\competency{b}{c}\end{competencies}
\typeout{PROBE=\arabic{probe}.}]],
        expected = "PROBE=2.",
        absent = {"Warning:", "Overfull"}},
      -- No page breaks between the title of a grid and its first row. The space
      -- above leaves room for the title and the header row only.
      {file = "classic-table-foot.tex", outcome = "success",
        preamble = "\\usepackage{paideia}\n\\usepackage{scholia-classic}\n",
        body = [[\vspace*{\dimexpr\textheight-62pt\relax}x\par
\begin{competencies}[title={T\write16{TITLE=\thepage.}}]\competencygroup{G\write16{ROW=\thepage.}}\competency{a}{b}\end{competencies}]],
        expected = {"TITLE=2.", "ROW=2."},
        absent = "TITLE=1."},
      -- No page breaks after a group row of a grid, nor after the title of an
      -- index. The space above leaves room for that row and for that title.
      {file = "classic-group-foot.tex", outcome = "success",
        preamble = "\\usepackage{paideia}\n\\usepackage{scholia-classic}\n",
        body = [[\clearpage\setcounter{page}{1}\vspace*{\dimexpr\textheight-90pt\relax}x\par
\begin{competencies}\competency{a}{b}\competency{a}{b}\competencygroup{G\write16{EGROUP=\thepage.}}\competency{a\write16{EROW=\thepage.}}{b}\end{competencies}
\clearpage\setcounter{page}{1}\vspace*{\dimexpr\textheight-62pt\relax}x\par
\begin{resourceindex}[title={T\write16{FTITLE=\thepage.}}]{method}\resource{M1}{a\write16{FROW=\thepage.}}\end{resourceindex}]],
        expected = {"EGROUP=2.", "EROW=2.", "FTITLE=2.", "FROW=2."},
        absent = {"EGROUP=1.", "FTITLE=1.", "Warning:"}},
      -- The look widens the label column as the plain skin does.
      {file = "classic-table-narrow.tex", outcome = "success",
        preamble = "\\usepackage{paideia}\n\\usepackage{scholia-classic}\n",
        body = [[\begin{incolumns}\begin{rubric}\criterion{1}{a}{1}\criterion{2}{b}{1}\end{rubric}\end{incolumns}]],
        absent = {"Warning:", "Overfull"}},
      -- The tables of the look break in columns as the plain ones do.
      {file = "classic-table-columns.tex", outcome = "success",
        preamble = "\\usepackage{paideia}\n\\usepackage{scholia-classic}\n\\usepackage{multicol}\\ExplSyntaxOn\\cs_new_eq:NN\\Repeat\\prg_replicate:nn\\ExplSyntaxOff\n\\AtBeginDocument{\\twocolumn}\n",
        body = [[x\begin{figure}[t]\rule{1cm}{5cm}\end{figure}y\par
\begin{rubric}[title=T]\criterion{a\write16{AFIRST=\thepage.}}{b}{1}\Repeat{98}{\criterion{a}{b}{1}}\criterion{a\write16{ALAST=\thepage.}}{b}{1}\end{rubric}
z\begin{figure}[t]\rule{1cm}{5cm}\end{figure}\Repeat{900}{word }
\onecolumn\setcounter{page}{1}
\begin{incolumns}\begin{competencies}\competencygroup{G\write16{BFIRST=\thepage.}}\Repeat{98}{\competency{a}{b}}\competency{a\write16{BLAST=\thepage.}}{b}\end{competencies}\end{incolumns}
\clearpage\setcounter{page}{1}
\begin{multicols}{2}\begin{resourceindex}{method}\resource{M}{a\write16{CFIRST=\thepage.}}\Repeat{98}{\resource{M}{a}}\resource{M}{a\write16{CLAST=\thepage.}}\end{resourceindex}\end{multicols}]],
        expected = {"AFIRST=1.", "ALAST=2.", "BFIRST=1.", "BLAST=2.", "CFIRST=1.", "CLAST=2."},
        absent = {"Warning:", "Overfull \\vbox"}},
      -- An index breaks across pages between two rows, in one column and in two.
      -- The last row stays with the row before it: the space above the second
      -- index leaves room for three rows of four.
      {file = "classic-index-break.tex", outcome = "success",
        preamble = "\\usepackage{paideia}\n\\usepackage{scholia-classic}\n\\usepackage{multicol}\n"
          .. "\\ExplSyntaxOn\\cs_new_eq:NN\\Repeat\\prg_replicate:nn\\ExplSyntaxOff\n",
        body = [[\begin{resourceindex}{method}\resource{M}{a\write16{AFIRST=\thepage.}}\Repeat{50}{\resource{M}{a}}\resource{M}{a\write16{ALAST=\thepage.}}\end{resourceindex}
\clearpage\setcounter{page}{1}\vspace*{\dimexpr\textheight-90pt\relax}x\par
\begin{resourceindex}{method}\resource{M}{a}\resource{M}{a\write16{BSECOND=\thepage.}}\resource{M}{a\write16{BTHIRD=\thepage.}}\resource{M}{a\write16{BLAST=\thepage.}}\end{resourceindex}
\clearpage\setcounter{page}{1}
\begin{multicols}{2}\begin{resourceindex}{method}\resource{M}{a\write16{CFIRST=\thepage.}}\Repeat{98}{\resource{M}{a}}\resource{M}{a\write16{CLAST=\thepage.}}\end{resourceindex}\end{multicols}]],
        expected = {"AFIRST=1.", "ALAST=2.", "BSECOND=1.", "BTHIRD=2.", "BLAST=2.", "CFIRST=1.", "CLAST=2."},
        absent = {"Warning:", "Overfull"}},
      -- The run-in block omits its heading under the key title row=false.
      {file = "classic-run-in-title-row.tex", outcome = "success",
        preamble = "\\usepackage{paideia}\n\\usepackage{scholia-classic}\n",
        body = [[\begin{hintbox}[title=Subject, title row=false]Factor.\end{hintbox}]],
        text = "Factor.", absent_text = {"Hint", "Subject"}, absent = "Warning:"},
      -- The skin of the items draws three markers, and names them for any other.
      {file = "classic-item-marker.tex", outcome = "error",
        preamble = "\\usepackage{paideia}\n\\usepackage{scholia-classic}\n"
          .. "\\newcounter{c}\\paideiaDeclareItem{x}{counter=c, marker=starred}\n",
        body = [[\begin{x}a\end{x}]],
        expected = {"The skin classic-numbering draws the markers", "circled, squared and parenthesized, not"}},
      -- The dotted line of a placeholder spans 3cm, 85.35826pt, unless the
      -- instance gives its width.
      {file = "classic-disclosure-width.tex", outcome = "success",
        preamble = "\\usepackage{paideia}\n\\usepackage{scholia-classic}\n",
        body = [[\setbox0\hbox{\answer{x}}W\the\wd0{} \setbox0\hbox{\answer[width=2cm]{x}}V\the\wd0]],
        text = {"W85.35826pt V56.9055pt"}, absent = "Warning:"},
    },
  }
end

-- Every feature of paideia in a presentation, with the plain skins alone and
-- with scholia-classic: a frame holds a typed page, a resource tag and an
-- index, an exercise with an item and a hint, a solution with an approach,
-- columns, the grading scale, points and a rubric, a competency grid and the
-- placeholders of answers. The default sans-serif font of beamer has no bold
-- italic, so a heading that set one would print a font warning, and a frame
-- is narrower than an article, so a table of fixed widths would overflow it.
-- Beamer rewrites its outline file, hence the second pass.
local paideia_beamer_body = [[\begin{frame}
\begin{typedpage}[type=knowledge, reference=ch1-n1, chapter=Functions, title=Limits]
Body.
\end{typedpage}
\end{frame}
\begin{frame}
See \paideiaresource[number=M3, title=Draw a graph]{method}.
\begin{resourceindex}{method}\resource{M1}{Compute an image}\end{resourceindex}
\end{frame}
\begin{frame}
\begin{exercisebox}[title=Limits, kind=guided, level=2]
\question[statement=The statement.]Text.
\end{exercisebox}
\begin{hintbox}A hint.\end{hintbox}
\end{frame}
\begin{frame}
\begin{solutionbox}[number=1]\approachmark[title=Ratio] The answer.\end{solutionbox}
\begin{incolumns}[rule]a\par b\end{incolumns}
\end{frame}
\begin{frame}
\begin{gradebox}\gradeitem{Method}{2}\end{gradebox}
Solve. \gradepoints{1 pt}
\begin{rubric}\criterion{1.a}{c}{1}\end{rubric}
\end{frame}
\begin{frame}
\begin{competencies}\competencygroup{Functions}\competency{Define a function.}{\paideiaresource[number=N1]{knowledge}}\end{competencies}
\end{frame}
\begin{frame}
a \answer[width=2cm]{Paris} b \answer[placeholder=dots, count=2]{42} c
\end{frame}]]

local function paideia_beamer_cases()
  return {
    name = "paideia-beamer",
    head = "\\documentclass{beamer}\n",
    texinputs = abspath(".") .. "/scholia//:" .. abspath(".") .. "/scholia-classic//:"
      .. abspath(".") .. "/semeia//:" .. abspath(".") .. "/paideia//:",
    cases = {
      -- The plain skins print brackets and parentheses, and no dash.
      {file = "paideia-beamer-plain.tex", outcome = "success",
        preamble = "\\usepackage{paideia}\n", body = paideia_beamer_body, passes = 2,
        text = {"Limits", "[Method M3 (Draw a graph)]", "Exercise 1 (Limits)",
          "Approach 1 (Ratio)", "[Notions N1]", "Define a function."},
        absent_text = "–", absent = {"Warning:", "Overfull"}},
      -- The theme classic draws every form; its tables fit the frame.
      {file = "paideia-beamer-classic.tex", outcome = "success",
        preamble = "\\usepackage{paideia}\n\\usepackage{scholia-classic}\n",
        body = paideia_beamer_body, passes = 2,
        text = {"Limits", "Method M3 – Draw a graph", "Exercise 1 – Limits",
          "Approach 1 Ratio", "Grading Scale Method 2", "Notions N1", "Define a function."},
        expected = {"scholia-classic-page.tex", "scholia-classic-exercises.tex",
          "scholia-classic-columns.tex", "scholia-classic-run-in.tex",
          "scholia-classic-numbering.tex", "scholia-classic-grading.tex",
          "scholia-classic-tables.tex", "scholia-classic-disclosure.tex"},
        absent_text = "[Method", absent = {"Warning:", "Overfull"}},
      -- The packages leave the lists of Beamer as they are: a nested enumerate
      -- with an overlay typesets its numbers, over two slides.
      {file = "paideia-beamer-lists.tex", outcome = "success",
        preamble = "\\usepackage{paideia}\n\\usepackage{scholia-classic}\n",
        body = [[\begin{frame}{Numbered List}
  \begin{enumerate}
    \item First item.
    \item<2-> Second item.
    \item Third item, with a nested list:
      \begin{enumerate}
        \item nested first;
        \item nested second.
      \end{enumerate}
  \end{enumerate}
\end{frame}
\begin{frame}{Bulleted List}\begin{itemize}\item First bullet.\end{itemize}\end{frame}]],
        text = {"First item.", "Second item.", "nested second.", "First bullet."},
        expected = "3 pages,", absent = {"Warning:", "Overfull"}, passes = 2},
    },
  }
end

-- The aliases of the string lookup must map every name that the installed
-- babel and polyglossia set for English and French, and name only installed
-- languages. A name with a region, such as french-ca, maps by the part before
-- its hyphen, as in scholia-core-strings.tex. Four installed names are exempt.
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

local function declared_aliases()
  local file = assert(io.open("scholia/core/scholia-core-strings.tex", "r"))
  local text = string.gsub(file:read("*a"), "%%[^\n]*", "")
  file:close()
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

local function check_language_aliases()
  local aliases = declared_aliases()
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

-- Each string table of a package holds the strings of its English table, which
-- the core reads as the fallback and turns into the keys strings/<string>, and
-- no other string. A braced value is dropped before the entries split at commas.
local string_dirs = {"scholia/i18n", "paideia/i18n"}

local function string_keys(path)
  local file = assert(io.open(path, "r"))
  local text = string.gsub(file:read("*a"), "%%[^\n]*", "")
  file:close()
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

local function check_string_parity()
  local errorlevel = 0
  for _, string_dir in ipairs(string_dirs) do
    for _, english in ipairs(filelist(string_dir, "*-en.tex")) do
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
  end
  return errorlevel
end

local function run_package_checks()
  local errorlevel = check_language_aliases()
  if errorlevel ~= 0 then
    return errorlevel
  end
  errorlevel = check_string_parity()
  if errorlevel ~= 0 then
    return errorlevel
  end
  for _, group in ipairs({semeia_cases(), core_cases(), string_cases(), skin_cases(), blocks_cases(),
      sequence_cases(), classic_sequence_cases(), resources_cases(), classic_resources_cases(),
      pages_cases(), classic_pages_cases(), exam_cases(), exercises_cases(), classic_exercises_cases(),
      paideia_beamer_cases(), entry_cases()}) do
    errorlevel = run_document_cases(group)
    if errorlevel ~= 0 then
      return errorlevel
    end
  end
  return 0
end

-- The read-only form runs the coverage audit, then rebuilds each baseline
-- fixture and compares its pages with the committed images.
local function run_visual_baseline_check()
  return run(".", "ruby scripts/visual-baseline check")
end

-- The static gate scans each production file for the syntax that its layer
-- must not hold; it needs no TeX run, so it runs first.
local function run_static_boundary_check()
  return run(".", "ruby scripts/static-boundary check")
end

-- The palette gate runs Chromata, which the environment of environment.yml
-- provides. It compares the colour layers of the classic look with their records
-- and measures the contrast of the icon of each role on its badge.
local function run_palette_check()
  return run(".", "ruby scripts/palette check")
end

function checkinit_hook()
  local errorlevel = run_static_boundary_check()
  if errorlevel ~= 0 then
    return errorlevel
  end

  errorlevel = run_palette_check()
  if errorlevel ~= 0 then
    return errorlevel
  end

  errorlevel = typeset_regression_documents()
  if errorlevel ~= 0 then
    return errorlevel
  end

  errorlevel = audit_runtime_icons()
  if errorlevel ~= 0 then
    return errorlevel
  end

  errorlevel = audit_plain_recorders()
  if errorlevel ~= 0 then
    return errorlevel
  end

  errorlevel = run_installed_smoke_check()
  if errorlevel ~= 0 then
    return errorlevel
  end

  errorlevel = run_package_checks()
  if errorlevel ~= 0 then
    return errorlevel
  end

  return run_visual_baseline_check()
end

local function list_runtime_install_files()
  local files = {}
  for _, file_glob in ipairs(sourcefiles) do
    for _, p in ipairs(tree(sourcefiledir, file_glob)) do
      local relpath = string.gsub(p.src, "^%./", "")
      files[#files + 1] = "tex/" .. moduledir .. "/" .. relpath
    end
  end
  table.sort(files)
  return files
end

function install_files(target, full, dry_run)
  if full then
    return stock_install_files(target, true, dry_run)
  end

  if dry_run then
    for _, path in ipairs(list_runtime_install_files()) do
      print("- " .. path)
    end
    return 0
  end

  local runtime_root = target .. "/tex/" .. moduledir
  local errorlevel = cleandir(runtime_root)
  if errorlevel ~= 0 then
    return errorlevel
  end
  copyfiles_preserving_tree(sourcefiles, sourcefiledir, runtime_root)
  return 0
end

-- Preserve the repository tree in the CTAN archive. The stock copyctan()
-- flattens files when sourcefiledir/docfiledir are the package root.
function copyctan()
  local pkgdir = ctandir .. "/" .. ctanpkg
  mkdir(pkgdir)

  for _, file_group in pairs({bibfiles, demofiles, docfiles, pdffiles, scriptmanfiles, typesetlist}) do
    local ctantarget = pkgdir
    if docfiledir ~= currentdir then
      ctantarget = ctantarget .. "/" .. docfiledir
    end
    copyfiles_preserving_tree(file_group, docfiledir, ctantarget)
  end
  local sourcetarget = pkgdir
  if sourcefiledir ~= currentdir then
    sourcetarget = sourcetarget .. "/" .. sourcefiledir
  end
  copyfiles_preserving_tree(sourcefiles, sourcefiledir, sourcetarget)
  for _, file in pairs(textfiles) do
    cp(file, textfiledir, pkgdir)
  end
end
