# Scholia Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [Unreleased]

### Added

- The package `semeia`, which provides graphic primitives without meaning or house values. A document loads it without Scholia:
  - `semeia-icons` registers the icon set. `\semeiaicon[height=..., color=...]{<name>}` draws an icon by its name, the stem of its file, in the colour of its key `color`, by default the colour in force. No icon file sets a colour, and the script `scripts/semeia-strip-colors` removes the colours of a new icon. `\semeiaDeclareIcon{<name>}{<file>}` registers or overrides a name. A file name raises an error that names `\semeiaDeclareIcon`
  - `semeia-shapes` draws the inline arrow `\semeiaarrow`, the tapered arrow `\pic {semeia taper arrow={...}}`, the halo `\semeiahalo`, the icon badge (`\semeiabadge`, whose key `icon color` colours its icon, and the TikZ style `semeia badge`) and the circled number (`\semeiacircled` and the TikZ style `semeia circled number`)
  - `\semeiasetup{<component>/<key>=<value>}` sets the defaults of both modules
- A manual of the four packages, with one chapter per package. Each example
  prints its source, then its drawing with `scholia-classic`, and without a look
  where the two drawings differ
- The module `scholia-core`, written in expl3, which loads without the other
  modules of Scholia:
  - `\scholiaDeclareRegistry{<registry>}{required={...}, optional={...}}`
    declares a registry and the properties of its entries, and
    `\scholiaDeclareEntry{<registry>}{<entry>}{<property>=<value>, ...}`
    declares or replaces an entry. A missing required property, an unknown
    property or an unknown registry raises an error
  - `\scholiaEntryProperty`, `\scholiaIfEntryTF` and `\scholiaMapEntries` read
    the entries, the last one in declaration order
  - `\scholiaDeclareAdapter{<class>}{<module>}` declares an adapter module of
    a package, which the core loads at the end of that package for the loaded
    class. The class `*` declares the fallback for a class without a module
  - `\scholiaDeclareSetup{<command>}{<package>}` declares the setup command of
    a package, and `\scholiaDeclareComponent{<package>}{<component>}{<key>=<default>, ...}`
    declares a component with its keys. Every component also accepts the
    eight portable keys of the core, such as `skin`, `color` and `breakable`.
    The core declares `\scholiasetup`
  - A setup command takes `<component>/<key>=<value>` and
    `<component>/engine/<engine>={...}`. `\scholiaSetKeys{<package>}{<component>}{<keys>}`
    applies the keys of one instance, and `\scholiaKeyValue{<key>}` and
    `\scholiaEngineGroup{<engine>}` read them.
    `\scholiaSetupValue{<package>}{<component>}{<key>}` reads a default. Any
    other key raises an error that names the faulty part, and at the end of the
    document one warning lists the engines that received a group but have no
    skin.
    `\scholiaNoteEngineGroup{<engine>}` adds to this warning the engine of a
    group that a package stores outside a component
  - `\scholiaDeclareStrings{<package>}{<code>}{<string>=<text>, ...}` declares
    the strings of a package in one language, and
    `\scholiaDeclareStringFiles{<package>}{<prefix>}` names the prefix of its
    table files. At `\begin{document}`, the core takes the language from the
    key `strings/language` of `\scholiasetup`, or else from `\languagename`.
    Aliases map the language name to a table, and `\scholiaDeclareLanguage`
    adds aliases.
    `\scholiaString{<package>}{<string>}` reads a string, and the key
    `strings/<string>` of a setup command overrides it. A missing language or
    string falls back to English with one information message
  - `\scholiaDeclareForm{<form>}{kind=<kind>, fields={...}, plain=<skin>}`
    declares a form, `\scholiaDeclareSkin{<skin>}{<engine>}` registers a skin
    and activates its engine, and `\scholiaDeclareSkinForm{<skin>}{<form>}{...}`
    gives the code of a skin for one form.
    `\scholiaDeclareTheme{<theme>}{form/<form>=<skin>, role/<role>=<skin>}`
    assigns skins to forms and roles, and the key `skins/theme` of
    `\scholiasetup` orders several themes. Without it, several themes raise
    an error at `\begin{document}`. `\scholiaExtendTheme{<theme>}{...}` adds
    assignments to a declared theme, with the same keys
  - `\scholiaSkinBegin{<form>}{<fields>}` and `\scholiaSkinEnd{<form>}` draw an
    environment form, and `\scholiaSkinUse{<form>}{<fields>}` draws a command
    form or a display form, which stands in a paragraph of its own. The skin
    of an instance is its key `skin`, else the skin that the first theme
    assigns to its role or its form, else the plain skin of the form. A skin
    reads the record of the instance with `\scholiaField{<field>}`.
    `\scholiaSkinOpen{<form>}{<fields>}` draws the opening of an environment
    form that no `\scholiaSkinEnd` closes, and keeps the record of the
    enclosing instance. A command form declared with `box=false` runs the code
    of its skin on the line in progress, without a box, so that the skin
    places its output on the line
  - A declared key whose default is `true` or `false` takes only these values,
    and alone it means `true`
