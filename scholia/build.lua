-- scholia/build.lua
-- The l3build configuration of the package scholia. The build file of the
-- repository runs each target in the four packages; this file also runs alone
-- from this folder.

maindir        = ".."
module         = "scholia"
ctanpkg        = "scholia"
packageversion = "0.3.0"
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
typesetfiles     = {"scholia-manual.tex"}
docfiles         = {"scholia-manual.tex", "introduction.tex", "scholia.tex", "examples"}
typesetsuppfiles = {"manual.tex"}
typesetdeps      = {}
cleanfiles       = {"*.log", "*.zip"}
textfiles        = {"README.md", "LICENSE", "CHANGES.md"}
ctanreadme       = "README.md"
dofile(maindir .. "/support/manual-preamble.lua")(maindir)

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
  summary      = "Semantic blocks for LaTeX documents",
  description  = [[
    Scholia provides blocks that state their meaning, such as warnings,
    tips, definitions and theorems, each as a block, a mark, a tag and a
    badge, and sequences of stages. A separate package, a look, draws
    them; without a look, each block prints its label in bold. The labels
    follow the language of the document, English or French.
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
    checks.command("texlua scripts/rewrite-tables check"),
    checks.command("texlua tests/rewrite/run.lua"),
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
