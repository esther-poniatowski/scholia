# Changelog of scholia-classic

All notable changes to the package `scholia-classic` are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/), and this package adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [0.2.0] - 2027-01-01

### Changed

- The states `past` and `upcoming` of `scholia` 0.4.0, drawn apart by the sequence skins. The upcoming stages keep the grey of the former state `other`. A past box of the diagram takes a light tint of the colour of its stage, a lighter frame and a grey text. A past circle of the list is filled with a light grey, and its text takes a darker grey than the text of an upcoming stage. The TikZ styles `scholia-classic sequence past`, `scholia-classic sequence upcoming`, `scholia-classic sequence number past` and `scholia-classic sequence number upcoming` replace the styles of the state `other`

## [0.1.0] - 2026-12-28

### Added

- The manual of `scholia-classic`, in `docs/manual/`, where the drawing of each role and of each skin is printed, then the examples of the manuals of `scholia` and `paideia` drawn by the look
- The package `scholia-classic`, the current look on the block grammar, and its theme `classic`:
  - with the skin `classic-titlebar`, the block is drawn with a title bar, and the mark as a title-only bar, as the current boxes and marks of the roles
  - with the skin `classic-attached`, the block is drawn with a title attached to a dotted frame, and the mark as a dotted bar, as the current proof box and mark
  - with the skin `classic-card`, the block is drawn with a floating label and an icon badge, as the current idea card
  - with the skin `classic-outlined`, the block and the mark of the skin `classic-titlebar` are drawn outlined in a darker tint, with a black heading, as the current summary box and mark
  - with the skin `classic-caption`, the block of the skin `classic-attached` is drawn in a thinner frame, with the label of the role as a small italic caption, as the current example illustration
  - a tag is drawn by the skin `classic-tag` as an inline frame that holds the label and the number, followed by the title. Once `paideia` has loaded, in either order, the resource tag is also drawn by this skin, assigned to that form by the theme. The frame is preceded by an arrow when the key `arrow` is `true`
  - a badge is drawn by the skin `classic-badge` as the badge of the command `\semeiabadge`, in the colour of the role, sized for a line of text
  - the banner of a typed page of `paideia` and its full-page frame are drawn by the skin `classic-page`. The banner holds the icon badge and the label of the type, then a box for the chapter and the title. Once `paideia` has loaded, in either order, the skin is assigned to both forms by the theme
  - the exercises and the solutions of `paideia` are drawn by the skin `classic-exercise` in a thin grey frame, with the heading attached to its top left. The level of an exercise is drawn as stars, and the frame breaks across pages unless the key `breakable` is `false`. The column layout of `paideia` is drawn by the skin `classic-columns` with a gap of 18pt, and with a dotted rule when the key `rule` is `true`
  - with the skin `classic-run-in`, a mark is drawn as an inline frame followed by its title in the colour of the role, and a block as a bold heading run into an italic body. The skin is assigned by the theme to the roles `approach` and `hint` of `paideia`, and can be given to any role with the key `skin`, as in `\methodmark[skin=classic-run-in, title=...]`
  - the numbered items of `paideia` are drawn by the skin `classic-numbering` with their current markers and hanging indents: a circled, squared or parenthesized number, and a statement in a grey box. The skin is assigned by the theme to the form `item`
  - the grade box of `paideia` is drawn by the skin `classic-grading` as the former grade box, which breaks across pages unless the key `breakable` is `false`. The points of a question are drawn by the same skin in brackets at the right margin, in the colour of the role `grade`. The tables of `paideia` are drawn by the skin `classic-tables`: a grading scale as lines, the rubric as a bordered table with a tinted header, and the competency grid and the resource index as the former environments `summaryTable` and `indexTypeTable`
  - the placeholders of the answers of `paideia` are drawn by the skin `classic-disclosure` as the former blanks: a dotted underline, drawn by the package `ulem`, and ellipses
  - a sequence is drawn as the current session list, with a circled number per stage, by the skin `classic-sequence-list`, and as the current outline, with a box per stage and an arrow per link, by the skin `classic-sequence-diagram`. Once the module `scholia-sequence` has loaded, in either order, both skins are assigned by the theme
  - the keys of the look are set by the command `\scholiaclassicsetup`. The diagram is sized by the keys `sequence/stage width`, `stage height`, `stage font` and `scale`, and the list is spaced by the key `sequence/stage skip`. The titles, their icons, the icons of the badges and the grey texts are mixed by the key `color/darken` with a percentage of black, 0 by default. With 50, each text reaches a contrast of 4.5
  - a heading shows the icon and the title, the label and the number before the title when the instance has a number, and the provisional mark
  - the role `idea` is drawn with the skin `classic-card`, the role `proof` with `classic-attached`, the role `summary` with `classic-outlined` and the role `example` with `classic-caption`, as assigned by the theme
  - the colour values of the neutral roles and of the roles of `scholia-math`, under the names `scholia-<role>`. The colour of the role `summary` takes the value of the former colour `scholia-summary-light`
  - the colour values of the resource types of `paideia`, under the names `paideia-resource-<type>`, with the values of the former type colours, and the gold of the star icon of the banner, under the name `scholia-classic-icon-star`
  - the palette records of `scholia-classic/palette/`, which hold every colour of the look. These records are compiled by Chromata into the committed layers `scholia-classic-color-*.tex`, so no additional tool is needed by a document. The colours and their public names are unchanged

