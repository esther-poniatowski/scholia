# Migration to the four packages

This guide migrates a maintained document from `\usepackage{scholia}` to the packages `semeia`, `scholia`, `scholia-classic` and `paideia`. With `scholia-classic`, the migrated document keeps the rendering of its blocks, marks and sequences.

> [!WARNING] Unpublished release
> The release that introduces the four packages is not yet published.

## Prerequisites

The migration starts from three states:

- the document compiles with the single package `scholia` at one of the commits `8128c09` to `4121fd4` of the Scholia repository; these commits differ only in the banner of the Beamer headline;
- the document has been built with that commit into a PDF, kept for the comparison of step 5;
- the four packages are installed, and for a presentation the package SlateFlow as well, whose installation is described in its README.

A historical document need not migrate. The build of a document that does not migrate must keep its commit of the single package, for example through a Git submodule fixed at that commit.

## Terms

The new packages name five concepts not exposed by the former commands:

- **role:** the meaning of a block, such as `warning`, `definition` or `exercise`; each role produces the block `<role>box` and the mark `\<role>mark`;
- **skin:** the drawing of a block, a mark or another form; one skin can be selected for one instance by the key `skin`, such as `skin=classic-run-in`;
- **look:** a package that assigns a skin to each form, such as `scholia-classic`; without a look, each block prints the label of its role, without colour, frame or icon;
- **icon name:** a name registered in the package `semeia`, such as the name of each icon of the former icon set, which replaces an icon file name;
- **engine group:** the key `engine/<engine>={…}`, which passes options to one drawing engine, such as `engine/tcolorbox` or `engine/tikz`.

A look of Scholia differs from a Beamer theme. Beamer themes, such as those of the package SlateFlow, set the frames of a presentation and assign no skin.

## Step 1: replace the loading lines

Each group of features is provided by one loading line, so a line should be kept in the preamble only when its features are used by the document:

| Features used by the document | Loading line |
| --- | --- |
| blocks and marks of the roles `error`, `example`, `idea`, `instruction`, `method`, `objective`, `question`, `remark`, `summary`, `tip` and `warning` | `\usepackage{scholia}` |
| the current look | `\usepackage{scholia-classic}` |
| blocks and marks of the roles `definition`, `theorem`, `proof` and `notation` | `\usepackage{scholia-math}` |
| teaching features: exercises, solutions, approach marks, typed pages, resource tags, grading, answers, the items `question` and `subquestion` | `\usepackage{paideia}`, which also loads the package `scholia` |
| the session list and the outline diagram | `\usepackage{scholia-sequence}`; the session list of a deck must be declared as the sequence `course` with `\scholiaDeclareSequence{course}{form=list}` |
| icons drawn by the document itself, without blocks | `\usepackage{semeia-icons}` |
| inline arrows and halos | `\usepackage{semeia-shapes}` |

These lines are also named in the report of the dry run of step 2. The lines that replace each loading line of the former package are listed there, chosen from the names used in the rewritten files. The lines that replace the options `english`, `french` and `solutions` are also given there. The dry run leaves every file unchanged, so it can be run by the author before this step.

A loading line of the package `scholia` is read by the rewrite script of step 2 as one of the former package when the line or its document meets one of these conditions:

- the line holds an option;
- the line holds a path;
- the document loads none of the packages absent from the former package, such as `scholia-classic` and `paideia`.

Under the third condition, a migrated document keeps the report on its loading line when it loads the package `scholia` alone, or with the module `scholia-math` alone.

If a preamble loads the former package by a path, such as `\usepackage{common/scholia/scholia}`, it must load each new package by its bare name from an installed tree. The packages connect through hooks, and a hook matches a bare name only. The package `scholia-classic` may load before or after the other packages. The loading line of each package must precede its setup command.

The load-time options of the former package `scholia` disappear:

