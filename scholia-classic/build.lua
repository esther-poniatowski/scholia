-- scholia-classic/build.lua
-- The l3build configuration of the package scholia-classic. The build file of
-- the repository runs each target in the four packages; this file also runs
-- alone from this folder.

maindir        = ".."
module         = "scholia-classic"
ctanpkg        = "scholia-classic"
packageversion = "0.1.0"
packagedate    = "2026-12-24"

-- The files that TeX reads stand in src/ and its folders; they install into
-- one folder, where TeX finds each by its name. The palette records in
-- palette/ and the manifest chromata.yml generate the colour layers of src/,
-- and do not ship.
sourcefiledir  = "src"
sourcefiles    = {"**/*.sty", "**/*.tex"}
installfiles   = {"*.sty", "*.tex"}

typesetfiles   = {}
docfiles       = {}
textfiledir    = ".."
textfiles      = {"README.md", "LICENSE"}
ctanreadme     = "README.md"

-- The fixtures and the document cases stand in tests/ as standalone documents,
-- not as .lvt files: the check phase runs them from checkinit_hook, and l3build
-- needs an engine to enter that phase. The check tree holds semeia, scholia
-- and paideia, which the look draws.
testfiledir    = "tests"
checkengines   = {"pdftex"}
checkruns      = 0
checkdeps      = {maindir .. "/semeia", maindir .. "/scholia", maindir .. "/paideia"}

-- The manifest lists the files of this folder that the repository tracks.
function manifest_setup()
  return dofile(maindir .. "/support/manifest.lua")()
end

-- The minimum date of each package of checkdeps. The date tests of src/ name
-- these dates: l3build tag writes them, and the check compares them.
requirements   = {semeia = "2026-12-24", scholia = "2026-12-24", paideia = "2026-12-24"}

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
  })
end
