-- paideia/build.lua
-- The l3build configuration of the package paideia. The build file of the
-- repository runs each target in the four packages; this file also runs alone
-- from this folder.

maindir        = ".."
module         = "paideia"
ctanpkg        = "paideia"
packageversion = "0.2.0"
packagedate    = "2026-03-20"

-- The files that TeX reads stand in src/ and its folders; they install into
-- one folder, where TeX finds each by its name.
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
-- needs an engine to enter that phase. The check tree holds scholia, which
-- paideia requires.
testfiledir    = "tests"
checkengines   = {"pdftex"}
checkruns      = 0
checkdeps      = {maindir .. "/scholia"}

-- The manifest lists the files of this folder that the repository tracks.
function manifest_setup()
  return dofile(maindir .. "/support/manifest.lua")()
end

local checks = dofile(maindir .. "/support/checks.lua")
local fixtures = {
  "test-competencies-plain.tex",
  "test-disclosure-plain.tex",
  "test-exercises-plain.tex",
  "test-grading-plain.tex",
  "test-pages-plain.tex",
  "test-resources-plain.tex",
}

function checkinit_hook()
  return checks.run({
    checks.static_boundary(),
    checks.fixtures(fixtures),
    checks.icon_references(nil),
    checks.plain_recorders(fixtures),
    checks.string_parity("src/i18n"),
    checks.cases("tests/cases.lua"),
    checks.visual(module),
  })
end