- The module `scholia-blocks`, the block grammar, with the eleven neutral roles
  `error`, `example`, `idea`, `instruction`, `method`, `objective`, `question`,
  `remark`, `summary`, `tip` and `warning`:
  - each role has four forms: a block `\begin{<role>box}[<keys>]`, a mark
    `\<role>mark[<keys>]`, which stands in a paragraph of its own, an inline
    tag `\<role>tag[<keys>]`, and an inline badge `\<role>badge[<keys>]`, the
    sign of the role. Each form takes the portable keys, such as
    `title`, and the keys `provisional` and `number`
  - `\scholiaDeclareRole{<package>}{<role>}{icon=..., label=..., counter=...}`
    declares a role. A role with a counter numbers its instances, and the key
    `number` gives the number of one instance without stepping the counter.
    That instance still resets the counters placed within the counter
  - the keys `block name`, `mark name`, `tag name` and `badge name` of a role
    rename its forms, as in `\scholiasetup{tip/block name=astuce}`. The names
    are defined at the end of the preamble, and a taken name raises an error
    that names its renaming key
  - the key `keys` of a role declares further keys of its component, and the
    key `prepare` names a command that runs at each instance, after the keys
    and the counter. The command gives fields of the record, such as the
    icon or the extras, with `\scholiaBlockFields{<fields>}`
- The module `scholia-plain`, whose skins draw the block, mark, tag and badge
  forms without a box engine, TikZ, a colour or an icon. Each prints the
  label of the role and the provisional mark, from the English and French
  string tables of `scholia`, and the number. Every form but the badge also
  prints the title and the extras
- The module `scholia-math`, with the roles of mathematical exposition
  `definition`, `notation`, `proof` and `theorem`. Their labels enter the
  English and French string tables of `scholia`
- The module `scholia-sequence`, with named sequences of declared stages and
  links:
  - `\scholiaDeclareSequence`, `\scholiaDeclareStage` and `\scholiaDeclareLink`
    declare a sequence, its stages and its links
  - `\scholiasequence` draws a sequence as a list or as a diagram, with an
    optional current stage
  - the readers `\scholiaMapStages`, `\scholiaStageProperty`,
    `\scholiaStageState`, `\scholiaMapLinks` and `\scholiaLinkProperty` give a
    skin the stages, the links and the state of each stage
  - the plain skin draws both forms as a numbered list and sets the current
    stage in bold
