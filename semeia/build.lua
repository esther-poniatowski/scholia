-- semeia/build.lua
-- The l3build configuration of the package semeia. The build file of the
-- repository runs each target in the four packages; this file also runs alone
-- from this folder.

maindir        = ".."
module         = "semeia"
ctanpkg        = "semeia"
packageversion = "0.1.0"
packagedate    = "2026-12-24"

-- The files that TeX reads stand in src/; the icons stand in src/icons/. The
-- SVG sources of the icons, in svg/, do not ship.
sourcefiledir  = "src"
sourcefiles    = {"**/*.sty", "**/*.tex", "**/*.pdf"}
installfiles   = {"*.sty", "*.tex", "*.pdf"}

typesetfiles   = {}
docfiles       = {}
textfiledir    = ".."
textfiles      = {"semeia/README.md", "LICENSE"}
ctanreadme     = "README.md"

-- The fixtures and the document cases stand in tests/ as standalone documents,
-- not as .lvt files: the check phase runs them from checkinit_hook, and l3build
-- needs an engine to enter that phase.
testfiledir    = "tests"
checkengines   = {"pdftex"}
checkruns      = 0
checkdeps      = {}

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
