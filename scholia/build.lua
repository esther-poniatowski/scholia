-- scholia/build.lua
-- The l3build configuration of the package scholia. The build file of the
-- repository runs each target in the four packages; this file also runs alone
-- from this folder.

maindir        = ".."
module         = "scholia"
ctanpkg        = "scholia"
packageversion = "0.2.0"
packagedate    = "2026-12-24"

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
-- needs an engine to enter that phase. l3build copies the test packages of
-- tests/support into the check tree.
testfiledir    = "tests"
checkengines   = {"pdftex"}
checkruns      = 0
checkdeps      = {}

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

-- The manifest lists the files of this folder that the repository tracks.
function manifest_setup()
  return dofile(maindir .. "/support/manifest.lua")()
end

-- The minimum date of each package of checkdeps. The date tests of src/ name
-- these dates: l3build tag writes them, and the check compares them.
requirements   = {}

-- l3build tag writes the version and the tag date into each module of src/.
tagfiles       = {"src/**/*.sty", "src/**/*.tex"}
update_tag     = dofile(maindir .. "/support/tags.lua").update_tag(packageversion, requirements)

local checks = dofile(maindir .. "/support/checks.lua")
local fixtures = {"test-blocks-plain.tex", "test-core.tex", "test-sequence-plain.tex"}

function checkinit_hook()
  return checks.run({
    checks.static_boundary(),
    checks.requirement_dates(requirements),
    checks.fixtures(fixtures),
    checks.icon_references(nil),
    checks.plain_recorders(fixtures),
    checks.language_aliases("src/core/scholia-core-strings.tex"),
    checks.string_parity("src/i18n"),
    checks.cases("tests/cases.lua"),
    checks.visual(module),
  })
end
