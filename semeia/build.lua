-- semeia/build.lua
-- The l3build configuration of the package semeia. The build file of the
-- repository runs each target in the four packages; this file also runs alone
-- from this folder.

maindir        = ".."
module         = "semeia"
ctanpkg        = "semeia"
packageversion = "0.1.0"
packagedate    = "2026-12-28"

-- The files that TeX reads stand in src/; the icons stand in src/icons/. The
-- SVG sources of the icons, in svg/, do not ship.
sourcefiledir  = "src"
sourcefiles    = {"**/*.sty", "**/*.tex", "**/*.pdf"}
installfiles   = {"*.sty", "*.tex", "*.pdf"}

-- The manual stands in docs/manual/. The target doc typesets it with the
-- preamble support/manual.tex, which the four manuals share, and copies its
-- PDF back into docs/manual/, where the repository tracks it, so the target
-- clean keeps the PDF files. The archives carry the driver of the manual among
-- the doc files, and support/manual-preamble.lua adds the preamble to them.
docfiledir       = "docs/manual"
typesetfiles     = {"semeia-manual.tex"}
docfiles         = {"semeia-manual.tex", "introduction.tex", "semeia.tex"}
typesetsuppfiles = {"manual.tex"}
typesetdeps      = {}
cleanfiles       = {"*.log", "*.zip"}
textfiles        = {"README.md", "LICENSE", "CHANGES.md", "CREDITS.md"}
ctanreadme       = "README.md"
dofile(maindir .. "/support/manual-preamble.lua")(maindir)

-- The fixtures and the document cases stand in tests/ as standalone documents,
-- not as .lvt files: the check phase runs them from checkinit_hook, and l3build
-- needs an engine to enter that phase.
testfiledir    = "tests"
checkengines   = {"pdftex"}
checkruns      = 0
checkdeps      = {}

uploadconfig = {
  pkg          = "semeia",
  version      = packageversion,
  author       = "Esther Poniatowski",
  uploader     = "Esther Poniatowski",
  email        = "esther.poniatowski@ens.psl.eu",
  license      = "lppl1.3c",
  summary      = "Icons, arrows, halos, badges and circled numbers",
  description  = [[
    Semeia draws small graphic signs in a line of text or in a TikZ
    picture: registered icons, inline and tapered arrows, halos, icon
    badges and circled numbers. The signs carry no meaning of their own,
    and each colour and dimension is a key.
  ]],
  topic        = {"graphics"},
  ctanPath     = "/macros/latex/contrib/semeia",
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
local fixtures = {"test-semeia.tex"}

function checkinit_hook()
  return checks.run({
    checks.static_boundary(),
    checks.requirement_dates(requirements),
    checks.fixtures(fixtures),
    checks.icon_files("src/semeia-icons.sty", "src/icons"),
    checks.icon_references("src/semeia-icons.sty"),
    checks.cases("tests/cases.lua"),
    checks.visual(module),
  })
end
