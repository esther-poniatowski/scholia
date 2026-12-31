-- scholia-classic/tests/cases.lua
-- The document cases of scholia-classic. The forms of paideia that the look
-- draws come from the cases of paideia, which the build file passes after TREE,
-- the search path of the check tree of the package.

local TREE, paideia = ...
local exam_case = paideia.exam_case
local paideia_beamer_body = paideia.paideia_beamer_body

-- The sequence skins of the classic look. The theme classic takes them in
-- either load order of scholia-classic and scholia-sequence; the plain skin
-- would print "1. Session", which no case may show. The diagram names each
-- node after its stage, so a path that names a stage node compiles.
local classic_blocks = "\\usepackage{scholia-blocks,scholia-plain}\n"
local classic_sequence = [[
\scholiaDeclareSequence{deck}{}
\scholiaDeclareStage{deck}{1}{title=Session, engine/tikz={at={(0,0)}}}
\scholiaDeclareStage{deck}{2}{title=Model, subtitle=Micro\\dynamics, color=red, engine/tikz={at={(4,-2)}}}
\scholiaDeclareLink{deck}{1}{2}{engine/tikz={path={|- (2.west) --}, dashed}}
]]
local classic_after = classic_blocks .. "\\usepackage{scholia-classic}\n\\usepackage{scholia-sequence}\n"
  .. classic_sequence

local function classic_sequence_case(file, preamble, body, text, expected)
  return {
    file = file,
    outcome = "success",
    preamble = preamble,
    body = body,
    text = text,
    absent_text = {"1. Session", "2. Model"},
    expected = expected,
    absent = "Warning:",
  }
end

local function classic_sequence_cases()
  return {
    name = "classic-sequence",
    head = "\\documentclass{article}\n",
    texinputs = TREE,
    cases = {
      classic_sequence_case("classic-sequence-after.tex", classic_after,
        [[\scholiasequence[form=list, current=2]{deck}]], {"Session", "Model (Micro dynamics)"}),
      classic_sequence_case("classic-sequence-before.tex",
        classic_blocks .. "\\usepackage{scholia-sequence}\n\\usepackage{scholia-classic}\n" .. classic_sequence,
        [[\scholiasequence[form=list]{deck}]], "Session"),
      -- The diagram reads the setup keys of the look: a font key that writes to
      -- the log shows that each box takes the key stage font.
      classic_sequence_case("classic-sequence-diagram.tex",
        classic_after .. [[\scholiaclassicsetup{sequence/stage font={\typeout{STAGE-FONT}\scriptsize}}]],
        [[\scholiasequence[form=diagram, current=1]{deck}\scholiasequence[form=diagram]{deck}]],
        {"Session", "Model"}, "STAGE-FONT"),
      {
        file = "classic-sequence-setup-key.tex",
        outcome = "error",
        preamble = classic_after .. [[\scholiaclassicsetup{sequence/box width=3cm}]],
        expected = "The component 'sequence' of the package",
      },
      -- The setup of the look holds sizes: the colour is a key of the sequence.
      {
        file = "classic-sequence-setup-color.tex",
        outcome = "error",
        preamble = classic_after .. [[\scholiaclassicsetup{sequence/color=red}]],
        expected = "takes no key 'color'.",
      },
    },
  }
end

-- The resource tag of the classic look. The theme classic takes the skin
-- classic-tag for the form in either load order of scholia-classic and
-- paideia; the plain skin would print brackets, which no case may show.
local function classic_resources_case(file, preamble)
  return {
    file = file,
    outcome = "success",
    preamble = preamble,
    body = [[\paideiaresource[number=M3, title=Draw a graph]{method}]],
    text = "Method M3 – Draw a graph",
    absent_text = "[",
    absent = "Warning:",
  }
end

local function classic_resources_cases()
  return {
    name = "classic-resources",
    head = "\\documentclass{article}\n",
    texinputs = TREE,
    cases = {
      classic_resources_case("classic-resources-after.tex",
        classic_blocks .. "\\usepackage{scholia-classic}\n\\usepackage{paideia}\n"),
      classic_resources_case("classic-resources-before.tex",
        "\\usepackage{paideia}\n\\usepackage{scholia-classic}\n"),
    },
  }