- The package `scholia-classic`, the current look on the block grammar, and
  its theme `classic`:
  - `classic-titlebar` draws the block with a title bar and the mark as a
    title-only bar, as the current boxes and marks of the roles
  - `classic-attached` draws the block with a title attached to a dotted
    frame and the mark as a dotted bar, as the current proof box and mark
  - `classic-card` draws the block with a floating label and an icon badge,
    as the current idea card
  - `classic-outlined` draws the block and the mark of `classic-titlebar`
    outlined in a darker tint, with a black heading, as the current summary
    box and mark
  - `classic-caption` draws the block of `classic-attached` in a thinner
    frame, with the label of the role as a small italic caption, as the
    current example illustration
  - `classic-tag` draws the tag as an inline frame that holds the label and
    the number, followed by the title. Once `paideia` has loaded, in either
    order, the skin also draws the resource tag, and the theme assigns the
    skin to that form. An arrow precedes the frame when the key `arrow` is
    `true`
  - `classic-badge` draws the badge as `\semeiabadge` in the colour of the
    role, sized for a line of text
  - `classic-page` draws the banner of a typed page of `paideia` and its
    full-page frame. The banner holds the icon badge and the label of the
    type, then a box for the chapter and the title. Once `paideia` has
    loaded, in either order, the theme takes the skin for both forms
  - `classic-exercise` draws the exercises and the solutions of `paideia`
    in a thin grey frame, with the heading attached to its top left. It draws
    the level of an exercise as stars. `classic-columns` draws the column
    layout of `paideia` with a gap of 18pt and a dotted rule
  - `classic-run-in` draws a mark as an inline frame followed by its title in
    the colour of the role, and a block as a bold heading run into an italic
    body. The theme takes it for the roles `approach` and `hint` of `paideia`,
    and any role takes it through the key `skin`, as in
    `\methodmark[skin=classic-run-in, title=...]`
  - `classic-numbering` draws the numbered items of `paideia` with their
    current markers and hanging indents: a circled, squared or parenthesized
    number, and a statement in a grey box. The theme takes it for the form
    `item`
  - `classic-grading` draws the grade box of `paideia` as the former grade
    box. It also draws the points of a question in brackets at the right
    margin, in the colour of the role `grade`. `classic-tables` draws the tables of
    `paideia`: a grading scale as lines, the rubric as a bordered table
    with a tinted header, and the competency grid and the resource index as
    the former `summaryTable` and `indexTypeTable`
  - `classic-disclosure` draws the placeholders of the answers of `paideia`
    as the former blanks: a dotted underline, drawn by `ulem`, and ellipses
  - `classic-sequence-list` draws a sequence as the current session list,
    with a circled number per stage, and `classic-sequence-diagram` draws it
    as the current outline, with a box per stage and an arrow per link. Once
    `scholia-sequence` has loaded, in either order, the theme takes both skins
  - `\scholiaclassicsetup` sets the keys of the look. Its keys
    `sequence/stage width`, `stage height`, `stage font` and `scale` size the
    diagram, and `sequence/stage skip` spaces the list. Its key `color/darken`
    mixes the titles, their icons, the icons of the badges and the grey texts
    with a percentage of black, 0 by default. With 50, each text reaches a
    contrast of 4.5
  - a heading shows the icon and the title, the label and the number before
    the title when the instance has a number, and the provisional mark
  - the theme assigns `classic-card` to the role `idea`, `classic-attached`
    to `proof`, `classic-outlined` to `summary` and `classic-caption` to
    `example`
  - the colour values of the neutral roles and of the roles of
    `scholia-math`, under the names `scholia-<role>`. The colour of the role
    `summary` takes the value of the former `scholia-summary-light`
  - the colour values of the resource types of `paideia`, under the names
    `paideia-resource-<type>`, with the values of the former type colours,
    and the gold of the star icon of the banner, under the name
    `scholia-classic-icon-star`
  - the palette records of `scholia-classic/palette/`, which hold every colour
    of the look. Chromata compiles them into the committed layers
    `scholia-classic-color-*.tex`, so a document needs no additional tool. The
    colours and their public names are unchanged