| Former option | Replacement |
| --- | --- |
| `english`, `french` | the language of the package `babel` or `polyglossia`, loaded by the preamble; it can be overridden by the key `language` of the command `\scholiasetup`, and defaults to English when neither is set |
| `solutions` | `\paideiasetup{disclosure/policy=shown}`; the solutions are still shown by a command `\ForceSolutions` defined before loading |
| `interactive` | none: the option disappears with its clickable reveal; a placeholder or the answer is printed by the command `\answer`, as selected by the values `blank` and `shown` of its key `policy` |
| `beamer` | none: the class `beamer` is detected by the packages |
| `noicons` | none; the document must omit `\usepackage{scholia-classic}` |
| `minimal`, `draft` | none |

The change is shown in the following preamble of an exercise sheet:

```latex
% Before
\usepackage[french,solutions]{scholia}

% After
\usepackage[french]{babel}
\usepackage{paideia}
\usepackage{scholia-classic}
\paideiasetup{disclosure/policy=shown}
```

Under the class `exam`, the solution block of the package `paideia` is named `paideiasolutionbox` instead of `solutionbox`, because that class defines an environment `solutionbox` with a height as its argument. When a document moves to `exam` and keeps the name `solutionbox`, the build stops with the error `Missing number`. Rename each such block, or set another name with the key `solution/block name` of the command `\paideiasetup`.

One more key is required in two cases:

- If the preamble also loads a package of exam sheets that defines a command `\answer`, the name `\answer` is taken. A free name must be selected by the renaming key `disclosure/name` of the command `\paideiasetup`.
- If the document loads a second look besides `scholia-classic`, the looks must be listed, the preferred one first, in the key `theme` of the command `\scholiasetup`. Without that key, Scholia raises an error at `\begin{document}`.

## Step 2: run the rewrite script

Each renamed command, environment and key is replaced by the rewrite script `scholia-rewrite`, in the preamble and in the body. Each typed page is also closed by the script before the next page or the end of the document. The renamed commands, environments and keys are listed with their replacements in the tables below.

The script stands in the folder `scholia/scripts/` of the Scholia repository, and runs with `texlua`, the Lua interpreter of LuaTeX. The script takes the main file of one or several documents, and follows each local file loaded with `\input`, `\include`, `\usepackage` or `\RequirePackage`. A file read by several documents is rewritten once. The author should rewrite the documents in this order:

1. Start with a dry run, which prints the diff of the changes on the standard output and the report on the standard error, and leaves every file unchanged:

   ```sh
   texlua <repository>/scholia/scripts/scholia-rewrite sheet.tex slides.tex
   ```

2. Apply the changes to the files with the option `--write` of the same command, which also prints the report.
3. Resolve each line of the report that asks for an action, then repeat the dry run.

Each line of the report names a file and a line, then a case:

| Reported case | Resolution |
| --- | --- |
| the former package loads here | the loading lines named in the report, as stated in step 1 |
| a command, an environment, a list with keys or a text needs a package or a library that the former package loaded | the loading line named in the report, as stated in step 3 |
| a command, an environment or a counter is deleted, or a command duplicates a deleted one | a replacement defined in the preamble, as stated in step 3; for a duplicate, the option `--keep` as well |
| a command or a counter is internal to the former package | a command or a counter defined in the preamble, or one of the release; for the command that prints a former counter, the command named by the report |
| a name is defined by the document and by a package of the release | a new name for the command or the environment that the document defines; for a command of a role, the key that the report names as well |
| a command is no longer defined by any package | the replacement given by step 3, or by step 4 for the command `\titlebackground`; for a command defined by a package or a TikZ library loaded in the preamble, such as the command `\tikzmarknode` of the library `tikzmark`, the option `--keep` as well |
| an icon file has no name | a name declared with the command `\semeiaDeclareIcon` |
| a call stays, or a typed page has no end | an edit by hand, after the tables of this step |
| a key or an argument has no replacement, an icon or a sequence changes colour, or a number names no declared stage | an edit by hand when the document needs the former rendering; a key of the Beamer headline is replaced in step 4 |
| the command that draws a sequence tests a parameter | a check that each value of the parameter is 0 or names a declared stage; another value stops the build |
| a load stays unresolved | the value of the macro in its path, given with the option `--define` |
| `@` is read as a letter by the script, or a catcode changes | one check by hand of the text after the line, because that text might be misread by the script |
| a verbatim environment or the argument of the command `\verb` or `\lstinline` lacks its end, a closing brace lacks its opening brace, or a group stays open | the option `--verbatim` when the text stands in a verbatim environment defined by the document, otherwise a check by hand of the text after the line |
| the file defines a former command | none: the file is left unchanged by the script, so the definition survives |