end

-- The typed pages of the classic look. In either load order of
-- scholia-classic and paideia, the package hook inputs the skin classic-page,
-- and a framed typed page compiles without a warning.
local function classic_pages_case(file, preamble)
  return {
    file = file,
    outcome = "success",
    preamble = preamble,
    body = [[\begin{typedpage}[type=knowledge, reference=ch1-n1, chapter=Functions,
    title=Limits, frame]
Body.
\end{typedpage}]],
    text = {"Notions", "Functions", "Limits"},
    expected = "scholia-classic-page.tex",
    absent = "Warning:",
  }
end

local function classic_pages_cases()
  return {
    name = "classic-pages",
    head = "\\documentclass{article}\n",
    texinputs = TREE,
    cases = {
      classic_pages_case("classic-pages-after.tex",
        classic_blocks .. "\\usepackage{scholia-classic}\n\\usepackage{paideia}\n"),
      classic_pages_case("classic-pages-before.tex",
        "\\usepackage{paideia}\n\\usepackage{scholia-classic}\n"),
    },
  }
end

-- The exercises of the classic look. In either load order of scholia-classic
-- and paideia, the package hook inputs the skins classic-exercise and
-- classic-columns and assigns classic-run-in to the approach and the hint,
-- and an exercise in columns compiles without a warning.
local function classic_exercises_case(file, preamble)
  return {
    file = file,
    outcome = "success",
    preamble = preamble,
    body = [[\begin{incolumns}[rule]
\begin{exercisebox}[title=Limits, kind=guided, level=2]a\end{exercisebox}
\begin{solutionbox}[number=1]b\end{solutionbox}
\end{incolumns}
\begin{solutionbox}\approachmark[title=Ratio]\end{solutionbox}
\begin{hintbox}h\end{hintbox}
\begin{solutionbox}\question[statement=The statement.]The answer.
\begin{question}\begin{subquestion}First part.\end{subquestion}\end{question}\end{solutionbox}
\begin{gradebox}\gradeitem{Method}{2}\end{gradebox}
Solve. \gradepoints{1 pt}
\begin{rubric}\criterion{1.a}{c}{1}\end{rubric}]],
    -- pdftotext reads the stars of the boxed title after the body, and the
    -- circle of a marker after the text of its line. The theme assigns
    -- classic-run-in to the approach and the hint: the mark sets the title
    -- after the frame, without the parentheses of the plain skin. The theme
    -- assigns classic-numbering to the items, which print the number without
    -- the full stop of the plain skin. The theme assigns classic-grading to
    -- the role grade and the points, whose heading leads with the label, and
    -- classic-tables to the tables. pdftotext reads the column of the points
    -- of the rubric after its other columns.
    text = {"Exercise 1 – Limits", "⋆⋆", "Exercise 1 b", "Approach 1 Ratio", "Hint. h",
      "1 The statement.", "The answer. 2", "a First part.", "Grading Scale Method 2",
      "Solve. [1 pt]", "Question Success Criteria 1.a c"},
    expected = {"scholia-classic-exercises.tex", "scholia-classic-columns.tex",
      "scholia-classic-run-in.tex", "scholia-classic-numbering.tex",
      "scholia-classic-grading.tex", "scholia-classic-tables.tex",
      "scholia-classic-disclosure.tex"},
    absent = "Warning:",
  }
end

