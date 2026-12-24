-- paideia/tests/cases.lua
-- The document cases of paideia, without a look. The cases of scholia-classic
-- reuse exam_case and paideia_beamer_body.
-- The build file passes TREE, the search path of the check tree of the package:
-- the folder that l3build check fills with the package, its requirements and
-- the files of tests/support.

local TREE = ...

-- The resource types of paideia, with the plain skin of the form resource tag.
-- The check tree of paideia holds no file of semeia: a type names its icon, and
-- loads nothing.
local resources_load = "\\usepackage{paideia}\n"

local function resources_case(file, preamble, body, text, absent_text)
  return {
    file = file,
    outcome = "success",
    preamble = resources_load .. (preamble or ""),
    body = body,
    text = text,
    absent_text = absent_text,
    absent = "Warning:",
  }
end

local function resources_error(file, preamble, body, expected)
  return {file = file, outcome = "error", preamble = preamble or resources_load, body = body,
    expected = expected}
end

local function resources_cases()
  return {
    name = "resources",
    head = "\\documentclass{article}\n",
    texinputs = TREE,
    cases = {
      -- The tag prints the label of the type, then the number, the title and
      -- the arrow that the keys give.
      resources_case("resources-plain.tex", nil,
        [[\paideiaresource{knowledge} \paideiaresource[number=M3, title=Draw a graph]{method}
\paideiaresource[arrow, number=2]{exercise}]],
        {"[Notions] [Method M3 (Draw a graph)]", "→ [Exercises 2]"}),
      -- The setup gives the default of a key, and an instance replaces it.
      resources_case("resources-setup.tex", [[\paideiasetup{resource/arrow=true}]],
        [[\paideiaresource{knowledge} \paideiaresource[arrow=false]{method}]],
        "→ [Notions] [Method]", "→ [Method]"),
      -- The setup replaces a label string, and the French table gives the
      -- labels in French.
      resources_case("resources-string.tex",
        [[\paideiasetup{strings/resource knowledge=Theory}]],
        [[\paideiaresource{knowledge}]], "[Theory]"),
      resources_case("resources-french.tex", [[\scholiasetup{strings/language=french}]],
        [[\paideiaresource{solution} \paideiaresource{diagnostic}]],
        "[Corrections] [Diagnostic individuel]"),
      -- A redeclared type takes its new label and keeps its place in the order
      -- of the types; a type of the document follows the eleven defaults.
      resources_case("resources-redeclare.tex",
        [[\scholiaDeclareStrings{paideia}{en}{resource guide=Study Guide, resource lab=Lab Sessions}
\paideiaDeclareResourceType{summary}{icon=clipboard-check, label=resource guide}
\paideiaDeclareResourceType{lab}{icon=cog}]],
        [[\paideiaresource{summary} \paideiaresource{lab}
\newcommand\type[1]{#1, }\scholiaMapEntries{resource type}{\type}]],
        {"[Study Guide] [Lab Sessions]",
          "knowledge, exercise, solution, selfcheck, method, assessment, summary, keypoint, research, "
            .. "presentation, diagnostic, lab,"}),
      -- The load key defaults=false omits the eleven types.
      resources_error("resources-no-defaults.tex", "\\usepackage[defaults=false]{paideia}\n",
        [[\paideiaresource{knowledge}]], "No resource type 'knowledge' is declared;"),
      resources_error("resources-unknown.tex", nil, [[\paideiaresource{lesson}]],
        "No resource type 'lesson' is declared;"),
      resources_error("resources-instance-key.tex", nil, [[\paideiaresource[points=2]{method}]],
        "The component 'resource' of the package"),
      resources_error("resources-type-key.tex",
        resources_load .. [[\paideiaDeclareResourceType{lab}{icon=cog, colour=red}]], nil,
        "The resource type 'lab' takes the keys icon and"),
      resources_error("resources-type-icon.tex",
        resources_load .. [[\paideiaDeclareResourceType{lab}{label=resource lab}]], nil,
        "The resource type 'lab' needs an icon:"),
      -- A type without an English label raises one error at \begin{document},
      -- also when the document never draws the type.
      resources_error("resources-type-label.tex",
        resources_load .. [[\paideiaDeclareResourceType{lab}{icon=cog}]], "Text.",
        {"The resource type 'lab' has no English label. Declare", "\\scholiaDeclareStrings{paideia}{en}{resource",
          "lab=<label>}."}),
    },
  }
end

-- The typed pages of paideia, with the plain skins and the page style of the
-- article adapter, which the core loads for the class article. The typed page
-- of the default body spans two pages, and a page of the document follows it.
local pages_body = [[\begin{typedpage}[type=knowledge, reference=ch1-n1, chapter=Functions,
    title=Limits]
First page.\newpage Second page.
\end{typedpage}
After the typed page.]]

local function pages_case(file, preamble, body, text, absent_text)
  return resources_case(file, preamble, body or pages_body, text, absent_text)
end

local function pages_cases()
  return {
    name = "pages",
    head = "\\documentclass{article}\n",
    texinputs = TREE,
    cases = {
      -- The banner prints the label of the type, the chapter and the title;
      -- the header prints the reference and the chapter, and the footer the
      -- metadata and the number of each page within the typed page. The page
      -- after the typed page takes the page style of the document again.
      pages_case("pages-plain.tex",
        [[\paideiasetup{typedpage/author=A. Teacher, typedpage/year=2026}]], nil,
        {"Ref.:", "ch1-n1", "Notions", "Functions", "Limits", "A. Teacher, 2026", "Page 1",
          "Page 2"},
        "Page 3"),
      -- headings=false omits the header and the footer.
      pages_case("pages-headings.tex", nil,
        [[\begin{typedpage}[type=knowledge, reference=ch1-n1, title=Limits, headings=false]
Body.
\end{typedpage}]],
        "Limits", {"Ref.:", "Page 1"}),
      -- The footer prints one value of the metadata without a comma.
      pages_case("pages-metadata.tex", [[\paideiasetup{typedpage/author=A. Teacher}]], nil,
        "A. Teacher", "A. Teacher,"),
      -- The French table gives the label and the words of the header.
      pages_case("pages-french.tex",
        "\\usepackage[T1]{fontenc}\n\\scholiasetup{strings/language=french}\n",
        [[\begin{typedpage}[type=summary, reference=ch1-s1, title=Bilan]
Corps.
\end{typedpage}]],
        {"Réf.:", "Sommaire", "Page 1"}),
      -- The document may set its own pages with fancyhdr, which the adapter
      -- does not load; a typed page keeps its header, and the pages of the
      -- document keep theirs.
      pages_case("pages-fancyhdr.tex",
        "\\usepackage{fancyhdr}\n\\pagestyle{fancy}\n\\fancyhead[L]{Own header}\n", nil,
        {"Own header", "Ref.: ch1-n1", "Page 2"}, "Page 3"),
      -- A header higher than \headheight raises a warning that names it.
      {file = "pages-height.tex", outcome = "success",
        preamble = resources_load .. "\\setlength{\\headheight}{5pt}\n",
        body = [[\begin{typedpage}[type=knowledge, reference=ch1-n1]a\end{typedpage}]],
        expected = "The header of the typed page is", absent = "fancyhdr.sty"},
      -- A taken name raises an error that names the renaming key, and the key
      -- gives a free name.
      resources_error("pages-taken.tex", resources_load .. [[\newenvironment{typedpage}{}{}]], nil,
        {"The name 'typedpage' of the typed page is", "already taken. Rename it with the key",
          "typedpage/name of the setup of 'paideia'."}),
      pages_case("pages-renamed.tex", [[\paideiasetup{typedpage/name=sheet}]],
        [[\begin{sheet}[type=summary, title=T]x\end{sheet}]], "Summary"),
      resources_error("pages-no-type.tex", nil,
        [[\begin{typedpage}[reference=ch1-n1] Body. \end{typedpage}]],
        "A typed page needs a resource type:"),
      resources_error("pages-unknown-type.tex", nil,
        [[\begin{typedpage}[type=lesson] Body. \end{typedpage}]],
        "No resource type 'lesson' is declared;"),
      resources_error("pages-key.tex", nil,
        [[\begin{typedpage}[type=knowledge, topic=Limits] Body. \end{typedpage}]],
        "The component 'typedpage' of the package"),
    },
  }
end

-- The class exam defines \lhead, the environment solutionbox and, within its
-- own questions, \question. paideia loads, names its block of solutions with a
-- free name, and sets a typed page, its questions and its solutions beside
-- those of the class. #name is the name of the block, and the
-- setup gives it when the document replaces the name of the adapter.
local function exam_case(file, look, name, setup)
  return {
    file = file,
    outcome = "success",
    preamble = "\\usepackage{paideia}\n" .. look .. (setup or "") .. "\\printanswers\n",
    body = [[\begin{typedpage}[type=assessment, reference=ch1-a1, chapter=Functions, title=Limits]
\begin{exercisebox}\question First item.\end{exercisebox}
\begin{]] .. name .. [[}The answer.\end{]] .. name .. [[}
\end{typedpage}
\begin{questions}\question[5] Second item.\begin{solutionbox}{2cm}The box of the class.\end{solutionbox}\end{questions}]],
    text = {"Ref.: ch1-a1", "Limits", "First item.", "The answer.", "Page 1", "(5 points) Second item.",
      "Solution: The box of the class."},
    absent = "Warning:",
    passes = 2,
  }
end

local function exam_cases()
  return {
    name = "exam",
    head = "\\documentclass{exam}\n",
    texinputs = TREE,
    cases = {
      exam_case("exam-plain.tex", "", "paideiasolutionbox"),
      exam_case("exam-renamed.tex", "", "answerbox", "\\paideiasetup{solution/block name=answerbox}\n"),
      -- The name of the class stays taken when the document asks for it.
      {file = "exam-name-taken.tex", outcome = "error", body = "x",
        preamble = "\\usepackage{paideia}\n\\paideiasetup{solution/block name=solutionbox}\n",
        expected = "solution/block name"},
    },
  }
end

-- The exercises of paideia, with the plain skins. The default body holds an
-- exercise of each kind, with and without a level, and two solutions, which
-- follow the numbering of the exercises unless the key number gives it.
local exercises_body = [=[\begin{exercisebox}[title=Limits, kind=guided]a\end{exercisebox}
\begin{exercisebox}[level=2]b\end{exercisebox}
\begin{exercisebox}[kind=modeling, level=0]c\end{exercisebox}
\begin{solutionbox}[title=Limits]d\end{solutionbox}
\begin{solutionbox}[number=1]e\end{solutionbox}
\exercisemark[level=1]]=]

local function exercises_case(file, preamble, body, text, absent_text)
  return resources_case(file, preamble, body or exercises_body, text, absent_text)
end

-- The blocks exercisebox and solutionbox leave the names of xsim free, in
-- either load order. xsim writes the properties of its exercises to the
-- auxiliary file and warns until a second pass reads them.
local function exercises_xsim(file, preamble)
  local case = {
    file = file,
    outcome = "success",
    preamble = preamble,
    body = [[\begin{exercisebox}a\end{exercisebox}\begin{solutionbox}b\end{solutionbox}]],
    text = {"Exercise 1. a", "Exercise 2. b"},
    absent = "Warning:",
    passes = 2,
  }
  return case
end

-- The plain heading breaks like the words of a paragraph, so a heading longer
-- than the line or than a column raises no overfull box.
local function exercises_long_heading()
  local case = exercises_case("exercises-long-heading.tex", nil, [=[
\begin{exercisebox}[title=An exercise with a title long enough to break the heading across two lines, level=3]a\end{exercisebox}
\begin{incolumns}\begin{exercisebox}[title=A heading much wider than the column that holds it]b\end{exercisebox}\end{incolumns}]=],
    {"Exercise 1 (An exercise with a title", "Exercise 2 (A heading much wider"})
  case.absent = {"Warning:", "Overfull"}
  return case
end

-- A document declares its own items on the item mechanism, as the steps of a
-- method with nested substeps numbered in capital roman numerals.
local exercises_items_declared = [[\newcounter{step}
\paideiaDeclareItem{step}{counter=step, marker=squared}
\newcounter{substep}
\paideiaDeclareItem{substep}{counter=substep, marker=parenthesized, parent=step, numbering=Roman}
]]

-- The field joined tells a skin that a nested item directly follows the opening
-- of its parent, also after a label, whose anchor and spaces leave the line
-- unchanged. The labels need a second pass.
local function exercises_joined()
  local case = exercises_case("exercises-items-joined.tex", [[\usepackage{hyperref}
\scholiaDeclareSkin{probe}{}
\scholiaDeclareSkinForm{probe}{item}{begin={\leavevmode(\scholiaField{joined})}, end={\par}}
\paideiasetup{question/skin=probe, subquestion/skin=probe}
]],
    [[\question\label{q} \subquestion\label{p} A.\subquestion B.\question Text.\subquestion C.]],
    "(false)(true)A.(false)B.(false)Text.(false)C.")
  case.passes = 2
  return case
end

local function exercises_cases()
  return {
    name = "exercises",
    head = "\\documentclass{article}\n",
    texinputs = TREE,
    cases = {
      -- The plain heading prints the label, the number, the title and one
      -- star per level; level 0 prints no star.
      exercises_case("exercises-plain.tex", nil, nil,
        {"Exercise 1 (Limits). a", "Exercise 2 ⋆⋆. b", "Exercise 3. c", "Exercise 4 (Limits). d",
          "Exercise 1. e", "Exercise 5 ⋆"}),
      -- The French table gives the label.
      exercises_case("exercises-french.tex",
        "\\usepackage[T1]{fontenc}\n\\scholiasetup{strings/language=french}\n",
        [[\begin{exercisebox}a\end{exercisebox}]], "Exercice 1. a"),
      -- A document declares a further kind with the command of the core.
      exercises_case("exercises-kind.tex", [[\scholiaDeclareEntry{exercise kind}{project}{icon=rocket}]],
        [[\begin{exercisebox}[kind=project]a\end{exercisebox}]], "Exercise 1. a"),
      -- The column layout sets its content in columns, under a name that the
      -- setup renames.
      exercises_case("exercises-columns.tex", [[\paideiasetup{columns/name=cols}]],
        [[\begin{cols}[columns=3, rule]\begin{exercisebox}a\end{exercisebox}\end{cols}]],
        "Exercise 1. a"),
      -- The approaches restart at each solution, also at a solution numbered
      -- by the key number, which leaves the counter of the exercises
      -- unchanged; the hint prints its label before its body.
      exercises_case("exercises-approach.tex", nil, [=[
\begin{solutionbox}\approachmark[title=A]\approachmark[title=B]\end{solutionbox}
\begin{solutionbox}[number=5]\approachmark[title=C]\end{solutionbox}
\begin{solutionbox}\approachmark[title=D]\end{solutionbox}
\begin{hintbox}h\end{hintbox}]=],
        {"Exercise 1. Approach 1 (A) Approach 2 (B)", "Exercise 5. Approach 1 (C)",
          "Exercise 2. Approach 1 (D)", "Hint. h"}),
      exercises_case("exercises-french-approach.tex",
        "\\usepackage[T1]{fontenc}\n\\scholiasetup{strings/language=french}\n",
        [[\approachmark\begin{hintbox}h\end{hintbox}]], {"Approche 1", "Indication. h"}),
      -- The questions restart at each exercise and each solution, and a
      -- question called bare within a block leaves the block its record, so
      -- the block closes. The subquestions are lettered; the approaches
      -- restart at each question and each subquestion; the key statement
      -- prints the statement before the answer. pdftotext reads the numbers
      -- of the first lines as a column, so the fragments start lower.
      exercises_case("exercises-items.tex", nil, [=[
\begin{question}First question.\end{question}
\begin{question}\begin{subquestion}First part.\end{subquestion}\begin{subquestion}Second part.\end{subquestion}\end{question}
\begin{exercisebox}\question Bare question. \question Next question.\end{exercisebox}
\begin{solutionbox}\question[statement=The statement.]The answer.\end{solutionbox}
\begin{solutionbox}\question\approachmark\approachmark\subquestion\approachmark\question\approachmark\end{solutionbox}]=],
        {"a. First part. b. Second part.", "Exercise 1. 1. Bare question. 2. Next question.",
          "Exercise 2. 1. The statement. The answer.",
          "Exercise 3. 1. Approach 1 Approach 2 a. Approach 1 2. Approach 1"}),
      exercises_case("exercises-declared-items.tex", exercises_items_declared,
        [[\begin{step}[title=Title]Step text.\begin{substep}Substep text.\end{substep}\end{step}]],
        "1. Title Step text. I. Substep text."),
      exercises_joined(),
      -- The setup renames an item whose name is taken.
      exercises_case("exercises-items-renamed.tex",
        "\\newcommand{\\question}{}\n\\paideiasetup{question/name=exquestion}\n",
        [[\begin{exquestion}Renamed question.\end{exquestion}]],
        "1. Renamed question."),
      -- The plain skins of grading: the grade box prints its label and its
      -- title, a line of the scale its label and its points, the points of a
      -- question close its line in brackets, and the rubric, here renamed,
      -- prints its header and its criteria. pdftotext reads the cells of a
      -- table column by column.
      exercises_case("grading.tex", "\\paideiasetup{rubric/name=grille}\n", [=[
\begin{gradebox}[title=Exercise 1]\gradeitem{Question 1}{2 points}\gradetotal{2 points}\end{gradebox}
\begin{exercisebox}\question Solve. \gradepoints{1,5 pt}\end{exercisebox}
\begin{grille}\criterion{1.a}{The definition is stated.}{1}\criterion{1.b}{The method is named.}{2}\end{grille}]=],
        {"Grading Scale (Exercise 1).", "Question 1 Total 2 points 2 points", "Solve.", "[1,5 pt]",
          "Success Criteria The definition is stated. The method is named."}),
      -- A title and a group row longer than the line wrap in every table. The text
      -- is set once, so that a counter in it steps once.
      {file = "table-wrap.tex", outcome = "success",
        preamble = "\\usepackage{paideia}\n\\newcounter{probe}\n",
        body = [[\begin{rubric}[title={\stepcounter{probe}Competencies of the chapter on functions, their images, their antecedents, their graphs and their equations}]\criterion{1}{a}{1}\end{rubric}
\begin{competencies}[title={\stepcounter{probe}Competencies of the chapter on functions, their images, their antecedents, their graphs and their equations}]
\competencygroup{\stepcounter{probe}Competencies of the chapter on functions, their images, their antecedents, their graphs and their equations}\competency{b}{c}\end{competencies}
\begin{resourceindex}[title={\stepcounter{probe}Competencies of the chapter on functions, their images, their antecedents, their graphs and their equations}]{method}\resource{M1}{a}\end{resourceindex}
\typeout{PROBE=\arabic{probe}.}]],
        expected = "PROBE=4.",
        absent = {"Warning:", "Overfull"}},
      -- No page breaks after a title, a header or a group row. The space above
      -- leaves room for the title and the header of the first table, for the title
      -- of the second one and of the index, and for the group row of the grid.
      {file = "table-foot.tex", outcome = "success",
        preamble = "\\usepackage{paideia}\n",
        body = [[\clearpage\setcounter{page}{1}\vspace*{\dimexpr\textheight-62pt\relax}x\par
\begin{rubric}[title={T\write16{ATITLE=\thepage.}}]\criterion{a\write16{AROW=\thepage.}}{b}{1}\end{rubric}
\clearpage\setcounter{page}{1}\vspace*{\dimexpr\textheight-50pt\relax}x\par
\begin{rubric}[title={T\write16{BTITLE=\thepage.}}]\criterion{a\write16{BROW=\thepage.}}{b}{1}\end{rubric}
\clearpage\setcounter{page}{1}\vspace*{\dimexpr\textheight-86pt\relax}x\par
\begin{competencies}\competency{a}{b}\competency{a}{b}\competencygroup{G\write16{CGROUP=\thepage.}}\competency{a\write16{CROW=\thepage.}}{b}\end{competencies}
\clearpage\setcounter{page}{1}\vspace*{\dimexpr\textheight-50pt\relax}x\par
\begin{resourceindex}[title={T\write16{DTITLE=\thepage.}}]{method}\resource{M1}{a\write16{DROW=\thepage.}}\end{resourceindex}]],
        expected = {"ATITLE=2.", "AROW=2.", "BTITLE=2.", "BROW=2.", "CGROUP=2.", "CROW=2.", "DTITLE=2.", "DROW=2."},
        absent = {"ATITLE=1.", "BTITLE=1.", "CGROUP=1.", "DTITLE=1.", "Warning:"}},
      -- The label column of a rubric widens to the word Question of its header in
      -- a column of half a page.
      {file = "table-narrow.tex", outcome = "success",
        preamble = "\\usepackage{paideia}\n",
        body = [[\begin{incolumns}\begin{rubric}\criterion{1}{a}{1}\criterion{2}{b}{1}\end{rubric}\end{incolumns}]],
        absent = {"Warning:", "Overfull"}},
      -- Every table breaks between its rows in two columns, in incolumns and in
      -- multicols. A float in the column of a table keeps its place.
      {file = "table-columns.tex", outcome = "success",
        preamble = "\\usepackage{paideia}\n\\usepackage{multicol}\\ExplSyntaxOn\\cs_new_eq:NN\\Repeat\\prg_replicate:nn\\ExplSyntaxOff\n\\AtBeginDocument{\\twocolumn}\n",
        body = [[x\begin{figure}[t]\rule{1cm}{5cm}\end{figure}y\par
\begin{rubric}[title=T]\criterion{a\write16{AFIRST=\thepage.}}{b}{1}\Repeat{98}{\criterion{a}{b}{1}}\criterion{a\write16{ALAST=\thepage.}}{b}{1}\end{rubric}
z\begin{figure}[t]\rule{1cm}{5cm}\end{figure}\Repeat{900}{word }
\onecolumn\setcounter{page}{1}
\begin{incolumns}\begin{competencies}\competencygroup{G\write16{BFIRST=\thepage.}}\Repeat{98}{\competency{a}{b}}\competency{a\write16{BLAST=\thepage.}}{b}\end{competencies}\end{incolumns}
\clearpage\setcounter{page}{1}
\begin{multicols}{2}\begin{resourceindex}{method}\resource{M}{a\write16{CFIRST=\thepage.}}\Repeat{98}{\resource{M}{a}}\resource{M}{a\write16{CLAST=\thepage.}}\end{resourceindex}\end{multicols}]],
        expected = {"AFIRST=1.", "ALAST=2.", "BFIRST=1.", "BLAST=2.", "CFIRST=1.", "CLAST=2."},
        absent = {"Warning:", "Overfull \\vbox"}},
      -- The French table gives the label of the grade box and the words of
      -- the tables.
      -- The plain skin of the competency grid prints its header, its group
      -- rows and its competencies after an empty square, and the setup renames
      -- the environment; the French table gives the words of its header.
      exercises_case("competencies.tex", "\\paideiasetup{competencies/name=skillgrid}\n", [=[
\begin{skillgrid}\competencygroup{1. Functions}\competency{Define a function.}{N1}\end{skillgrid}]=],
        {"Competency 1. Functions □ Define a function.", "Resources N1"}),
      exercises_case("competencies-french.tex",
        "\\usepackage[T1]{fontenc}\n\\scholiasetup{strings/language=french}\n",
        [[\begin{competencies}\competency{a}{b}\end{competencies}]],
        {"Compétence", "Ressources à consulter"}),
      -- The plain skin of the resource index prints the label of the type as
      -- its title, then the number and the title of each resource; the key
      -- title replaces the label, and the setup renames the environment.
      exercises_case("resource-index.tex", "\\paideiasetup{resource index/name=resources}\n", [=[
\begin{resources}{knowledge}\resource{N1}{Functions}\resource{N2}{Graphs}\end{resources}
\begin{resources}[title=Methods to know]{method}\resource{M1}{Images}\end{resources}]=],
        {"Notions N1 N2 Functions Graphs", "Methods to know M1 Images"}, "Method M1"),
      exercises_case("grading-french.tex",
        "\\usepackage[T1]{fontenc}\n\\scholiasetup{strings/language=french}\n",
        [[\begin{gradebox}\gradetotal{2 pts}\end{gradebox}\begin{rubric}\criterion{1.a}{a}{1}\end{rubric}]],
        {"Barème.", "Critères de réussite", "__/1"}),
      -- The disclosure prints a placeholder under the default policy blank,
      -- and the answer under the policy shown of the setup; an instance with
      -- policy=blank keeps its placeholder. pdftotext reads an underlined
      -- line as a gap.
      exercises_case("disclosure-blank.tex", nil, [[a \answer[width=2cm]{Paris} b \answer[placeholder=dots, count=2]{42} c \answer[placeholder=dots, count=2, policy=blank]{} d]],
        {"a b ...... c ...... d"}, "Paris"),
      exercises_case("disclosure-shown.tex", "\\paideiasetup{disclosure/policy=shown}\n", [[a \answer[width=2cm]{Paris} b \answer[placeholder=dots, count=2]{42} c \answer[placeholder=dots, count=2, policy=blank]{} d]],
        {"a Paris b 42 c . . . . . . d"}),
      -- A build that defines \ForceSolutions prints the answers over the
      -- default of the document, not over the key of an instance.
      {
        file = "disclosure-force.tex",
        outcome = "success",
        preamble = "\\def\\ForceSolutions{}\n" .. resources_load .. "\\paideiasetup{disclosure/policy=blank}\n",
        body = [[a \answer[width=2cm]{Paris} b \answer[placeholder=dots, count=2]{42} c \answer[placeholder=dots, count=2, policy=blank]{} d]],
        text = {"a Paris b 42 c . . . . . . d"},
        absent = "Warning:",
      },
      exercises_case("disclosure-renamed.tex",
        "\\newcommand{\\answer}{}\n\\paideiasetup{disclosure/name=reponse}\n",
        [[a \reponse[policy=shown]{Paris} b]], {"a Paris b"}),
      -- The line of a placeholder spans 3cm, 85.35826pt, unless the instance
      -- gives its width.
      exercises_case("disclosure-width.tex", nil,
        [[\setbox0\hbox{\answer{x}}W\the\wd0{} \setbox0\hbox{\answer[width=2cm]{x}}V\the\wd0]],
        {"W85.35826pt V56.9055pt"}),
      -- In a presentation, each policy prints as in an article. The class
      -- beamer defines the environment solution, which the block solutionbox
      -- leaves free. Beamer rewrites its outline file, hence the second pass.
      {
        file = "disclosure-beamer.tex",
        outcome = "success",
        class = "beamer",
        preamble = resources_load,
        body = [[\begin{frame}
a \answer[width=2cm]{Paris} b \answer[placeholder=dots, count=2]{42} c
\paideiasetup{disclosure/policy=shown}
e \answer[width=2cm]{Paris} f \answer[placeholder=dots, count=2]{42} g
\end{frame}]],
        text = {"b . . . . . . c e Paris f 42 g"},
        absent_text = "a Paris",
        absent = "Warning:",
        passes = 2,
      },
      resources_error("exercises-unknown-kind.tex", nil,
        [[\begin{exercisebox}[kind=easy]a\end{exercisebox}]], "No exercise kind 'easy' is declared;"),
      resources_error("exercises-level.tex", nil,
        [[\begin{exercisebox}[level=two]a\end{exercisebox}]],
        {"The key level of an exercise takes a whole number,", "not 'two'."}),
      -- The name check of the items, and the checks of an item declaration.
      resources_error("exercises-item-taken.tex", resources_load .. "\\newcommand{\\question}{}\n", nil,
        {"The name 'question' of the item 'question' is", "already taken. Rename it with the key",
          "question/name of the setup of 'paideia'."}),
      resources_error("exercises-item-exists.tex",
        resources_load .. "\\paideiaDeclareItem{question}{counter=paideia-question, marker=circled}\n",
        nil, "The item 'question' is already declared."),
      resources_error("exercises-item-key.tex",
        resources_load .. "\\newcounter{c}\\paideiaDeclareItem{x}{counter=c, marker=m, colour=red}\n",
        nil, {"The item 'x' takes the keys counter, marker, parent", "and numbering, not 'colour'."}),
      resources_error("exercises-item-marker.tex",
        resources_load .. "\\newcounter{c}\\paideiaDeclareItem{x}{counter=c}\n",
        nil, "The item 'x' needs a marker: write marker=<marker>."),
      resources_error("exercises-item-parent.tex",
        resources_load .. "\\newcounter{c}\\paideiaDeclareItem{x}{counter=c, marker=m, parent=y}\n",
        nil, "The parent 'y' of the item 'x' is not a declared"),
      resources_error("exercises-item-nested.tex",
        resources_load .. "\\newcounter{c}\\paideiaDeclareItem{x}{counter=c, marker=m, parent=subquestion}\n",
        nil, {"The item 'x' cannot nest in 'subquestion', which", "nests in another item."}),
      resources_error("exercises-item-numbering.tex",
        resources_load .. "\\newcounter{c}\\paideiaDeclareItem{x}{counter=c, marker=m, numbering=greek}\n",
        nil, {"The key numbering of the item 'x' takes arabic, alph,", "Alph, roman or Roman, not 'greek'."}),
      resources_error("exercises-columns-taken.tex",
        resources_load .. [[\newenvironment{incolumns}{}{}]], nil,
        {"The name 'incolumns' of the column layout is", "already taken. Rename it with the key",
          "columns/name of the setup of 'paideia'."}),
      resources_error("disclosure-name-taken.tex", resources_load .. "\\newcommand{\\answer}{}\n", nil,
        {"The name 'answer' of the disclosure command is", "already taken. Rename it with the key", "disclosure/name of the setup of 'paideia'."}),
      resources_error("disclosure-policy.tex", nil, [[\answer[policy=hidden]{x}]],
        {"The key policy of the disclosure takes blank or", "shown, not 'hidden'."}),
      resources_error("disclosure-placeholder.tex", nil, [[\answer[placeholder=box]{x}]],
        {"The key placeholder of the disclosure takes line or", "dots, not 'box'."}),
      resources_error("grading-rubric-taken.tex",
        resources_load .. [[\newenvironment{rubric}{}{}]], nil,
        {"The name 'rubric' of the rubric is already", "taken. Rename it with the key rubric/name of",
          "the setup of 'paideia'."}),
      resources_error("grading-points-taken.tex", resources_load .. "\\newcommand{\\gradepoints}{}\n", nil,
        {"The name 'gradepoints' of the points command is", "points/name of the setup of 'paideia'."}),
      resources_error("grading-item-taken.tex", resources_load .. "\\newcommand{\\gradeitem}{}\n", nil,
        {"The name 'gradeitem' of the line of the scale is", "scale/item name of the setup of 'paideia'."}),
      resources_error("grading-total-taken.tex", resources_load .. "\\newcommand{\\gradetotal}{}\n", nil,
        {"The name 'gradetotal' of the total of the scale", "scale/total name of the setup of 'paideia'."}),
      resources_error("grading-rubric-late.tex", nil, [[\paideiasetup{rubric/name=grille}]],
        {"The key rubric/name belongs to the preamble: the", "name is defined at \\begin{document}."}),
      resources_error("exercises-item-late.tex", nil, [[\paideiasetup{question/name=exquestion}]],
        "The key question/name belongs to the preamble:"),
      exercises_case("grading-renamed.tex",
        "\\paideiasetup{points/name=worth, scale/item name=scaleline, scale/total name=scaletotal}\n",
        [[\begin{gradebox}\scaleline{Method}{2}\scaletotal{7}\end{gradebox}Solve. \worth{1 pt}]],
        {"Method", "7", "[1 pt]"}),
      resources_error("competencies-taken.tex",
        resources_load .. [[\newenvironment{competencies}{}{}]], nil,
        {"The name 'competencies' of the competency grid", "is already taken. Rename it with the key", "competencies/name of the setup of 'paideia'."}),
      resources_error("resource-index-taken.tex",
        resources_load .. [[\newenvironment{resourceindex}{}{}]], nil,
        {"The name 'resourceindex' of the resource index", "is already taken. Rename it with the key", "resource index/name of the setup of 'paideia'."}),
      resources_error("resource-index-unknown.tex", nil,
        [[\begin{resourceindex}{lesson}\resource{L1}{x}\end{resourceindex}]],
        "No resource type 'lesson' is declared;"),
      -- A taken block name raises an error that names the renaming key, and
      -- the key block name gives a free name.
      resources_error("exercises-block-taken.tex", resources_load .. "\\newenvironment{exercisebox}{}{}\n", nil,
        {"The name 'exercisebox' of the block form of the", "role 'exercise' is already taken. Rename it",
          "with the key exercise/block name of the setup"}),
      exercises_case("exercises-renamed.tex",
        "\\paideiasetup{exercise/block name=task, solution/block name=answers}\n",
        [[\begin{task}a\end{task}\begin{answers}b\end{answers}]], {"Exercise 1. a", "Exercise 2. b"}),
      exercises_xsim("exercises-xsim-before.tex", "\\usepackage{xsim}\n" .. resources_load),
      exercises_xsim("exercises-xsim-after.tex", resources_load .. "\\usepackage{xsim}\n"),
      exercises_long_heading(),
    },
  }
end

-- Every feature of paideia in a presentation, with the plain skins here and
-- with scholia-classic in its own cases: a frame holds a typed page, a resource tag and an
-- index, an exercise with an item and a hint, a solution with an approach,
-- columns, the grading scale, points and a rubric, a competency grid and the
-- placeholders of answers. The default sans-serif font of beamer has no bold
-- italic, so a heading that set one would print a font warning, and a frame
-- is narrower than an article, so a table of fixed widths would overflow it.
-- Beamer rewrites its outline file, hence the second pass.
local paideia_beamer_body = [[\begin{frame}
\begin{typedpage}[type=knowledge, reference=ch1-n1, chapter=Functions, title=Limits]
Body.
\end{typedpage}
\end{frame}
\begin{frame}
See \paideiaresource[number=M3, title=Draw a graph]{method}.
\begin{resourceindex}{method}\resource{M1}{Compute an image}\end{resourceindex}
\end{frame}
\begin{frame}
\begin{exercisebox}[title=Limits, kind=guided, level=2]
\question[statement=The statement.]Text.
\end{exercisebox}
\begin{hintbox}A hint.\end{hintbox}
\end{frame}
\begin{frame}
\begin{solutionbox}[number=1]\approachmark[title=Ratio] The answer.\end{solutionbox}
\begin{incolumns}[rule]a\par b\end{incolumns}
\end{frame}
\begin{frame}
\begin{gradebox}\gradeitem{Method}{2}\end{gradebox}
Solve. \gradepoints{1 pt}
\begin{rubric}\criterion{1.a}{c}{1}\end{rubric}
\end{frame}
\begin{frame}
\begin{competencies}\competencygroup{Functions}\competency{Define a function.}{\paideiaresource[number=N1]{knowledge}}\end{competencies}
\end{frame}
\begin{frame}
a \answer[width=2cm]{Paris} b \answer[placeholder=dots, count=2]{42} c
\end{frame}]]

local function paideia_beamer_cases()
  return {
    name = "paideia-beamer",
    head = "\\documentclass{beamer}\n",
    texinputs = TREE,
    cases = {
      -- The plain skins print brackets and parentheses, and no dash.
      {file = "paideia-beamer-plain.tex", outcome = "success",
        preamble = "\\usepackage{paideia}\n", body = paideia_beamer_body, passes = 2,
        text = {"Limits", "[Method M3 (Draw a graph)]", "Exercise 1 (Limits)",
          "Approach 1 (Ratio)", "[Notions N1]", "Define a function."},
        absent_text = "–", absent = {"Warning:", "Overfull"}},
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

-- A module of paideia loaded alone stops at its requirement of an older scholia.
local function requirement_cases()
  return {
    name = "requirements",
    head = "\\documentclass{article}\n",
    texinputs = ".:" .. TREE,
    cases = {
      {file = "older-scholia.tex", outcome = "error",
        preamble = older_module("scholia-blocks") .. "\\usepackage{paideia-grading}\n",
        expected = "paideia requires scholia of " .. requirements.scholia},
    },
  }
end

return {
  groups = {resources_cases(), pages_cases(), exam_cases(), exercises_cases(), paideia_beamer_cases(),
    requirement_cases()},
  exam_case = exam_case,
  paideia_beamer_body = paideia_beamer_body,
}