The exit code of the dry run states what remains:

- 0: the diff is empty, and each line of the report informs only, so the step is complete;
- 1: changes are pending;
- 2: a line of the report asks the author to act;
- 3: the command is wrong, as stated in its message.

Three cases inform and do not raise the code to 2: a file that defines a former command, the command `\makeatletter` and a change of catcode. Their lines recur at each run, so the author should check the text that follows this command or this change once, at the first dry run.

The run can be adapted to a document with the options below, and each of them may repeat:

| Option | Effect | Use |
| --- | --- | --- |
| `--keep NAME=FILE[,FILE]` | leaves the former command `\NAME` unchanged, and does not report it as deleted or undefined, in each document whose files include a file FILE; FILE is a path, a file name without folder, or a package name | when `\NAME` is defined by a preamble of the project, as for the command `\setobjective` of the Beamer headline, or by a package or a TikZ library loaded in that preamble, as for the command `\tikzmarknode`; a TikZ library cannot be named as FILE, so FILE must then be the file that loads the library |
| `--define NAME=VALUE` | gives the macro `\NAME` the value `VALUE` in the paths of the commands `\input`, `\include`, `\usepackage` and `\RequirePackage` | when a load stays unresolved, because its path holds a macro not defined earlier by a literal definition with the command `\newcommand` or `\def` |
| `--verbatim ENV` | leaves the content of the environment `ENV` unchanged, as verbatim text | when a verbatim environment is defined by the document and differs from `verbatim`, `verbatim*`, `Verbatim`, `Verbatim*`, `BVerbatim`, `LVerbatim`, `lstlisting`, `minted` and `comment` |

The names of the blocks and marks of the roles remain unchanged, such as `warningbox` and `\tipmark`. The items `question` and `subquestion` and the command `\ForceSolutions` also remain unchanged.

### Blocks and marks

<!-- rewrite-tables: guide/blocks-and-marks -->
| Former name | Replacement |
| --- | --- |
| `exampleillustration` | `examplebox` |
| `methodconcise` | `methodbox` with the key `title row=false` |
| `ideacard` | `ideabox` |
| key `title` of a card | the title of `ideabox` |
| `\methodHint{<text>}` | `\methodmark[skin=classic-run-in, title={<text>}]` |
| `\approachHint{<text>}`, `\approachHint*{<text>}` | `\approachmark[title={<text>}]`, numbered from 1 in each exercise, solution and question item |
| environment `hint` | `hintbox` |
| style `centered` | key `title align=center` |
| key `box icon` | key `icon`, with an icon name |
| a raw `tcolorbox` key | the same key inside `engine/tcolorbox={…}`; a colour key that restates one base colour becomes `color` |
<!-- /rewrite-tables -->

### Resource tags and typed pages

<!-- rewrite-tables: guide/resource-tags-and-typed-pages -->
| Former name | Replacement |
| --- | --- |
| `\<type>label`, such as `\exerciselabel` | `\paideiaresource{<type>}`, such as `\paideiaresource{exercise}` |
| starred form `\<type>label*` | key `arrow` of `\paideiaresource` |
| `\notionlabel`, type `notion` | `\paideiaresource{knowledge}`, type `knowledge` |
| `\autochecklabel`, type `autocheck` | `\paideiaresource{selfcheck}`, type `selfcheck` |
| `\summaryRef` | `\paideiaresource{<type>}` with the keys `number` and `title` |
| `\newTypedPage` | environment `typedpage`, with the keys `type`, `reference`, `chapter` and `title` |
| `summarypage`, `keypointpage` | environment `typedpage` with the keys `type` and `frame`; `summarypage` also sets `headings=false`, and `keypointpage` sets `rules=false` |
| `\Author`, `\Year` | `\paideiasetup{typedpage/author=…, typedpage/year=…}` |
<!-- /rewrite-tables -->

