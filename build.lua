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

-- The document cases of each package stand in tests/cases/<package>.lua, and
-- support/document-cases.lua runs them. A case file returns its groups. The
-- cases of scholia-classic draw forms of paideia, so their file receives the
-- case file of paideia.
local document_cases = assert(loadfile("support/document-cases.lua"))(file_contains)

local function load_cases(package, ...)
  return assert(loadfile("tests/cases/" .. package .. ".lua"))(...)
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
local paideia_cases = load_cases("paideia")
for _, cases in ipairs({load_cases("semeia"), load_cases("scholia"), paideia_cases,
    load_cases("scholia-classic", paideia_cases)}) do
  for _, group in ipairs(cases.groups) do
    errorlevel = document_cases.run(group)
    if errorlevel ~= 0 then
      return errorlevel
    end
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