local function classic_exercises_cases()
  return {
    name = "classic-exercises",
    head = "\\documentclass{article}\n",
    texinputs = TREE,
    cases = {
      classic_exercises_case("classic-exercises-after.tex",
        classic_blocks .. "\\usepackage{scholia-classic}\n\\usepackage{paideia}\n"),
      classic_exercises_case("classic-exercises-before.tex",
        "\\usepackage{paideia}\n\\usepackage{scholia-classic}\n"),
      -- The fixtures set a sans-serif document font, so this document keeps the
      -- serif default, and the log shows the family in which each heading of
      -- the look sets its title.
      {file = "classic-heading-family.tex", outcome = "success",
        preamble = "\\usepackage{paideia}\n\\usepackage{scholia-sequence}\n\\usepackage{scholia-classic}\n"
          .. "\\NewDocumentCommand\\family{m}{\\typeout{#1-\\csname f@family\\endcsname}#1}\n"
          .. "\\scholiaDeclareSequence{deck}{form=list}\\scholiaDeclareStage{deck}{1}{title=\\family{stage}}\n",
        body = [[\family{body}
\begin{tipbox}[title=\family{titlebar}]a\end{tipbox}
\begin{tipbox}[skin=classic-attached, title=\family{attached}]a\end{tipbox}
\begin{tipbox}[skin=classic-card, title=\family{card}]a\end{tipbox}
\tipmark[title=\family{mark}]
\begin{gradebox}[title=\family{grade}]a\end{gradebox}
\begin{resourceindex}[title=\family{index}]{method}\resource{M1}{a}\end{resourceindex}
\scholiasequence{deck}
\begin{typedpage}[type=knowledge, title=\family{page}]a\end{typedpage}]],
        expected = {"body-cmr", "titlebar-cmss", "attached-cmss", "card-cmss", "mark-cmss", "grade-cmss",
          "index-cmss", "stage-cmss", "page-cmss"},
        absent = "Warning:"},
      -- The stars of the level form an inner form of the exercise: under a skin
      -- that does not draw them, each form of the role takes the stars of the theme.
      {file = "classic-inner-level.tex", outcome = "success",
        preamble = "\\usepackage{paideia}\n\\usepackage{scholia-classic}\n",
        body = [=[\begin{exercisebox}[skin=classic-outlined, level=2]Body.\end{exercisebox}
\exercisemark[skin=classic-run-in, level=3]
\exercisetag[skin=classic-tag, level=1]]=],
        text = {"⋆⋆", "⋆⋆⋆"}, expected = "inner form 'exercise level'", absent = "Warning:"},
      -- The key title align places the line of the run-in mark, which the skin
      -- leaves justified without the key. The title writes the skips in force.
      {file = "classic-run-in-align.tex", outcome = "success",
        preamble = "\\usepackage{paideia}\n\\usepackage{scholia-classic}\n"
          .. "\\newcommand\\skips[1]{\\typeout{#1=\\the\\leftskip/\\the\\rightskip}Title}\n",
        body = [[\methodmark[skin=classic-run-in, title=\skips{none}]
\methodmark[skin=classic-run-in, title align=left, title=\skips{left}]
\methodmark[skin=classic-run-in, title align=center, title=\skips{center}]
\approachmark[title align=right, title=\skips{right}]
\methodmark[skin=classic-run-in, title=\skips{after}] ]],
        expected = {"none=0.0pt/0.0pt", "left=0.0pt/0.0pt plus 1.0fil",
          "center=0.0pt plus 1.0fil/0.0pt plus 1.0fil", "right=0.0pt plus 1.0fil/0.0pt", "after=0.0pt/0.0pt"},
        absent = "Warning:"},
      -- The rubric and the competency grid print their title, also one that the
      -- setup gives, and a title longer than the line wraps.
      {file = "classic-table-titles.tex", outcome = "success",
        preamble = "\\usepackage{paideia}\n\\usepackage{scholia-classic}\n"
          .. "\\paideiasetup{rubric/title=Marking}\n",
        body = [[\begin{rubric}\criterion{1}{a}{1}\end{rubric}
\begin{competencies}[title={Competencies of the chapter on functions, their images, their antecedents, their graphs and their equations}]
\competency{b}{c}\end{competencies}]],
        text = {"Marking", "Competencies of the chapter on functions", "their equations"},
        absent = {"Warning:", "Overfull"}},
      -- The title of an index and a group row wrap too. The text is set once, so
      -- that a counter in it steps once.
      {file = "classic-table-wrap.tex", outcome = "success",
        preamble = "\\usepackage{paideia}\n\\usepackage{scholia-classic}\n\\newcounter{probe}\n",
        body = [[\begin{resourceindex}[title={\stepcounter{probe}Competencies of the chapter on functions, their images, their antecedents, their graphs and their equations}]{method}\resource{M1}{a}\end{resourceindex}
\begin{competencies}\competencygroup{\stepcounter{probe}Competencies of the chapter on functions, their images, their antecedents, their graphs and their equations}\competency{b}{c}\end{competencies}
\typeout{PROBE=\arabic{probe}.}]],
        expected = "PROBE=2.",
        absent = {"Warning:", "Overfull"}},
      -- No page breaks between the title of a grid and its first row. The space
      -- above leaves room for the title and the header row only.
      {file = "classic-table-foot.tex", outcome = "success",
        preamble = "\\usepackage{paideia}\n\\usepackage{scholia-classic}\n",
        body = [[\vspace*{\dimexpr\textheight-62pt\relax}x\par
\begin{competencies}[title={T\write16{TITLE=\thepage.}}]\competencygroup{G\write16{ROW=\thepage.}}\competency{a}{b}\end{competencies}]],
        expected = {"TITLE=2.", "ROW=2."},
        absent = "TITLE=1."},
      -- No page breaks after a group row of a grid, nor after the title of an
      -- index. The space above leaves room for that row and for that title.
      {file = "classic-group-foot.tex", outcome = "success",
        preamble = "\\usepackage{paideia}\n\\usepackage{scholia-classic}\n",
        body = [[\clearpage\setcounter{page}{1}\vspace*{\dimexpr\textheight-90pt\relax}x\par
\begin{competencies}\competency{a}{b}\competency{a}{b}\competencygroup{G\write16{EGROUP=\thepage.}}\competency{a\write16{EROW=\thepage.}}{b}\end{competencies}
\clearpage\setcounter{page}{1}\vspace*{\dimexpr\textheight-62pt\relax}x\par
\begin{resourceindex}[title={T\write16{FTITLE=\thepage.}}]{method}\resource{M1}{a\write16{FROW=\thepage.}}\end{resourceindex}]],
        expected = {"EGROUP=2.", "EROW=2.", "FTITLE=2.", "FROW=2."},
        absent = {"EGROUP=1.", "FTITLE=1.", "Warning:"}},
      -- The look widens the label column as the plain skin does.
      {file = "classic-table-narrow.tex", outcome = "success",
        preamble = "\\usepackage{paideia}\n\\usepackage{scholia-classic}\n",
        body = [[\begin{incolumns}\begin{rubric}\criterion{1}{a}{1}\criterion{2}{b}{1}\end{rubric}\end{incolumns}]],
        absent = {"Warning:", "Overfull"}},
      -- A score column takes the width of its widest cell, the blank before the
      -- points included, when that cell is wider than the header. The longtable
      -- takes the width of that cell on the second pass.
      {file = "classic-table-score.tex", outcome = "success",
        preamble = "\\usepackage{paideia}\n\\usepackage{scholia-classic}\n",
        body = [[\begin{rubric}\criterion{1}{a}{1}\criterion{2}{b}{12.25}\end{rubric}]],
        absent = {"Warning:", "Overfull"}, passes = 2},
      -- The tables of the look break in columns as the plain ones do.
      {file = "classic-table-columns.tex", outcome = "success",
        preamble = "\\usepackage{paideia}\n\\usepackage{scholia-classic}\n\\usepackage{multicol}\\ExplSyntaxOn\\cs_new_eq:NN\\Repeat\\prg_replicate:nn\\ExplSyntaxOff\n\\AtBeginDocument{\\twocolumn}\n",
        body = [[x\begin{figure}[t]\rule{1cm}{5cm}\end{figure}y\par
\begin{rubric}[title=T]\criterion{a\write16{AFIRST=\thepage.}}{b}{1}\Repeat{98}{\criterion{a}{b}{1}}\criterion{a\write16{ALAST=\thepage.}}{b}{1}\end{rubric}
z\begin{figure}[t]\rule{1cm}{5cm}\end{figure}\Repeat{900}{word }
\onecolumn\setcounter{page}{1}
\begin{incolumns}\begin{competencies}\competencygroup{G\write16{BFIRST=\thepage.}}\Repeat{98}{\competency{a}{b}}\competency{a\write16{BLAST=\thepage.}}{b}\end{competencies}\end{incolumns}
\clearpage\setcounter{page}{1}
\begin{multicols}{2}\begin{resourceindex}{method}\resource{M}{a\write16{CFIRST=\thepage.}}\Repeat{98}{\resource{M}{a}}\resource{M}{a\write16{CLAST=\thepage.}}\end{resourceindex}\end{multicols}]],
        expected = {"AFIRST=1.", "ALAST=2.", "BFIRST=1.", "BLAST=2.", "CFIRST=1.", "CLAST=2."},
        absent = {"Warning:", "Overfull \\vbox"}},
      -- An index breaks across pages between two rows, in one column and in two.
      -- The last row stays with the row before it: the space above the second
      -- index leaves room for three rows of four.
      {file = "classic-index-break.tex", outcome = "success",
        preamble = "\\usepackage{paideia}\n\\usepackage{scholia-classic}\n\\usepackage{multicol}\n"
          .. "\\ExplSyntaxOn\\cs_new_eq:NN\\Repeat\\prg_replicate:nn\\ExplSyntaxOff\n",
        body = [[\begin{resourceindex}{method}\resource{M}{a\write16{AFIRST=\thepage.}}\Repeat{50}{\resource{M}{a}}\resource{M}{a\write16{ALAST=\thepage.}}\end{resourceindex}
\clearpage\setcounter{page}{1}\vspace*{\dimexpr\textheight-90pt\relax}x\par
\begin{resourceindex}{method}\resource{M}{a}\resource{M}{a\write16{BSECOND=\thepage.}}\resource{M}{a\write16{BTHIRD=\thepage.}}\resource{M}{a\write16{BLAST=\thepage.}}\end{resourceindex}
\clearpage\setcounter{page}{1}
\begin{multicols}{2}\begin{resourceindex}{method}\resource{M}{a\write16{CFIRST=\thepage.}}\Repeat{98}{\resource{M}{a}}\resource{M}{a\write16{CLAST=\thepage.}}\end{resourceindex}\end{multicols}]],
        expected = {"AFIRST=1.", "ALAST=2.", "BSECOND=1.", "BTHIRD=2.", "BLAST=2.", "CFIRST=1.", "CLAST=2."},
        absent = {"Warning:", "Overfull"}},
      -- The run-in block omits its heading under the key title row=false.
      {file = "classic-run-in-title-row.tex", outcome = "success",
        preamble = "\\usepackage{paideia}\n\\usepackage{scholia-classic}\n",
        body = [[\begin{hintbox}[title=Subject, title row=false]Factor.\end{hintbox}]],
        text = "Factor.", absent_text = {"Hint", "Subject"}, absent = "Warning:"},
      -- The skin of the items draws three markers, and names them for any other.
      {file = "classic-item-marker.tex", outcome = "error",
        preamble = "\\usepackage{paideia}\n\\usepackage{scholia-classic}\n"
          .. "\\newcounter{c}\\paideiaDeclareItem{x}{counter=c, marker=starred}\n",
        body = [[\begin{x}a\end{x}]],
        expected = {"The skin classic-numbering draws the markers", "circled, squared and parenthesized, not"}},
      -- The dotted line of a placeholder spans 3cm, 85.35826pt, unless the
      -- instance gives its width.
      {file = "classic-disclosure-width.tex", outcome = "success",
        preamble = "\\usepackage{paideia}\n\\usepackage{scholia-classic}\n",
        body = [[\setbox0\hbox{\answer{x}}W\the\wd0{} \setbox0\hbox{\answer[width=2cm]{x}}V\the\wd0]],
        text = {"W85.35826pt V56.9055pt"}, absent = "Warning:"},
    },
  }