### Changed

- A key read by no drawing, such as `sequence/color`, raises an error in the command `\scholiaclassicsetup`. The colour of a sequence is a key of the command `\scholiasetup`
- The package requires the LaTeX release of November 2023 or later
- The version of the package is 0.1.0, as stated in its modules. With a version of the package `semeia`, `scholia` or `paideia` older than its minimum date, the package `scholia-classic` stops with an error that names the package and the date, such as `scholia-classic requires paideia of 2026-12-28 or later`
- The package installs into `tex/latex/scholia-classic/`; formerly the four packages installed into one tree under `tex/latex/scholia/`. Its CTAN archive holds the files read by TeX, the manual, the README, the change log and the license

### Fixed

- After the rubric, the competency grid and the resource index of `scholia-classic`, the colour of the table rules that was in force before them is restored. Formerly, grey rules, or black rules after a rubric, were drawn in each later table of the document
- The title given by the key `title` of a rubric or of a competency grid of `scholia-classic` is printed above the table, in the font of the title of a resource index. Formerly, the title was dropped by the look without a message
- The title of a table and the group row of a competency grid wrap when they are longer than the line, with and without `scholia-classic`. Formerly, they overflowed the line and widened the table
- The title, the header and each group row of a table are never separated by a page break from the row that follows, with and without `scholia-classic`. Formerly, each of them could remain alone at the foot of a page
- A rubric, a competency grid and a resource index work in two-column text, in the environments `multicols` and `incolumns`, with and without `scholia-classic`. Formerly, each of them raised an error there, except the index of `scholia-classic`
- The label column of a rubric widens to the longest word of its header, with and without `scholia-classic`. Formerly, the word *Question* ran into the next cell in a column of half a page. The other words of the header wrap without hyphenation
- A resource index of `scholia-classic` breaks across pages and columns. Formerly, an index longer than a page ran past the foot of the page, and its last rows were lost
- The badge of a card no longer touches the line or the box above it. The height of the badge and of the label is reserved by the card, also at the top of a page
- A counter in the title of a breakable card steps once, instead of twice
- The key `title row=false` takes effect on the run-in block of `scholia-classic`, and the key `title align` on the heading of an exercise
- The key `title align` takes effect on the mark of the skin `classic-run-in`
- The competency grid fits its line: the check column takes the width of the square, wider than the former column, and the statement and the resources share the rest of the line. The resources column is ragged right, so several references break between lines instead of stretching or overflowing it
- When a resource reference is wider than its line, its title breaks between words; a reference that fits stays in one piece
- The classic rubric and resource index span their line in any class and inside a box. The former rubric overflowed a default article, a frame of the class `beamer` and any box, and the former index overflowed any line narrower than 343pt
- The italics of the classic look are set in the medium series. Thus, in a bold heading, bold italic is no longer requested by the mark of provisional content. That shape is absent from the default sans-serif font of the class `beamer`
- The title of a classic exercise is bold, like its label. The stars of its level stand at the right end of the first line of its heading, and at the right end of its mark. The former stars followed the title, so their place varied with its length
- The criteria of a rubric row start on the line of their label, also when they form a list. The last line of the criteria keeps the padding of the other cells. In the former environment `graderubric`, the criteria were set one line below the label
- The frame of the environment `summarybox` is dotted. Formerly, that frame was solid, because the frame of a box is filled by tcolorbox, and a dash pattern such as that of `frame style={dotted}` is ignored by a fill. The frame of the box is now hidden, and a dotted border line and a dotted title rule are stroked in the frame colour. The former environment `gradesummary`, which had the same defect, is deleted without a replacement
- The banner of a typed page spans the line width for every type name. The type name was centred over the icon circle, and the topic box started 10 mm after the centre of the circle with a width of 0.88 of the text width. A name wider than the circle therefore pushed the banner past the right margin, by 10.29 pt for the English label of the type `diagnostic`, and a name wider than about 51 pt also crossed the topic box. The topic box now starts 3 mm after the circle and the name, and ends at the right margin, inside the frame of the environment `typedpagefull` as on a plain page
- The body of a hint starts one space after its label. The label ended with a control space, and a second space was added by the line break after `\begin{hint}`. The spaces that open the body are now ignored by the skin `classic-run-in`
- The continuation lines of a numbered item hang under its first word in the classic look. Formerly, those of a question closed as an environment returned to the margin, and those of a subquestion hung one quad too far. The first line is no longer shifted by a space after the opening of an environment