- The package `paideia`, the teaching concepts and mechanisms on the block
  grammar:
  - `\paideiaDeclareResourceType{<type>}{icon=<name>, label=<string>}`
    declares or replaces a resource type, with the colour name
    `paideia-resource-<type>` and the label string `resource <type>`
  - `\paideiaresource[<keys>]{<type>}` draws a reference to a resource of the
    type, in the form `resource tag`, and replaces the ten label commands,
    such as `\notionlabel`, and `\summaryRef`. The keys `number`, `title` and
    `arrow` give its number, its title and an arrow that points to the resource. The
    plain skin prints the label and the number in bold, the title in
    parentheses, in brackets
  - the module `paideia-defaults` declares the eleven resource types, with
    `knowledge` in place of `notion` and `selfcheck` in place of `autocheck`.
    `\usepackage[defaults=false]{paideia}` omits the module
  - `\paideiasetup{<component>/<key>=<value>}` sets the defaults of the
    components of `paideia`
  - the environment `typedpage` opens a resource on a new page, with a banner
    that shows its type, its chapter and its title, and replaces
    `\newTypedPage`, `summarypage`, `keypointpage` and `typedpagefull`. The
    keys `type`, `reference`, `chapter` and `title` describe the resource;
    `frame` surrounds its pages with a frame, `rules=false` removes the rules
    of the header and the footer, and `headings=false` removes both.
    `heading color` gives the colour of their texts. The keys
    `typedpage/author` and `typedpage/year` of `\paideiasetup` replace
    `\Author` and `\Year`
  - the environment `exercisebox` replaces `exauto`, `exguided`, `exsemiguided`
    and `exmodel`. Its key `kind` takes `guided`, `semiguided`, `autonomous`,
    the default, or `modeling`, and gives the icon of the exercise; its key
    `level` gives the difficulty. The environment `solutionbox` replaces
    `excorrection`, with the label and the counter of the exercises. Both
    names follow the rule `<role>box` of the blocks, so they leave the names
    `exercise` and `solution` to `xsim` and the class `beamer`
  - the environment `incolumns` replaces `extwocol`, and sets any content in
    columns, with the keys `columns` and `rule`
  - `\approachmark[title=...]` replaces `\approachHint` and its starred form,
    and numbers the approaches. The numbers restart at each exercise and each
    solution. The environment `hintbox`, the block of the role `hint`,
    replaces the environment `hint`
  - `\paideiaDeclareItem{<item>}{counter=..., marker=..., parent=..., numbering=...}`
    declares a numbered item, as an environment and as a bare command that
    runs until the next item. The key `marker` names the marker that a skin
    draws, `parent` numbers the item within a declared item, and `numbering`
    sets the style of its number. The key `statement` of an item sets its
    statement apart from its answer. `paideia` declares `question`, numbered
    within the exercise, and `subquestion`, lettered within the question.
    Both items restart the numbers of the approaches, and replace the
    environments `question` and `subquestion` of `scholia`. The key
    `<item>/name` of `\paideiasetup` renames an item
  - the display form `table`: a skin draws a table from its name, the kinds
    of its columns, a header and the rows that a feature collects
  - `\gradepoints{<points>}` prints the points of a question and replaces
    `\gradeq` and `\gradesubq`. The points are free text, such as `1,5 pt`.
    `\gradeitem` and `\gradetotal` draw the lines of a grading scale inside
    `gradebox`, whose title becomes the key `title`. The environment `rubric`
    replaces `graderubric`, with one row per `\criterion{<label>}{<criteria>}{<points>}`,
    and the key `rubric/name` of `\paideiasetup` renames it. The positional
    widths of `graderubric` are dropped
  - `\answer[<keys>]{<answer>}` prints an answer, or a placeholder in its
    place, and replaces `\solutionBlank`, `\solutionDotsBlank` and
    `\dotsBlank`. The key `policy` prints the placeholder, `blank`, or the
    answer, `shown`. The key `placeholder` selects a line or dots, whose
    sizes the keys `width` and `count` give. A build that defines `\ForceSolutions` prints the
    answers over the key `disclosure/policy` of `\paideiasetup`, and the key
    `policy` of an answer overrides both. The key `disclosure/name` renames
    the command
  - the environment `competencies` of the module `paideia-competencies`
    replaces `summaryTable`. `\competencygroup{<title>}` replaces
    `\summarySection`, and `\competency{<statement>}{<resources>}` replaces
    `\summaryCompetenceStar*` and always draws the empty square. The key
    `competencies/name` of `\paideiasetup` renames the environment
  - the environment `resourceindex{<type>}` replaces `indexTypeTable`, and
    `\resource{<number>}{<title>}` replaces `\indexEntry`. The index takes the
    label, the colour and the icon of its type, and the keys `title`, `color`
    and `icon` replace them. The key `resource index/name` renames the
    environment. The header row of the starred `indexTypeTable`
    is dropped
  - the article adapter `paideia-article` sets the page style of each typed
    page. The header holds the reference and the chapter, and the footer the
    metadata and the number of the page within the typed page. The core loads
    the adapter for the class `article` and for any class without an adapter
    of its own
- The keys `typedpage/name`, `points/name`, `scale/item name` and
  `scale/total name` of `\paideiasetup`, which rename `typedpage`,
  `\gradepoints`, `\gradeitem` and `\gradetotal`. A taken name raises an error
  that names the key