### Exercises, grading and answers

<!-- rewrite-tables: guide/exercises-grading-and-answers -->
| Former name | Replacement |
| --- | --- |
| `exauto` | `exercisebox`; the second optional argument becomes the key `level` |
| `exguided`, `exsemiguided`, `exmodel` | `exercisebox` with `kind=guided`, `kind=semiguided` or `kind=modeling` |
| `excorrection` | `solutionbox`, or `paideiasolutionbox` under the class `exam` |
| `extwocol` | environment `incolumns`, with the keys `columns`, 2 by default, and `rule`, which replaces the argument `[separator]` |
| `\qstatement` | key `statement` of the item `question` |
| `scholia@circlednum`, `scholia@circledsubnum` | the counters `paideia-question` and `paideia-subquestion` |
| `\gradeq`, `\gradesubq` | `\gradepoints{<points>}` |
| `\gradeitem`, `\gradetotal` | the same names inside `gradebox`, whose title becomes the key `title`, as in `\begin{gradebox}[title={Exercise 1}]` |
| `graderubric`, `\gradedetailedrow`, `\gradedetailedrowlist` | the environment `rubric`, whose rows are `\criterion{<label>}{<criteria>}{<points>}`; the positional widths are dropped |
| `\solutionBlank{<width>}{<answer>}` | `\answer[width=<width>]{<answer>}` |
| `\solutionDotsBlank{<n>}{<answer>}` | `\answer[placeholder=dots, count=<n>]{<answer>}` |
| `\dotsBlank{<n>}` | `\answer[placeholder=dots, count=<n>, policy=blank]{}` |
| `\solutionstrue` | `\paideiasetup{disclosure/policy=shown}` |
<!-- /rewrite-tables -->

### Summaries, indexes and sequences

<!-- rewrite-tables: guide/summaries-indexes-and-sequences -->
| Former name | Replacement |
| --- | --- |
| `summaryTable` | the environment `competencies` |
| `\summarySection{<title>}` | `\competencygroup{<title>}` |
| `\summaryCompetenceStar*{<statement>}{<resources>}` | `\competency{<statement>}{<resources>}`; every row draws the empty square |
| `indexTypeTable{<type>}` | the environment `resourceindex{<type>}`, with `knowledge` in place of `notion` and `selfcheck` in place of `autocheck`; the header row of the starred form is dropped |
| `\indexEntry{<number>}{<title>}` | `\resource{<number>}{<title>}` |
| `\sessionItem{<n>}{<title>}` | `\scholiaDeclareStage{course}{<n>}{title={<title>}}` |
| `sessionList` with the current session `<n>` | `\scholiasequence[current=<n>]{course}`; the session `0` becomes an empty `current`. The former list drew every session in grey for `0`, whereas `scholia-classic` draws a list without a current stage in black |
| `\outlineStep`, `\outlineArrow` | `\scholiaDeclareStage`, `\scholiaDeclareLink`; the position and the path move into `engine/tikz={…}` |
| `\outlineRender` | `\scholiasequence` |
| `\outlineFrame`, key `frame title` | a frame that holds `\scholiasequence`, with the former frame title |
| `\outlineSet`, keys `box width`, `box height`, `box font`, `scale` | `\scholiaclassicsetup`, subtree `sequence`, keys `stage width`, `stage height`, `stage font`, `scale` |
<!-- /rewrite-tables -->

### Icons and drawings