end

-- The package scholia-classic works without the entry point scholia.
local function classic_entry_cases()
  return {
    name = "classic-entry",
    head = "\\documentclass{article}\n",
    texinputs = TREE,
    cases = {
      {file = "entry-classic.tex", outcome = "success", preamble = "\\usepackage{scholia-classic}\n",
        body = "\\begin{tipbox}[title=Units]Body.\\end{tipbox}\\tipmark\\tiptag\\tipbadge", text = {"Units", "Body."},
        absent = "Warning:"},
    },
  }
end

-- Under the class exam, the classic look draws the typed page, the questions
-- and the solutions of paideia beside those of the class.
local function classic_exam_cases()
  return {
    name = "classic-exam",
    head = "\\documentclass{exam}\n",
    texinputs = TREE,
    cases = {
      exam_case("exam-classic.tex", "\\usepackage{scholia-classic}\n", "paideiasolutionbox"),
    },
  }
end

-- Every feature of paideia in a presentation with the classic look.
local function classic_beamer_cases()
  return {
    name = "classic-beamer",
    head = "\\documentclass{beamer}\n",
    texinputs = TREE,
    cases = {
      -- The theme classic draws every form; its tables fit the frame.
      {file = "paideia-beamer-classic.tex", outcome = "success",
        preamble = "\\usepackage{paideia}\n\\usepackage{scholia-classic}\n",
        body = paideia_beamer_body, passes = 2,
        text = {"Limits", "Method M3 – Draw a graph", "Exercise 1 – Limits",
          "Approach 1 Ratio", "Grading Scale Method 2", "Notions N1", "Define a function."},
        expected = {"scholia-classic-page.tex", "scholia-classic-exercises.tex",
          "scholia-classic-columns.tex", "scholia-classic-run-in.tex",
          "scholia-classic-numbering.tex", "scholia-classic-grading.tex",
          "scholia-classic-tables.tex", "scholia-classic-disclosure.tex"},
        absent_text = "[Method", absent = {"Warning:", "Overfull"}},
      -- The packages leave the lists of Beamer as they are: a nested enumerate
      -- with an overlay typesets its numbers, over two slides.
      {file = "paideia-beamer-lists.tex", outcome = "success",
        preamble = "\\usepackage{paideia}\n\\usepackage{scholia-classic}\n",
        body = [[\begin{frame}{Numbered List}
  \begin{enumerate}
    \item First item.
    \item<2-> Second item.
    \item Third item, with a nested list:
      \begin{enumerate}
        \item nested first;
        \item nested second.
      \end{enumerate}
  \end{enumerate}
\end{frame}
\begin{frame}{Bulleted List}\begin{itemize}\item First bullet.\end{itemize}\end{frame}]],
        text = {"First item.", "Second item.", "nested second.", "First bullet."},
        expected = "3 pages,", absent = {"Warning:", "Overfull"}, passes = 2},
    },
  }