- The command `\scholiaIfStringTF{<package>}{<string>}{<true>}{<false>}`, which
  tests whether a string has a text
- The command
  `\scholiaDeclareName{<package>}{<component>/<key>}{<kind>}{<construct>}{<code>}`,
  which declares a key that holds the name of an environment or of a command.
  The core defines the name at the end of the preamble, and raises an error for
  a taken name or an empty one
- The starred form `\scholiaDeclareComponent*`, which declares a group of
  settings without the keys common to every construct

### Removed

- The interfaces of the single package `scholia` that the four packages do not define, with its load-time options, its page layout, its listing styles and the icons without a registered name. The migration guide gives the replacement of each interface. The release `0.2.0` keeps its former behaviour
- The guides on usage and configuration, which the manual replaces
- Legacy minimalist-theme compatibility APIs introduced in `0.2.0`:
  - package option `minimalistcompat`
  - package `beamer/scholia-minimalist-compat.sty`
  - headline wrappers `\headlineshowsframetitle`, `\headlineshowsprogressbar`
  - summary alias keys such as `concepts`, `exercises`, and `diagnostics`
  - alias `\codeBox`
  - internal `\CommonPath` path-resolution branch in `scholia.sty`
- The icon folder of Scholia in the search path of `graphicx`. A document that draws an icon with `\includegraphics{lightbulb.pdf}` draws it with `\semeiaicon{lightbulb}`
- The TikZ style `icon`, which no module used
- The mathematical helpers of `math/scholia-math.sty`, whose name the module `scholia-math` now takes. A document copies `\StackRel` from commit `8128c09` into its preamble, and loads the TikZ library `tikzmark` for `\tikzmarknode`. Nothing replaces the experimental `\ReplacementArrow` and `ReplacementPicture`
- The icon `message-circle-question-mark-black`. A document draws `message-circle-question-mark` with the key `color=black`
- The headline modes and the deck look of Beamer presentations, with `\setobjective`, `\scholiaBeamerSetup` and `\titlebackground`. The Beamer theme SlateFlow draws the modes as frame layouts, and its theme `SlateFlowPlain` holds the deck look. The banner of SlateFlow lies between the text margins, whereas the banner of `0.2.0` started at the left edge of the page. The migration guide gives the replacement of each command and key

### Changed

- `\usepackage{scholia}` loads the block grammar, the neutral roles and the plain skins, and takes no option. It sets neither the fonts, the margins, the section titles nor the links of the document. Four further lines provide the other features: `scholia-classic` draws the blocks with colours and icons, `scholia-math` declares the mathematical roles, `scholia-sequence` draws sessions and outlines, and `paideia` adds the teaching material
- `scholia-math` and `scholia-classic` work without `scholia` or `paideia`, because the block grammar loads the plain skins
- A default `skin` of the setup that does not draw a form leaves that form to the look, and the log holds one message. The key `skin` of one instance still raises an error
- A declared role without an English label raises an error at `\begin{document}`, which gives the declaration to write
- The key `strings/language` raises an error in the body of a document, where it had no effect
- The key `skins/theme` and each key that holds a name, such as `tip/block name` or `rubric/name`, raise an error in the body of a document. The key of a name also raises an error on one instance. Formerly, these settings had no effect and raised no message
- `\scholiaclassicsetup` raises an error for a key that no drawing reads, such as `sequence/color`. The colour of a sequence is a key of `\scholiasetup`
- The core defines the names of the blocks under the hook label `scholia-core`, formerly `scholia-blocks`
- The packages `scholia`, `scholia-classic` and `paideia` require the LaTeX release of November 2023
- Each package states its own version: `semeia` 0.1.0, `scholia` 0.2.0, `paideia` 0.1.0 and `scholia-classic` 0.1.0. A package that requires another one stops with an error that names the required package and its minimum date, such as `paideia requires scholia of 2026-12-24 or later`, when an older one is installed
- Each package installs into a folder of its own: `tex/latex/semeia/`, `tex/latex/scholia/`, `tex/latex/paideia/` and `tex/latex/scholia-classic/`, formerly one tree under `tex/latex/scholia/`. Each package has its own CTAN archive, which holds the files that TeX reads, the README and the license, and no manual
- The registered icons belong to the package `semeia`, in the files `semeia-icon-<name>.pdf`, such as `semeia-icon-goal.pdf` for the icon `goal`. A document that draws an icon with `\includegraphics` names that file, and `\includegraphics{goal}` no longer draws the icon in a document without its own figure `goal`. `\scholiaicon` accepts the file name or the icon name and draws the icon through `\semeiaicon`. `\scholiaArrow` draws `\semeiaarrow`, `\fadedoval` draws `\semeiahalo`, and the cards, typed pages, summaries and course lists draw their badges and circled numbers with `semeia-shapes`. Every page renders as before
- The icon files set no colour. `\scholiaicon` draws each icon in the colour in force, and its new key `color` overrides it. An icon in the title of a callout takes the colour of its role, and a card draws the icon of its badge in the colour of the card. The star and the outlined down arrow belong to no role and keep the colour that their files carried. Some icons change colour:
  - the icons of the callouts objective, error and instruction, of the exercise boxes and of the grading-scale boxes, formerly black, take the colour of their title
  - the cog of the proof callout takes the gray of its title, lighter than its former gray
  - the icon of a card takes the colour of the card, where it formerly took the colour of the callout role that shares the icon
  - the icon `minimalist-light-bulb` takes the colour of its role `idea` instead of its black outline and yellow fill
