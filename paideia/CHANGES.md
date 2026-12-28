# Changelog of paideia

All notable changes to the package `paideia` are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/), and this package adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [0.1.0] - 2026-12-28

### Added

- The manual of `paideia`, in `docs/manual/`, which prints each example as its source, then its output without a look. It opens with a worksheet drawn by `scholia-classic`
- The package `paideia`, the teaching concepts and mechanisms on the block grammar:
  - `\paideiaDeclareResourceType{<type>}{icon=<name>, label=<string>}` declares or replaces a resource type, with the colour name `paideia-resource-<type>` and the label string `resource <type>`
  - `\paideiaresource[<keys>]{<type>}` draws a reference to a resource of the type, in the form `resource tag`, and replaces the ten label commands, such as `\notionlabel`, and `\summaryRef`. The keys `number`, `title` and `arrow` give its number, its title and an arrow that points to the resource. The plain skin prints the label and the number in bold, the title in parentheses, in brackets
  - the module `paideia-defaults` declares the eleven resource types, with `knowledge` in place of `notion` and `selfcheck` in place of `autocheck`. `\usepackage[defaults=false]{paideia}` omits the module
  - `\paideiasetup{<component>/<key>=<value>}` sets the defaults of the components of `paideia`
  - the environment `typedpage` opens a resource on a new page, with a banner that shows its type, its chapter and its title, and replaces `\newTypedPage`, `summarypage`, `keypointpage` and `typedpagefull`. The keys `type`, `reference`, `chapter` and `title` describe the resource; `frame` surrounds its pages with a frame, `rules=false` removes the rules of the header and the footer, and `headings=false` removes both. `heading color` gives the colour of their texts. The keys `typedpage/author` and `typedpage/year` of `\paideiasetup` replace `\Author` and `\Year`
  - the environment `exercisebox` replaces `exauto`, `exguided`, `exsemiguided` and `exmodel`. Its key `kind` takes `guided`, `semiguided`, `autonomous`, the default, or `modeling`, and gives the icon of the exercise; its key `level` gives the difficulty. The environment `solutionbox` replaces `excorrection`, with the label and the counter of the exercises. Both names follow the rule `<role>box` of the blocks, so they leave the names `exercise` and `solution` to `xsim` and the class `beamer`
  - the environment `incolumns` replaces `extwocol`, and sets any content in columns, with the keys `columns` and `rule`
  - `\approachmark[title=...]` replaces `\approachHint` and its starred form, and numbers the approaches. The numbers restart at each exercise and each solution. The environment `hintbox`, the block of the role `hint`, replaces the environment `hint`
  - `\paideiaDeclareItem{<item>}{counter=..., marker=..., parent=..., numbering=...}` declares a numbered item, as an environment and as a bare command that runs until the next item. The key `marker` names the marker that a skin draws, `parent` numbers the item within a declared item, and `numbering` sets the style of its number. The key `statement` of an item sets its statement apart from its answer. `paideia` declares `question`, numbered within the exercise, and `subquestion`, lettered within the question. Both items restart the numbers of the approaches, and replace the environments `question` and `subquestion` of `scholia`. The key `<item>/name` of `\paideiasetup` renames an item
  - the display form `table`: a skin draws a table from its name, the kinds of its columns, a header and the rows that a feature collects
  - `\gradepoints{<points>}` prints the points of a question and replaces `\gradeq` and `\gradesubq`. The points are free text, such as `1,5 pt`. `\gradeitem` and `\gradetotal` draw the lines of a grading scale inside `gradebox`, whose title becomes the key `title`. The environment `rubric` replaces `graderubric`, with one row per `\criterion{<label>}{<criteria>}{<points>}`, and the key `rubric/name` of `\paideiasetup` renames it. The positional widths of `graderubric` are dropped
  - `\answer[<keys>]{<answer>}` prints an answer, or a placeholder in its place, and replaces `\solutionBlank`, `\solutionDotsBlank` and `\dotsBlank`. The key `policy` prints the placeholder, `blank`, or the answer, `shown`. The key `placeholder` selects a line or dots, whose sizes the keys `width` and `count` give. A build that defines `\ForceSolutions` prints the answers over the key `disclosure/policy` of `\paideiasetup`, and the key `policy` of an answer overrides both. The key `disclosure/name` renames the command
  - the environment `competencies` of the module `paideia-competencies` replaces `summaryTable`. `\competencygroup{<title>}` replaces `\summarySection`, and `\competency{<statement>}{<resources>}` replaces `\summaryCompetenceStar*` and always draws the empty square. The key `competencies/name` of `\paideiasetup` renames the environment
  - the environment `resourceindex{<type>}` replaces `indexTypeTable`, and `\resource{<number>}{<title>}` replaces `\indexEntry`. The index takes the label, the colour and the icon of its type, and the keys `title`, `color` and `icon` replace them. The key `resource index/name` renames the environment. The header row of the starred `indexTypeTable` is dropped
  - the article adapter `paideia-article` sets the page style of each typed page. The header holds the reference and the chapter, and the footer the metadata and the number of the page within the typed page. The core loads the adapter for the class `article` and for any class without an adapter of its own