<!-- rewrite-tables: guide/icons-and-drawings -->
| Former name | Replacement |
| --- | --- |
| `\scholiaicon{<file>}` | `\semeiaicon{<icon name>}`, for each file of the former icon set |
| key `height` of `/scholia/icon` | key `height` of `\semeiaicon` |
| `\scholiaArrow` | `\semeiaarrow`, with `direction=left` and `direction=right` exchanged, so that each value names the direction that the former arrow drew |
| keys of `/scholia/arrow` | the keys of the same names of `\semeiaarrow` |
| `\fadedoval` | `\semeiahalo` |
| keys of `/scholia/fadedoval` | the keys of the same names of `\semeiahalo` |
<!-- /rewrite-tables -->

### Beamer headline

The replacements below belong to SlateFlow. These replacements are defined by the theme added in step 4, so a presentation compiles again only after step 4.

<!-- rewrite-tables: guide/beamer-headline -->
| Former interface | Replacement |
| --- | --- |
| `\scholiaBeamerSetup{headline mode=frametitle}` | `\SetKeys[slateflow]{layout=title-banner}` |
| `\scholiaBeamerSetup{headline mode=progressbar}` | `\SetKeys[slateflow]{layout=progress-bar}` |
| `\setobjective{<statement>}` | `\SlateFlowBannerStatement{<statement>}` |
| key `frametitle underline color` | `\setbeamercolor{slateflow title rule}{fg=<color>}` |
| key `progress color` | `\setbeamercolor{slateflow progress bar}{fg=<color>}` |
<!-- /rewrite-tables -->

A project may keep the command `\setobjective` in its documents. In that case, the command must be defined in the shared preamble of the project:

```latex
\newcommand{\setobjective}[1]{\SlateFlowBannerStatement{#1}}
```

That shared preamble must be named by the option `--keep setobjective=<file>`. The command `\setobjective` is then left unchanged in each document whose files include that preamble.

## Step 3: define what the packages no longer provide

Some commands served the documents of one project, so they are no longer defined by the packages. Each such command used by the document must be provided by the preamble:

| Former provision | Preamble replacement |
| --- | --- |
| page geometry, section formats and section numbering | the packages `geometry` and `titlesec`, or the preamble of the project |
| sans-serif font, line and paragraph spacing, labels of `itemize` and link colours | their definitions in the file `base/scholia-style.sty` of the single package, with the packages `setspace`, `enumitem` and `hyperref` used by them |
| the loads of the packages and the libraries of the next table | for each one used by the document, the loading line named by the report of step 2; a presentation keeps the environment `enumerate` of Beamer across the line that loads `enumitem`, as step 4 shows |
| the items `step` and `substep`, and the counter `stepnum` | `\newcounter{step}` and `\paideiaDeclareItem{step}{counter=step, marker=squared}`, with `[title={<title>}]` in place of `[<title>]`; `\newcounter{substep}` and `\paideiaDeclareItem{substep}{counter=substep, marker=parenthesized, parent=step, numbering=alph}`; the counter `step` in place of `stepnum` |
| the commands `\step`, `\s`, `\q` and `\subq` | `\NewDocumentCommand{\s}{}{\step}`, `\NewDocumentCommand{\q}{}{\question}` and `\NewDocumentCommand{\subq}{}{\par\subquestion}`; the command `\step` is the bare call of the declared item `step` |
| the item `\exstep` | a declaration with the command `\paideiaDeclareItem` and the key `numbering=alph`; the letter is drawn by the markers of the look `scholia-classic` circled, squared or in parentheses, not as the former bold *a)* |
| the command `\code`, the listing styles and their colours | their definitions in the file `base/scholia-code.sty` of the single package |
| the command `\StackRel` | its definition in the file `math/scholia-math.sty` of the single package |
| the command `\bottomtext` | its definition in the file `beamer/scholia-utilities.sty` of the single package |
| the command `\tikzmarknode` | `\usetikzlibrary{tikzmark}` |
| the command `\highlight` | the command `\hl` of the package `soul` |
| an icon file outside the former icon set | a name declared with the command `\semeiaDeclareIcon` |