- The icons `minimalist-down-arrow-black` and `minimalist-down-arrow-white` are renamed `minimalist-down-arrow` and `minimalist-down-arrow-outline`, after their drawings, a filled arrow and an outlined one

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
- A resource type without an English label raises one error at `\begin{document}`, which gives the declaration to write
- The stars of an exercise, and each other form drawn inside a form, take the skin of the theme when the skin of the instance does not draw them. Formerly, the document stopped with an error
- The mark of the skin `classic-run-in` honours `title align`
- The competency grid fits its line: the check column takes the width of the square, wider than the former column, and the statement and the resources share the rest of the line. The resources column is ragged right, so several references break between lines instead of stretching or overflowing it
- When a resource reference is wider than its line, its title breaks between words; a reference that fits stays in one piece
- The label and text cells of a plain table are ragged right, so narrow columns no longer report underfull lines
- The classic rubric and resource index span their line in any class and inside a box. The former rubric overflowed a default article, a frame of `beamer` and any box, and the former index overflowed any line narrower than 343pt
- The classic look sets its italics in the medium series. Thus, in a bold heading, the mark of provisional content no longer asks for bold italic. The default sans-serif font of `beamer` lacks that shape
- The title of a classic exercise is bold, like its label. The stars of its level stand at the right end of the first line of its heading, and at the right end of its mark. The former stars followed the title, so their place varied with its length
- The criteria of a rubric row start on the line of their label, also when they form a list. The last line of the criteria keeps the padding of the other cells. The former `graderubric` set the criteria one line below the label
- The PDF icons no longer declare a page transparency group, except `minimalist-light-bulb.pdf`, whose drawing uses transparency. A page holds one such group, so pdfTeX warned when a page included more than one icon. The drawing commands of each icon are unchanged. Rendered alone, each icon is identical pixel for pixel. Inside a document, Poppler renders a few edge pixels of some badges differently
- The manual loads the T1 font encoding. The manual now prints the bold italic of exercise titles and the backslash of command names without substituting a font. The title page sets the package name in small capitals, as the source intended
- The title of `excorrection` separates the exercise number from the title with an en dash, as the titles of the other exercise environments do. The title printed an em dash before
- `\scholiaArrow` with `direction=left` draws an arrow that points left, and with `direction=right` an arrow that points right. Both directions were swapped: TikZ rotates counterclockwise, and the code turned the downward arrow by 90° for `left`
- `summarybox` and `gradesummary` draw the dotted frame that they request. tcolorbox fills its frame, and a fill ignores the dash pattern of `frame style={dotted}`, so both boxes drew a solid frame. Each box now hides its frame and strokes a dotted border line and a dotted title rule in the frame colour
- The banner of a typed page spans the line width for every type name. The type name was centred over the icon circle, and the topic box started 10 mm after the centre of the circle with a width of 0.88 of the text width. A name wider than the circle therefore pushed the banner past the right margin, by 10.29 pt for the English label of the type `diagnostic`, and a name wider than about 51 pt also crossed the topic box. The topic box now starts 3 mm after the circle and the name, and ends at the right margin, inside the frame of `typedpagefull` as on a plain page
- The typed-page header and footer appear only on typed pages. Loading Scholia in an article set the page style `fancy` for the whole document and filled it with the typed-page fields, so every other page printed `Ref.:` without a value, a lone metadata comma and a page number one higher than the physical page. Other pages now keep the page style of the document. The footer of a typed page prints the comma only between a non-empty author and a non-empty year
- The header of a framed typed page prints the chapter, as the header of every other typed page does. The former `typedpagefull` set the chapter inside the group of its frame, whereas LaTeX prints the header outside that group. Thus the header showed no chapter
- `paideia` loads under the class `exam`. Its article adapter loaded `fancyhdr`, which stops under a class that defines `\lhead`. The adapter now writes the header and the footer of a typed page without that package, so the section marks of the document also keep their definitions. A document that uses commands of `fancyhdr` loads the package itself. The class `exam` also defines `solutionbox`, so the adapter `paideia-exam` names the block of `paideia` `paideiasolutionbox` under that class. The key `solution/block name` of `\paideiasetup` gives another name
- The body of a hint starts one space after its label. The label ended with a control space, and the line break after `\begin{hint}` added a second space. The skin `classic-run-in` now ignores the spaces that open the body
- The continuation lines of a numbered item hang under its first word in the classic look. Formerly, those of a question closed as an environment returned to the margin, and those of a subquestion hung one quad too far. A space after the opening of an environment no longer shifts the first line
- When a nested item follows a text, it starts a line of its own, under the text of its parent. Formerly, it ran into the last line of that text. Directly after the number of its parent, it still joins that line. The text of an item with a title starts under the title, not at the margin. A `\label` after the number of an item no longer shifts the first line
- The heading of a plain block breaks across lines. The block set its heading as the label of a list item, a box that does not break, so a heading longer than the line or than a column ran into the margin with an overfull box. LaTeX also held that label back until the first paragraph of the body, so a mark that opened the block ran into the heading. The heading now forms the first words of the first paragraph