- The keys `typedpage/name`, `points/name`, `scale/item name` and `scale/total name` of `\paideiasetup`, which rename `typedpage`, `\gradepoints`, `\gradeitem` and `\gradetotal`. A taken name raises an error that names the key

### Changed

- The package requires the LaTeX release of November 2023
- The package states its version, 0.1.0. With a `scholia` older than its minimum date, it stops with the error `paideia requires scholia of 2026-12-28 or later`
- The package installs into `tex/latex/paideia/`; formerly the four packages installed into one tree under `tex/latex/scholia/`. Its CTAN archive holds the files that TeX reads, the manual, the README, the change log and the license

### Fixed

- The title of a table and the group row of a competency grid wrap when they are longer than the line, with and without `scholia-classic`. Formerly, they overflowed the line and widened the table
- No page break separates the title, the header or a group row of a table from the row that follows it, with and without `scholia-classic`. Formerly, each of them could remain alone at the foot of a page
- A rubric, a competency grid and a resource index work in two-column text, in `multicols` and in `incolumns`, with and without `scholia-classic`. Formerly, each of them raised an error there, except the index of `scholia-classic`
- The label column of a rubric widens to the longest word of its header, with and without `scholia-classic`. Formerly, the word *Question* ran into the next cell in a column of half a page. The other words of the header wrap without hyphenation
- A resource type without an English label raises one error at `\begin{document}`, which gives the declaration to write
- The competency grid fits its line: the check column takes the width of the square, wider than the former column, and the statement and the resources share the rest of the line. The resources column is ragged right, so several references break between lines instead of stretching or overflowing it
- When a resource reference is wider than its line, its title breaks between words; a reference that fits stays in one piece
- The label and text cells of a plain table are ragged right, so narrow columns no longer report underfull lines
- The criteria of a rubric row start on the line of their label, also when they form a list. The last line of the criteria keeps the padding of the other cells. The former `graderubric` set the criteria one line below the label
- The typed-page header and footer appear only on typed pages. Loading Scholia in an article set the page style `fancy` for the whole document and filled it with the typed-page fields, so every other page printed `Ref.:` without a value, a lone metadata comma and a page number one higher than the physical page. Other pages now keep the page style of the document. The footer of a typed page prints the comma only between a non-empty author and a non-empty year
- The header of a framed typed page prints the chapter, as the header of every other typed page does. The former `typedpagefull` set the chapter inside the group of its frame, whereas LaTeX prints the header outside that group. Thus the header showed no chapter
- `paideia` loads under the class `exam`. Its article adapter loaded `fancyhdr`, which stops under a class that defines `\lhead`. The adapter now writes the header and the footer of a typed page without that package, so the section marks of the document also keep their definitions. A document that uses commands of `fancyhdr` loads the package itself. The class `exam` also defines `solutionbox`, so the adapter `paideia-exam` names the block of `paideia` `paideiasolutionbox` under that class. The key `solution/block name` of `\paideiasetup` gives another name
- The body of a hint starts one space after its label. The label ended with a control space, and the line break after `\begin{hint}` added a second space. The skin `classic-run-in` now ignores the spaces that open the body
- When a nested item follows a text, it starts a line of its own, under the text of its parent. Formerly, it ran into the last line of that text. Directly after the number of its parent, it still joins that line. The text of an item with a title starts under the title, not at the margin. A `\label` after the number of an item no longer shifts the first line
