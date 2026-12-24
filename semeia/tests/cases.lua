-- semeia/tests/cases.lua
-- The document cases of semeia.
-- The build file passes TREE, the search path of the check tree of the package:
-- the folder that l3build check fills with the package, its requirements and
-- the files of tests/support.

local TREE = ...

-- semeia rejects a file name as an icon name, and an unknown setup key. Its
-- icon files carry the prefix semeia-icon-, so a figure of a document that
-- shares the name of an icon is not replaced by that icon.
local function semeia_cases()
  return {
    name = "semeia-errors",
    head = "\\documentclass{article}\n\\usepackage{semeia-shapes}\n",
    texinputs = TREE,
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

return {
  groups = {semeia_cases()},
}