---

## [0.2.0] - 2026-03-20

### Added

- **Beamer headline modes** (`beamer/scholia-headline.sty`):
  - Three mutually exclusive modes: `objective` (default), `frametitle`, `progressbar`
  - Keyed configuration via `\scholiaBeamerSetup{headline mode=progressbar}`
  - Progress-bar mode: thin colored bar in headline, underline frametitle with optional circled frame number
  - Configurable keys: `progress color`, `progress background color`, `progress thickness`, `frametitle underline color`, `show frame number`
  - Legacy wrappers: `\headlineshowsframetitle`, `\headlineshowsprogressbar`
- **Beamer utilities** (`beamer/scholia-utilities.sty`):
  - `\titlebackground{image-path}` — full-bleed background image overlay
  - `\bottomtext{text}` — push footnote-size text to slide bottom
  - `\fadedoval[keys]{text}` — faded elliptical region with key-driven interface
- **Card callout family** (`cards/scholia-cards-framework.sty`, `cards/scholia-cards-types.sty`):
  - New visual family: floating label + circular icon badge layout
  - Generic `cardbox` environment with pgfkeys configuration
  - Type registration via `\NewScholiaCardType`
  - Built-in preset: `ideacard` (neutral gray, flat lightbulb icon)
- **Shared icon helper** (`base/scholia-graphics.sty`):
  - `\scholiaicon[height=..., raise=..., fallback={...}]{filename}` — unified icon inclusion with `noicons` fallback
  - Internal `\scholia@icon@render` for framework code
  - Icon constants moved from `base/scholia-factories.sty` to `base/scholia-graphics.sty`

- **Installed-package safety**:
  - Renamed generic internal module filenames that shadow standard packages in a TDS install (`graphics.sty`, `layout.sty`, `article.sty`, `outline.sty`)
  - Installed-use loading through `\usepackage{scholia}` now works from the generated TDS tree without `\CommonPath`
- **Minimalist compatibility layer** (`beamer/scholia-minimalist-compat.sty`):
  - Opt-in via `\usepackage[beamer,minimalistcompat]{scholia}`
  - Symbol command aliases: `\downarrowblack`, `\lightbulb`, `\observation`, etc.
  - `ideaboxgray` environment alias
