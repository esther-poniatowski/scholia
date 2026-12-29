-- scholia-classic/build.lua
-- The l3build configuration of the package scholia-classic. The build file of
-- the repository runs each target in the four packages; this file also runs
-- alone from this folder.

maindir        = ".."
module         = "scholia-classic"
ctanpkg        = "scholia-classic"
packageversion = "0.1.0"
packagedate    = "2026-12-28"

-- The files that TeX reads stand in src/ and its folders; they install into
-- one folder, where TeX finds each by its name. The palette records in
-- palette/ and the manifest chromata.yml generate the colour layers of src/,
-- and do not ship.
sourcefiledir  = "src"
sourcefiles    = {"**/*.sty", "**/*.tex"}
installfiles   = {"*.sty", "*.tex"}

-- The manual stands in docs/manual/. The target doc typesets it with the
-- preamble support/manual.tex, which the four manuals share, and copies its
-- PDF back into docs/manual/, where the repository tracks it, so the target
-- clean keeps the PDF files. The archives carry the driver of the manual among
-- the doc files, and support/manual-preamble.lua adds the preamble to them.
docfiledir       = "docs/manual"
typesetfiles     = {"scholia-classic-manual.tex"}
docfiles         = {"scholia-classic-manual.tex", "introduction.tex", "scholia-classic.tex", "drawn-examples.tex"}
typesetsuppfiles = {"manual.tex"}
typesetdeps      = {maindir .. "/semeia", maindir .. "/scholia", maindir .. "/paideia"}
cleanfiles       = {"*.log", "*.zip"}
textfiles        = {"README.md", "LICENSE", "CHANGES.md"}
ctanreadme       = "README.md"
dofile(maindir .. "/support/manual-preamble.lua")(maindir)

-- The fixtures and the document cases stand in tests/ as standalone documents,
-- not as .lvt files: the check phase runs them from checkinit_hook, and l3build
-- needs an engine to enter that phase. The check tree holds semeia, scholia
-- and paideia, which the look draws.
testfiledir    = "tests"
checkengines   = {"pdftex"}
checkruns      = 0
checkdeps      = {maindir .. "/semeia", maindir .. "/scholia", maindir .. "/paideia"}

uploadconfig = {
  pkg          = "scholia-classic",
  version      = packageversion,
  author       = "Esther Poniatowski",
  uploader     = "Esther Poniatowski",
  email        = "esther.poniatowski@ens.psl.eu",
  license      = "lppl1.3c",
  summary      = "Colours, frames and icons for scholia and paideia",
  description  = [[
    Scholia Classic is a look for the packages scholia and paideia: it
    draws their blocks, marks, tags, badges and teaching constructs with
    colours, frames and icons, without any change of the source of a
    document.
  ]],
  topic        = {"boxing", "colour"},
  ctanPath     = "/macros/latex/contrib/scholia-classic",
  repository   = "https://github.com/esther-poniatowski/scholia",
  bugtracker   = "https://github.com/esther-poniatowski/scholia/issues",
}

-- The manual prints the examples of the manuals of scholia and paideia
-- drawn, from copies in the folders scholia-examples/ and paideia-examples/
-- of the typesetting folder. The CTAN and TDS archives carry the same copies,
-- so that the manual typesets from the archive alone.
local function copy_examples(destination)
  for _, package in ipairs({"scholia", "paideia"}) do
    local errorlevel = cp("examples", maindir .. "/" .. package .. "/docs/manual",
      destination .. "/" .. package .. "-examples")
    if errorlevel ~= 0 then
      return errorlevel
    end
  end
  return 0
end

function docinit_hook()
  return copy_examples(typesetdir)
end

-- These functions extend those of support/manual-preamble.lua, which the
-- build file loads above.
local install_files_with_preamble = install_files
function install_files(target, full, dry_run)
  local errorlevel = install_files_with_preamble(target, full, dry_run)
  if errorlevel ~= 0 or not full or dry_run then
    return errorlevel
  end
  return copy_examples(target .. "/doc/" .. moduledir)
end

local copyctan_with_preamble = copyctan
function copyctan()
  copyctan_with_preamble()
  copy_examples(ctandir .. "/" .. ctanpkg)
end

-- The manifest lists the files of this folder that the repository tracks.
function manifest_setup()
  return dofile(maindir .. "/support/manifest.lua")()
end

-- The minimum date of each package of checkdeps. The date tests of src/ name
-- these dates: l3build tag writes them, and the check compares them.
requirements   = {semeia = "2026-12-28", scholia = "2026-12-28", paideia = "2026-12-28"}

-- l3build tag writes the version and the tag date into each module of src/.
tagfiles       = {"src/**/*.sty", "src/**/*.tex"}
update_tag     = dofile(maindir .. "/support/tags.lua").update_tag(packageversion, requirements)

local checks = dofile(maindir .. "/support/checks.lua")
local fixtures = {
  "test-blocks-classic.tex",
  "test-callouts.tex",
  "test-cards.tex",
  "test-competencies-classic.tex",
  "test-disclosure-classic.tex",
  "test-exercises-classic.tex",
  "test-grading-classic.tex",
  "test-pages-classic.tex",
  "test-resources-classic.tex",
  "test-sequence-beamer.tex",
  "test-sequence-classic.tex",
  "test-typedpagefull.tex",
}

-- The palette gate needs Chromata, which the environment scholia-tools of
-- environment.yml provides. The cases of the look draw forms of paideia, so
-- their file receives the case file of paideia.
function checkinit_hook()
  return checks.run({
    checks.command("ruby scripts/palette check"),
    checks.static_boundary(),
    checks.requirement_dates(requirements),
    checks.fixtures(fixtures),
    checks.icon_references(testdir .. "/semeia-icons.sty"),
    checks.cases("tests/cases.lua", checks.load_cases(maindir .. "/paideia/tests/cases.lua")),
    checks.visual(module),
    checks.same_file("tests/visual-baselines/worksheet-classic/article/page-001.png",
      maindir .. "/paideia/docs/manual/worksheet-classic.png"),
  })
end
