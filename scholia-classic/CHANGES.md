# Changelog of scholia-classic

All notable changes to the package `scholia-classic` are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/), and this package adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [0.1.0] - 2026-12-28

### Added

- The manual of `scholia-classic`, in `docs/manual/`, which prints the drawing of each role and of each skin, then the examples of the manuals of `scholia` and `paideia` drawn by the look
- The package `scholia-classic`, the current look on the block grammar, and its theme `classic`:
  - `classic-titlebar` draws the block with a title bar and the mark as a title-only bar, as the current boxes and marks of the roles
  - `classic-attached` draws the block with a title attached to a dotted frame and the mark as a dotted bar, as the current proof box and mark
  - `classic-card` draws the block with a floating label and an icon badge, as the current idea card
  - `classic-outlined` draws the block and the mark of `classic-titlebar` outlined in a darker tint, with a black heading, as the current summary box and mark
  - `classic-caption` draws the block of `classic-attached` in a thinner frame, with the label of the role as a small italic caption, as the current example illustration
  - `classic-tag` draws the tag as an inline frame that holds the label and the number, followed by the title. Once `paideia` has loaded, in either order, the skin also draws the resource tag, and the theme assigns the skin to that form. An arrow precedes the frame when the key `arrow` is `true`
  - `classic-badge` draws the badge as `\semeiabadge` in the colour of the role, sized for a line of text
  - `classic-page` draws the banner of a typed page of `paideia` and its full-page frame. The banner holds the icon badge and the label of the type, then a box for the chapter and the title. Once `paideia` has loaded, in either order, the theme takes the skin for both forms
  - `classic-exercise` draws the exercises and the solutions of `paideia` in a thin grey frame, with the heading attached to its top left. It draws the level of an exercise as stars, and breaks across pages unless the key `breakable` is `false`. `classic-columns` draws the column layout of `paideia` with a gap of 18pt and a dotted rule
  - `classic-run-in` draws a mark as an inline frame followed by its title in the colour of the role, and a block as a bold heading run into an italic body. The theme takes it for the roles `approach` and `hint` of `paideia`, and any role takes it through the key `skin`, as in `\methodmark[skin=classic-run-in, title=...]`
  - `classic-numbering` draws the numbered items of `paideia` with their current markers and hanging indents: a circled, squared or parenthesized number, and a statement in a grey box. The theme takes it for the form `item`
  - `classic-grading` draws the grade box of `paideia` as the former grade box, which breaks across pages unless the key `breakable` is `false`. It also draws the points of a question in brackets at the right margin, in the colour of the role `grade`. `classic-tables` draws the tables of `paideia`: a grading scale as lines, the rubric as a bordered table with a tinted header, and the competency grid and the resource index as the former `summaryTable` and `indexTypeTable`
  - `classic-disclosure` draws the placeholders of the answers of `paideia` as the former blanks: a dotted underline, drawn by `ulem`, and ellipses
  - `classic-sequence-list` draws a sequence as the current session list, with a circled number per stage, and `classic-sequence-diagram` draws it as the current outline, with a box per stage and an arrow per link. Once `scholia-sequence` has loaded, in either order, the theme takes both skins
  - `\scholiaclassicsetup` sets the keys of the look. Its keys `sequence/stage width`, `stage height`, `stage font` and `scale` size the diagram, and `sequence/stage skip` spaces the list. Its key `color/darken` mixes the titles, their icons, the icons of the badges and the grey texts with a percentage of black, 0 by default. With 50, each text reaches a contrast of 4.5
  - a heading shows the icon and the title, the label and the number before the title when the instance has a number, and the provisional mark
  - the theme assigns `classic-card` to the role `idea`, `classic-attached` to `proof`, `classic-outlined` to `summary` and `classic-caption` to `example`
  - the colour values of the neutral roles and of the roles of `scholia-math`, under the names `scholia-<role>`. The colour of the role `summary` takes the value of the former `scholia-summary-light`
  - the colour values of the resource types of `paideia`, under the names `paideia-resource-<type>`, with the values of the former type colours, and the gold of the star icon of the banner, under the name `scholia-classic-icon-star`
  - the palette records of `scholia-classic/palette/`, which hold every colour of the look. Chromata compiles them into the committed layers `scholia-classic-color-*.tex`, so a document needs no additional tool. The colours and their public names are unchanged