- **New icons**: 10 flat-style icons imported with `minimalist-` prefix
- **New color**: `scholia-idea` (neutral gray for idea cards)
- **New package option**: `minimalistcompat` — enables compatibility aliases

### Changed

- `base/scholia-beamer.sty` is now a thin loader; feature logic lives in `beamer/scholia-headline.sty` and `beamer/scholia-utilities.sty`
- Internal Scholia submodules now use unique `scholia-*` basenames and load through `\RequirePackage`, so package boundaries are enforced without `framework.sty`/`types.sty`/`main.sty` collisions

### Fixed

- Headline mode switching now restores the default frametitle template when documents return to `objective` mode
- `cardbox`, `\scholiaicon`, and `\fadedoval` now reset keyed state for each invocation instead of leaking values across calls
- Summary tables now resolve legacy fiche names through the typed-page registry, so summary banners, references, and typed pages share one type configuration
- `noicons` now suppresses icon asset loading consistently across callouts, exercises, grading tools, typed pages, summaries, and beamer banners
- `minimalistcompat` now supports the legacy `\setTitleBackground` workflow and the original five-argument `\fadedoval` form used by migrated decks
- `base/scholia-graphics.sty` now advertises only distributed PDF icon paths; runtime icon references are PDF-only, so the unshipped PNG fallback is gone
- `build.lua` now typesets the manual and regression fixtures during `l3build ctan` and preserves the nested source tree in the generated TDS archive
- `l3build manifest` now derives the TDS and CTAN file listings from the declared package layout, so those sections stay populated from a clean checkout
- `l3build check` now executes the standalone regression suite, recorder audits, and generated-TDS installed-use smoke compile through `checkinit_hook`
- Release metadata and manual examples now match the shipped module names, version/date headers, and semantic color names

---

## [0.1.1] - 2026-02-02

### Added

- **Interactive hide/reveal module** (`interactive/scholia-interactive.sty`):
  - `\hide{content}` — Clickable hidden content with dotted underline placeholder
  - `\hide[color]{content}` — Custom reveal color support
  - `\hideNoUnderline{content}` — Hidden content without underline indicator
  - `\Hide{hide-slides}{show-slides}{content}` — Beamer integration with slide overlays
  - Uses PDF Optional Content Groups (OCG) via `ocgx2` package
  - Works with both text and math modes
- **New package option**: `interactive` — Enables OCG-based hide/reveal features
- **New package option**: `solutions` — Shows solutions in exercises

### Technical

- New colors in `base/scholia-colors.sty` for hide/reveal functionality
- Test files in `tests/` directory for interactive features

### Credits

- Interactive module based on implementation by Réginald Bayle

---

## [0.1.0] - 2026-01-31

### Added

- **Package structure**: Main entry point `scholia.sty` with modular sub-packages
- **Callout system**: 13 callout types with `*box` and `*title` variants
  - `definitionbox`, `theorembox`, `proofbox`
  - `warningbox`, `errorbox`, `tipbox`
  - `methodbox`, `notationbox`, `objectivebox`
  - `summarybox`, `remarkbox`, `questionbox`, `instructionbox`
- **Exercise environments**:
  - `exguided`, `exsemiguided`, `exauto`
  - `exmodel`, `excorrection`
  - `\exstep` command for numbered steps
- **Grading tools**:
  - `gradebox`, `gradetable`, `gradesummary`, `graderubric`
  - Point tracking with `\gradeitem`, `\gradetotal`
- **Numbering system**:
  - `step`, `substep`, `question`, `subquestion` environments
  - `\q` and `\subq` shorthand commands
- **Fiche system**: Worksheet document layouts with cross-referencing
- **i18n support**: French (default) and English localizations
- **Package options**: `french`, `english`, `beamer`
- **Icons**: Lucide icon set (ISC License)

### Technical

- LPPL 1.3c license
- Proper `\ProvidesPackage` declarations with version metadata
- Modular architecture: 14 sub-packages for individual feature loading
- Class detection for article/beamer conditional features
- Dependency declarations via `\RequirePackage`

---

*Maintained by Esther Poniatowski <esther.poniatowski@ens.psl.eu>*