The former package loaded the packages and the libraries of the next table, and the release loads none of them in every document. The last column names the packages and the classes that provide the names of each one without its loading line. These providers also include each package of the document that loads the package or the library of the row. For example, the package `mathtools` loads the package `calc`. When a document uses the names of a row and loads none of its providers, the document adds the line of the second column:

<!-- rewrite-tables: guide/former-loads -->
| Former load | Loading line | Provided without that line by |
| --- | --- | --- |
| the package `amssymb` | `\usepackage{amssymb}` | `paideia`; the class `beamer` |
| the package `array` | `\usepackage{array}` | `paideia` |
| the package `calc` | `\usepackage{calc}` | none |
| the package `colortbl` | `\usepackage{colortbl}` | `paideia` with `scholia-classic` |
| the package `enumitem` | `\usepackage{enumitem}` | none |
| the package `etoolbox` | `\usepackage{etoolbox}` | `scholia-classic`; the class `beamer` |
| the package `fancyhdr` | `\usepackage{fancyhdr}` | the class `beamer`, under which the former package did not load it; the class `exam`, for `\lhead`, `\chead`, `\rhead`, `\lfoot`, `\cfoot`, `\rfoot` |
| the package `geometry` | `\usepackage{geometry}` | the class `beamer` |
| the package `hyperref` | `\usepackage{hyperref}` | the class `beamer`; `url` or `xurl`, for `\url`, `\nolinkurl`, `\urlstyle` |
| the package `longtable` | `\usepackage{longtable}` | `paideia` |
| the package `newunicodechar` | `\usepackage{newunicodechar}` | none |
| the package `ocgx2` | `\usepackage[tikz,printocg=always]{ocgx2}` | none |
| the package `setspace` | `\usepackage{setspace}` | none |
| the package `soul` | `\usepackage{soul}` | `soulutf8` |
| the package `tabularx` | `\usepackage{tabularx}` | none |
| the package `titlesec` | `\usepackage{titlesec}` | the class `beamer`, under which the former package did not load it |
| the package `ulem` | `\usepackage[normalem]{ulem}` | `paideia` with `scholia-classic` |
| the package `xspace` | `\usepackage{xspace}` | none |
| the TikZ library `positioning` | `\usetikzlibrary{positioning}` | none |
| the TikZ library `calc` | `\usetikzlibrary{calc}` | `semeia-shapes` |
| the TikZ library `shadows` | `\usetikzlibrary{shadows}` | none |
| the TikZ library `fit` | `\usetikzlibrary{fit}` | none |
| the TikZ library `backgrounds` | `\usetikzlibrary{backgrounds}` | none |
| the TikZ library `decorations.text` | `\usetikzlibrary{decorations.text}` | none |
| the tcolorbox library `raster` | `\tcbuselibrary{raster}` | none |
| the tcolorbox library `theorems` | `\tcbuselibrary{theorems}` | none |
| the tcolorbox library `listings` | `\tcbuselibrary{listings}` | none |
| the tcolorbox library `fitting` | `\tcbuselibrary{fitting}` | none |
| the tcolorbox library `hooks` | `\tcbuselibrary{hooks}` | none |
| the tcolorbox library `magazine` | `\tcbuselibrary{magazine}` | none |
| the tcolorbox library `vignette` | `\tcbuselibrary{vignette}` | none |
| the tcolorbox library `poster` | `\tcbuselibrary{poster}` | none |
<!-- /rewrite-tables -->

If the document redefines a Scholia colour, the redefinition must use the colour name of the new release:

- each role keeps the name `scholia-<role>`;
- each resource type takes the name `paideia-resource-<type>`, `scholia-notion` becomes `paideia-resource-knowledge` and `scholia-autocheck` becomes `paideia-resource-selfcheck`;
- `scholia-summary-light` becomes `scholia-summary`, the colour of the role `summary`, and the former value of `scholia-summary` becomes `paideia-resource-summary`.