### Changed

- `\scholiaclassicsetup` raises an error for a key that no drawing reads, such as `sequence/color`. The colour of a sequence is a key of `\scholiasetup`
- The package requires the LaTeX release of November 2023
- The package states its version, 0.1.0. With a `semeia`, `scholia` or `paideia` older than its minimum date, it stops with an error that names the package and the date, such as `scholia-classic requires paideia of 2026-12-28 or later`
- The package installs into `tex/latex/scholia-classic/`; formerly the four packages installed into one tree under `tex/latex/scholia/`. Its CTAN archive holds the files that TeX reads, the manual, the README, the change log and the license

### Fixed

- The rubric, the competency grid and the resource index of `scholia-classic` restore the colour of the table rules that was in force before them. Formerly, each later table of the document drew grey rules, or black rules after a rubric
- The rubric and the competency grid of `scholia-classic` print their `title` above the table, in the font of the title of a resource index. Formerly, the look dropped the title without a message
- The title of a table and the group row of a competency grid wrap when they are longer than the line, with and without `scholia-classic`. Formerly, they overflowed the line and widened the table
- No page break separates the title, the header or a group row of a table from the row that follows it, with and without `scholia-classic`. Formerly, each of them could remain alone at the foot of a page
- A rubric, a competency grid and a resource index work in two-column text, in `multicols` and in `incolumns`, with and without `scholia-classic`. Formerly, each of them raised an error there, except the index of `scholia-classic`
- The label column of a rubric widens to the longest word of its header, with and without `scholia-classic`. Formerly, the word *Question* ran into the next cell in a column of half a page. The other words of the header wrap without hyphenation
- A resource index of `scholia-classic` breaks across pages and columns. Formerly, an index longer than a page ran past the foot of the page, and its last rows were lost
- The badge of a card no longer touches the line or the box above it. The card reserves the height of its badge and of its label, also at the top of a page
- A counter in the title of a breakable card steps once, instead of twice
- The run-in block of `scholia-classic` honours `title row=false`, and the heading of an exercise honours `title align`
- The mark of the skin `classic-run-in` honours `title align`
- The competency grid fits its line: the check column takes the width of the square, wider than the former column, and the statement and the resources share the rest of the line. The resources column is ragged right, so several references break between lines instead of stretching or overflowing it
- When a resource reference is wider than its line, its title breaks between words; a reference that fits stays in one piece
- The classic rubric and resource index span their line in any class and inside a box. The former rubric overflowed a default article, a frame of `beamer` and any box, and the former index overflowed any line narrower than 343pt
- The classic look sets its italics in the medium series. Thus, in a bold heading, the mark of provisional content no longer asks for bold italic. The default sans-serif font of `beamer` lacks that shape
- The title of a classic exercise is bold, like its label. The stars of its level stand at the right end of the first line of its heading, and at the right end of its mark. The former stars followed the title, so their place varied with its length
- The criteria of a rubric row start on the line of their label, also when they form a list. The last line of the criteria keeps the padding of the other cells. The former `graderubric` set the criteria one line below the label
- `summarybox` and `gradesummary` draw the dotted frame that they request. tcolorbox fills its frame, and a fill ignores the dash pattern of `frame style={dotted}`, so both boxes drew a solid frame. Each box now hides its frame and strokes a dotted border line and a dotted title rule in the frame colour
- The banner of a typed page spans the line width for every type name. The type name was centred over the icon circle, and the topic box started 10 mm after the centre of the circle with a width of 0.88 of the text width. A name wider than the circle therefore pushed the banner past the right margin, by 10.29 pt for the English label of the type `diagnostic`, and a name wider than about 51 pt also crossed the topic box. The topic box now starts 3 mm after the circle and the name, and ends at the right margin, inside the frame of `typedpagefull` as on a plain page
- The body of a hint starts one space after its label. The label ended with a control space, and the line break after `\begin{hint}` added a second space. The skin `classic-run-in` now ignores the spaces that open the body
- The continuation lines of a numbered item hang under its first word in the classic look. Formerly, those of a question closed as an environment returned to the margin, and those of a subquestion hung one quad too far. A space after the opening of an environment no longer shifts the first line