end

-- A planted module of the date 2020-01-01, which the preamble of a case writes
-- into the folder of its group; with "." first on the search path, the module
-- replaces the installed one in every later case of that group, so each
-- planted module has a group of its own. The expected message names
-- the minimum date of the table requirements of the build file.
local function older_module(name)
  return "\\begin{filecontents*}[overwrite]{" .. name .. ".sty}\n"
    .. "\\ProvidesPackage{" .. name .. "}[2020/01/01 v0.0.0 planted older module]\n"
    .. "\\end{filecontents*}\n"
end

-- The look stops at each required package that is older than its minimum
-- date; it tests paideia when paideia loads.
local function classic_requirement_group(required, planted, load)
  return {
    name = "classic-requirements-" .. required,
    head = "\\documentclass{article}\n",
    texinputs = ".:" .. TREE,
    cases = {
      {file = "older-" .. required .. ".tex", outcome = "error", preamble = older_module(planted) .. load,
        expected = "scholia-classic requires " .. required .. " of " .. requirements[required]},
    },
  }
end

return {
  groups = {classic_sequence_cases(), classic_resources_cases(), classic_pages_cases(), classic_exam_cases(),
    classic_exercises_cases(), classic_beamer_cases(), classic_entry_cases(),
    classic_requirement_group("semeia", "semeia-shapes", "\\usepackage{scholia-classic}\n"),
    classic_requirement_group("scholia", "scholia-blocks", "\\usepackage{scholia-classic}\n"),
    classic_requirement_group("paideia", "paideia", "\\usepackage{scholia-classic}\n\\usepackage{paideia}\n")},
}
