-- paideia/build.lua
-- The l3build configuration of the package paideia. The build file of the
-- repository runs each target in the four packages; this file also runs alone
-- from this folder.

maindir        = ".."
module         = "paideia"
ctanpkg        = "paideia"
packageversion = "0.1.0"
packagedate    = "2026-12-28"

-- The files that TeX reads stand in src/ and its folders; they install into
-- one folder, where TeX finds each by its name.
sourcefiledir  = "src"
sourcefiles    = {"**/*.sty", "**/*.tex"}
installfiles   = {"*.sty", "*.tex"}

-- The manual stands in docs/manual/. The target doc typesets it with the
-- preamble support/manual.tex, which the four manuals share, and copies its
-- PDF back into docs/manual/, where the repository tracks it, so the target
-- clean keeps the PDF files. The archives carry the driver of the manual among
-- the doc files, and support/manual-preamble.lua adds the preamble to them.
docfiledir       = "docs/manual"
typesetfiles     = {"paideia-manual.tex"}
docfiles         = {"paideia-manual.tex", "introduction.tex", "paideia.tex", "examples", "worksheet-classic.png"}
typesetsuppfiles = {"manual.tex"}
typesetdeps      = {maindir .. "/scholia"}
cleanfiles       = {"*.log", "*.zip"}
textfiles        = {"README.md", "LICENSE", "CHANGES.md"}
ctanreadme       = "README.md"
dofile(maindir .. "/support/manual-preamble.lua")(maindir)

-- The fixtures and the document cases stand in tests/ as standalone documents,
-- not as .lvt files: the check phase runs them from checkinit_hook, and l3build
-- needs an engine to enter that phase. The check tree holds scholia, which
-- paideia requires.
testfiledir    = "tests"
checkengines   = {"pdftex"}
checkruns      = 0
checkdeps      = {maindir .. "/scholia"}

uploadconfig = {
  pkg          = "paideia",
  version      = packageversion,
  author       = "Esther Poniatowski",
  uploader     = "Esther Poniatowski",
  email        = "esther.poniatowski@ens.psl.eu",
  license      = "lppl1.3c",
  summary      = "Teaching material on the blocks of scholia",
  description  = [[
    Paideia provides the constructs of teaching material on the blocks of
    scholia: exercises, hints, numbered questions, solutions, answers to
    fill in, grading scales, rubrics, competency grids, resource
    references and typed pages. One source gives a worksheet and its
    corrected version.
  ]],
  topic        = {"education", "exam"},
  ctanPath     = "/macros/latex/contrib/paideia",
  repository   = "https://github.com/esther-poniatowski/scholia",
  bugtracker   = "https://github.com/esther-poniatowski/scholia/issues",
}

-- The manifest lists the files of this folder that the repository tracks.
function manifest_setup()
  return dofile(maindir .. "/support/manifest.lua")()
end

-- The minimum date of each package of checkdeps. The date tests of src/ name
-- these dates: l3build tag writes them, and the check compares them.
requirements   = {scholia = "2026-12-28"}

-- l3build tag writes the version and the tag date into each module of src/.
tagfiles       = {"src/**/*.sty", "src/**/*.tex"}
update_tag     = dofile(maindir .. "/support/tags.lua").update_tag(packageversion, requirements)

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
    checks.requirement_dates(requirements),
    checks.fixtures(fixtures),
    checks.icon_references(nil),
    checks.plain_recorders(fixtures),
    checks.string_parity("src/i18n"),
    checks.cases("tests/cases.lua"),
    checks.visual(module),
  })
end