Each redefinition must follow the line `\usepackage{scholia-classic}`, which sets the colour values.

The names no longer defined by any package are listed in the [deletion registry](../internals/public-surface-inventory.md#^deleted-interfaces). Most of them have no known use. Each duplicate has a replacement, named in the registry. If the document uses a name without known use, its preamble must define a replacement.

## Step 4: replace the Beamer headline and deck look

The former frames are reproduced by the theme `SlateFlowPlain` of the package SlateFlow. That theme selects the layout `banner`, the former default mode `objective`. SlateFlow does not require Scholia. The presentation author must add these lines directly after `\documentclass`, before every line written in step 2:

```latex
\usetheme{SlateFlowPlain}
\usepackage{semeia-icons}
\setbeamertemplate{slateflow banner icon}{\semeiaicon[height=1.2em]{loader}}
```

The icon of the banner, formerly drawn by the modes `objective` and `frametitle`, is held by the template `slateflow banner icon`. A presentation that loaded Scholia with the option `noicons` must omit the last two lines. Another icon can be selected by its name in that template, in place of the key `objective icon`.

In Beamer, numbered lists are broken by the package `enumitem`. Therefore, the presentation must keep the environment `enumerate` of Beamer when the former labels of `itemize` are added in step 3:

```latex
\let\beamerenumerate\enumerate
\let\endbeamerenumerate\endenumerate
\usepackage{enumitem}
\let\enumerate\beamerenumerate
\let\endenumerate\endbeamerenumerate
```

The interfaces below are left unchanged by the script, so the author must replace each interface used by the presentation:

| Former interface | Replacement |
| --- | --- |
| `headline mode=objective` | `\SetKeys[slateflow]{layout=banner}` |
| `show frame number=false` | `\SetKeys[slateflow]{frame-numbers=false}`, which also removes the number from the footline of the other layouts |
| `progress thickness=<length>` | `\SetKeys[slateflow]{progress-thickness=<length>}` |
| `progress background color=<color>` | `\setbeamercolor{slateflow progress bar}{bg=<color>}` |
| the command `\titlebackground{<image>}` | the Beamer template `background canvas`, as below |

The image can be limited to one frame by a group around that frame:

```latex
{
  \setbeamertemplate{background canvas}{%
    \includegraphics[width=\paperwidth,height=\paperheight]{<image>}}
  \begin{frame}[plain]
    \titlepage
  \end{frame}
}
```

The banner, which would otherwise cover the top of the image, is removed by the option `plain`.

The command `\Hide` and its overlay disappear. Content can be revealed across slides by the overlay specifications of Beamer, such as `\uncover<2->`.

## Step 5: compile and compare

The former rendering of every block, mark and sequence is reproduced by the package `scholia-classic`, and the former frames by the theme `SlateFlowPlain`. Therefore, each page of the migrated document must match the same page of the kept PDF, except for these expected differences:

- the clickable reveal of the option `interactive` is gone;
- the definitions moved into the preamble render as defined in the preamble;
- a frame with a background image shows no frame number, and its title stands slightly higher;
- a banner of two lines and the icon beside a frame title appear in full, whereas they were clipped on the former page, and the content of the frame moves down;
- the subtitle of a frame appears in the layouts `title-banner` and `progress-bar`, which formerly omitted it;
- a frame title longer than its line wraps in the layout `progress-bar`, whereas the former title ran off the page, and the content of the frame moves down;
- a frame without a statement shows no empty banner, and its content moves up;
- each change stated in the report of step 2, such as a dropped key or the session list 0 drawn in black, unless the author restored the former rendering by hand;
- the icon of a block, drawn in the colour of its role instead of the colour of its former file;
- a defect of the former rendering repaired by the release, as stated in a change log;
- an intended change stated in a change log; for example, the icon of an objective callout now takes the colour of its title.

If a page differs otherwise, the difference is a defect of the release, to report to the maintainers of Scholia, or to those of SlateFlow for a headline, a frame title or a footline.
