# Source boundary

**Status:** Accepted on 2026-12-05. Amended on 2026-12-06 after an independent review of the record, and on 2026-12-07 after the decisions of the [decision log](refactoring-handoff.md#decision-log). This version replaces the record accepted at commit `afcfa2b`.

This record assigns each functionality of the Scholia repository to one owner and fixes the interfaces between owners. The repository ships four packages, and each package admits its members by one rule:

- `semeia` provides graphic primitives without meaning or house values, which a document places among its content or inside figures: icons, arrows, halos, icon badges and circled numbers;
- `scholia` provides semantic blocks and sequences for any document, with a neutral rendering;
- `scholia-classic` provides one look for the forms of `scholia` and `paideia`: the look of the current repository;
- `paideia` provides the teaching concepts and mechanisms common to teachers, with a default configuration that a document can omit or override.

SlateFlow, a Beamer theme, leaves this repository for a repository of its own, because it serves presentations without Scholia. The packages `semeia`, `scholia-classic` and `paideia` also move to repositories of their own, because each package is published for its own users, with its own releases and issues. This repository keeps `scholia`.

## Criteria

The source boundary must satisfy these criteria:

- Each functionality has one owner, chosen by the concern that it implements, not by the file that holds it today.
- Two variants that differ only by data share one command, and a registry entry or a key distinguishes them.
- Dependencies point from concrete code toward declared interfaces, and the dependency graph is acyclic.
- A package holds concepts or a look, never both. A feature can be tested with a skin made only for tests, and no package of concepts loads a box engine, a drawing package or an icon.
- Each name of `semeia` and `scholia` reads as native in a document of another domain, such as a business presentation for a name born in teaching.
- A document or a theme changes a default through a key, a registry entry or a skin registration, without new package code.
- A package may ship a default configuration drawn from one consumer, as a module that a document can omit or override, once the configuration serves other users.
- An interface persists only under the [persistence rule](#^persistence-rule). Current use by a document is not a reason to persist.
- Each package remains usable without a private checkout, without Diakosmos and without SlateFlow.

## Alternatives

The former plan gave each feature family its own contract and its own renderer, with 17 contracts and 16 renderers in all. Under that plan, a theme that restyles every block implements every renderer, and a new block type costs a contract, a renderer and a fixture. The plan wins only if a theme must draw some family outside a box. None of the observed families requires such a geometry: callouts, labels, cards, exercise frames, grade boxes and summaries differ by colour, icon, title and a small set of box layouts.

Instead, Scholia uses one block grammar. A block combines a role and a skin, and it appears in one of four forms. A skin implements a form through an interface that names no box engine. A theme is a set of skins, so one skin restyles every role. The current look is one such theme, `scholia-classic`, and each package of concepts ships a plain skin for each of its forms, so that a document renders without any theme. This route requires the grammar before any source moves, and the first implementation tests the skin interface on one engine only.

## Owners

Each concern has one owner. A concern that serves the documents of one consumer belongs to that consumer.

| Concern | Owner |
| --- | --- |
| graphic primitives without meaning or house values, placed among content or inside figures: icons, arrows, halos, icon badges and circled numbers | `semeia` |
| registries, keys, string lookup, the skin interface and the adapter registry | `scholia`, core module |
| semantic blocks: roles, forms and their declaration, with the neutral roles | `scholia`, blocks module |
| roles of mathematical exposition | `scholia`, mathematics module |
| ordered sequences of stages with one current stage | `scholia`, sequence module |
| neutral rendering of each form, without a box engine, TikZ or icons | the package that declares the form, in its plain skins |
| the current look: skins, colour values and drawing of icons for the forms of `scholia` and `paideia` | `scholia-classic` |
| teaching mechanisms: the resource-type registry and the resource index, typed pages, numbered items with reset relations, grading marks, the competency grid and disclosure of solutions | `paideia` |
| teaching concepts common to teachers: exercise, solution, hint, question item, approach and grade | `paideia` |
| default teaching configuration: eleven resource types | `paideia`, default module |
| frame chrome of Beamer slides: frame layouts, progress, title band and the plain deck look | SlateFlow, in its own repository |
| typography, page geometry and section numbering of a consumer's documents | the consumer's preamble |
| commands that serve the documents of one consumer: short aliases, code-listing styles, special symbols and names that only select a variant offered through a key | the consumer's preamble |
| bridges, the code that connects two general packages, such as the registration of the card of a Beamer theme as a skin of `scholia` | the consumer's preamble or house style, as the [dependency criterion](#^dependency-direction) states |
| behavior that a standard package already provides | that package |

^owners

A primitive belongs to `semeia` when it carries no meaning and no house value, whether a document places it among its content or inside a figure. Figure elements of a discipline, page composition and house-tuned values stay with their owners. Thus Diakosmos keeps its three-dimensional axes, its page canvas, the layered shadow of its panels and its tuned styles, and its tapered arrow moves to `semeia`.

## Packages and modules

| Package | Module | Owns | Requires |
| --- | --- | --- | --- |
| `semeia` | `semeia-icons` | the icon set, the icon-name registry, `\semeiaDeclareIcon` and `\semeiaicon` | `graphicx`, `xcolor` and `pgfkeys`; neither Scholia nor Diakosmos |
| `semeia` | `semeia-shapes` | the inline arrow `\semeiaarrow`, the halo, the icon badge, the circled number, and the tapered arrow as a TikZ `pic` | TikZ; `semeia-icons` for the badge; neither Scholia nor Diakosmos |
| `scholia` | `scholia-core` | the registry mechanism, the adapter registry, `\scholiasetup`, string lookup, the skin interface | no box engine and no drawing package |
| `scholia` | `scholia-blocks` | the block grammar, the neutral roles, the declared keys `provisional` and `number`, the declaration command | `scholia-core`, `scholia-plain` |
| `scholia` | `scholia-plain` | the plain skins of the block, mark, tag and badge forms | `scholia-core` |
| `scholia` | `scholia-math` | the roles of mathematical exposition | `scholia-blocks` |
| `scholia` | `scholia-sequence` | named sequences of declared stages and links, the current stage and stage states, with a list as the plain skin of both sequence forms | `scholia-core` |
| `scholia-classic` | its skin modules | the skins of the current look for the forms of `scholia` and `paideia`, the colour values, the drawing of icons and the sequence diagram | `scholia-blocks`, `tcolorbox`, TikZ, `semeia` |
| `paideia` | its feature modules | the teaching mechanisms and concepts listed under [owners](#^owners), each declared on the block grammar, with plain skins for the forms of `paideia` | `scholia` |
| `paideia` | `paideia-defaults` | the eleven resource types | the feature modules of `paideia` |

A base file of `semeia` defines `\semeiasetup`, and both modules load it and take their defaults from it. Both modules belong to the skins layer, because `semeia` holds no semantic state.

`\usepackage{scholia}` loads `scholia-core`, `scholia-blocks` and `scholia-plain`, so a document renders every block without a theme. The module `scholia-blocks` loads `scholia-plain`, the plain skin of its four forms, so `scholia-math` and `scholia-classic` also work alone. A document loads `scholia-math` and `scholia-sequence` separately when it uses them. `\usepackage{paideia}` loads `scholia`, the teaching features and `paideia-defaults`. A load key of `paideia` omits `paideia-defaults`, and a document redeclares any entry of that module with the declaration command.

`\usepackage{scholia-classic}` loads the current look. The package declares the theme `classic`, and that theme assigns a skin to each form of a role. The package requires `scholia-blocks`, because at `\begin{document}` the core rejects any skin of an undeclared form. The package registers the skins of the forms of `scholia-sequence` and `paideia` through the hooks `package/scholia-sequence/after` and `package/paideia/after`. In each hook, it adds these skins to the theme `classic` with `\scholiaExtendTheme`. Thus the load order does not matter, and neither package depends on the look.

The direction of each dependency between packages follows two references. The Stable Dependencies Principle reads "Depend in the direction of stability" (R. C. Martin, column "Engineering Notebook", *C++ Report*, February 1997; *Clean Architecture*, Prentice Hall, 2017, chapter 14). A general package serves the documents of many consumers, whereas a house style serves the documents of one consumer and changes with them. Hence a house style may depend on a general package, and a general package never depends on a house style. The Composition Root places the code that connects independent modules in the application, near its entry point, and never in a library (M. Seemann, "Composition Root", 2011, <https://blog.ploeh.dk/2011/07/28/CompositionRoot/>; *Dependency Injection in .NET*, Manning, 2011). For a document, the composition root is its preamble, or the house style that its preamble loads.
^dependency-direction

Thus SlateFlow and `scholia`, two general packages, hold no dependency between them in either direction. The code that connects them, a *bridge*, belongs to a composition root, so SlateFlow ships no bridge to `scholia`. A bridge differs from an adapter of the [adapter registry](#adapters): an adapter connects one package to one document class. A house style such as Diakosmos belongs to its consumer, so it may hold bridges. A bridge of Diakosmos registers a card, its own or the card of SlateFlow, as a skin of `scholia` through the hook `package/scholia-core/after`. That hook runs when `scholia-core` loads, and immediately when `scholia-core` loaded earlier, so the skin takes effect in either load order. Within this repository, `scholia-classic` requires `scholia`. It also draws the forms of `paideia`, through a package hook, without requiring `paideia` at runtime; its checks and its manual require `paideia`. Both relations point from the look toward the concepts: a look changes with its drawings, whereas the roles and forms of `scholia` and `paideia` stay stable.

SlateFlow holds the frame chrome that this repository held before the transfer. One outer theme draws the headline, the frame title and the footline, and a presentation loads it alone with `\useoutertheme{SlateFlow}`. The option `layout` of this theme selects one of four layouts: `ribbon`, `banner`, `title-banner` or `progress-bar`. Each layout sets the templates of the three Beamer elements `headline`, `frametitle` and `footline`. Two outer themes cannot combine, because the last one loaded sets these three templates. Therefore the former headline modes are layouts of the theme that also draws the section ribbon of SlateFlow.

The last three layouts draw the former headline modes. The mode `objective` becomes the layout `banner`, which draws an icon and a statement. The command `\SlateFlowBannerStatement` sets the statement, and the Beamer template `slateflow banner icon`, empty by default, sets the icon. The mode `frametitle` becomes the layout `title-banner`, because `frametitle` already names the Beamer element, and the mode `progressbar` becomes `progress-bar`. The former deck look forms a plain colour theme and a plain font theme. The theme `SlateFlowPlain` composes both with the layout `banner`, so that presentations do not repeat the composition. No command replaces `\titlebackground`, because the Beamer template `background canvas` draws the same image.

A statement in the banner serves presentations of every domain, such as the objective of a lesson or the goal of a meeting. Therefore the banner command belongs to SlateFlow, under the neutral name `\SlateFlowBannerStatement`. Neither `scholia` nor `paideia` defines a command for the banner. The name `\setobjective` serves the teaching presentations of one consumer. The [owners table](#^owners) assigns such a command to the preamble of the consumer. Therefore that preamble will define `\setobjective` on the banner command and set the icon of the banner before its presentations migrate. The rewrite script replaces each `\setobjective` with the banner command, except in a document that loads a package or a preamble file listed in the option `--keep` of the script. The migration of that consumer lists its preamble file in that option, so its presentations keep `\setobjective`. The published script names no consumer.

Inside each package, the code falls into four layers. One owner test assigns each choice.

| Layer | Owner test | Owns | Must not own |
| --- | --- | --- | --- |
| Core | How do the parts compose? | registries, keys, lookup and the skin interface | semantic or visual policy |
| Features | What does a structure mean and do? | public commands, state, behavior and registry entries | rendering or class calls |
| Skins | How does a form look? | visual tokens, assets and implementations of the skin interface | semantic state or class calls |
| Adapters | How does a feature use one document class? | calls to the `article` or `beamer` interface | semantic roles or visual values |

## Interfaces

### Registries

Packages use the registry mechanism of the core through five commands:

- `\scholiaDeclareRegistry{<registry>}{required={…}, optional={…}}` declares a registry and the properties of its entries;
- `\scholiaDeclareEntry{<registry>}{<entry>}{<property>=<value>, …}` declares an entry, and declaring the same entry again replaces all its properties and keeps its place in the order;
- `\scholiaEntryProperty{<registry>}{<entry>}{<property>}` expands to the value of a property, or to an empty value for an optional property absent from the entry;
- `\scholiaIfEntryTF{<registry>}{<entry>}{<true>}{<false>}` expands to `<true>` when the registry holds the entry and to `<false>` otherwise;
- `\scholiaMapEntries{<registry>}{<command>}` applies `<command>{<entry>}` to each entry, in the order in which the entries were first declared.

Amended on 2026-12-10: the commands of the registry mechanism.

The packages declare these entries:

- `scholia` declares the neutral roles `error`, `example`, `idea`, `instruction`, `method`, `objective`, `question`, `remark`, `summary`, `tip` and `warning`, and its plain skins;
- `scholia-math` declares the roles of mathematical exposition: `definition`, `theorem`, `proof` and `notation`;
- `paideia` declares its own roles `exercise`, `solution`, `approach`, `hint` and `grade` in the same block-role registry;
- `paideia` declares the registry `exercise kind`, with the kinds `guided`, `semiguided`, `autonomous` and `modeling`, each with its icon;
- `paideia` declares the resource-type registry, and `paideia-defaults` declares eleven resource types in it.

A role of `scholia` passes one test: its name and its label read as native in a document of another domain, such as a business presentation. The roles of mathematical exposition serve mathematical documents of research and of teaching alike, so they form a module of `scholia` rather than a part of `paideia`.

A role entry holds a colour name, an icon name and a label string, and names its package, whose string table holds the label. A resource-type entry holds the same three properties. Each entry carries one icon for every form, and a document overrides the icon by key.

Each registry owns its entries, and no entry reuses the colour name or the forms of an entry in another registry. Each registry also derives its names by its own pattern, so a role and a resource type of the same name, such as `method` or `exercise`, never produce the same name:

- a role entry names its colour `<package>-<role>`, such as `scholia-warning` and `paideia-exercise`, and its forms `<role>box`, `<role>mark`, `<role>tag` and `<role>badge`;
- a resource-type entry names its colour `<package>-resource-<type>`, such as `paideia-resource-knowledge` and `paideia-resource-exercise`, and the name `resource <type>` of its label string in the string table of `paideia`. The entry produces no command of its own: the single command `\paideiaresource{<type>}` draws the form `resource tag` of `paideia` for every resource type, with the keys `number`, `title` and `arrow`. `paideia` declares the form with `box=false`, and each skin keeps a tag that fits its line in one box, and lets a longer tag break between the words of its title.

The resource types differ only by data, so one command with the type as argument serves all of them, as the criteria require. A look defines the value of each colour name that its skins read, as the [palette gate](#palette-gate) states for `scholia-classic`, and a document redefines a name after loading the look to apply its own palette. A plain skin reads no colour.

A role entry may also name a counter. The block grammar steps that counter at each instance of a form of the role, and fills the title slot `number` with the counter value. A `\label` inside the instance records that value. The declared key `number` replaces that value for one instance, and that instance leaves the counter unchanged. A package resets the counter of a role with the standard command `\counterwithin*`. An instance numbered by key still opens a new unit, so the grammar resets the counters placed within the counter of its role. The roles `exercise` and `solution` of `paideia` name one counter, `paideia-exercise`, and one label string, so that the solutions of a sheet follow the numbering of its exercises. The counter does not take the name `exercise`, because `xsim` defines a counter of that name. The role `approach` names the counter `paideia-approach`, placed within `paideia-exercise`. Thus the approaches restart at each exercise and each solution. The items `question` and `subquestion` also restart that counter, as the section [items](#items) states.

Amended on 2026-12-10: the package of a role entry, and the instance that gives its number by key. Amended on 2026-12-11: the label string and the form of a resource type; the counters reset by an instance numbered by key, and the counter of the approaches.

### Blocks

A block combines two axes:

- the *role* states what the block means, and selects its colour, icon and label;
- the *skin* selects how the block is drawn.

A positive or a negative variant of content is a role of its own, such as `improvement` or `failure`. A document or a package declares such a role with the declaration command. The portable key `provisional` marks content that is not final, such as a draft, a pending task, an open question or a hypothesis. Every skin renders it, for example with a dashed border.

A block appears in one of four forms: a *block* environment, a title-only *mark*, an inline *tag* and an inline *badge*. The badge draws the sign of the role: a look draws the icon of the role entry in its colour. In contrast, `\semeiabadge` takes an icon and a colour as arguments and carries no meaning. By default, the declaration command names the block form `<role>box`, the mark form `<role>mark`, the tag form `<role>tag` and the badge form `<role>badge`. A declaration may give an explicit name instead. The roles of `paideia` keep the default names, such as `exercisebox` and `solutionbox`. Bare names such as `solution` would clash with the many classes and packages that define them, `beamer` and `xsim` among them. Kind, level, skin and colour are keys with defaults, never parts of a name. For example, an exercise is `\begin{exercisebox}[kind=guided, level=2]`, and `autonomous` is the default kind. A consumer that wants a shorter name declares it in its own preamble with the same declaration command. `paideia` also declares the column layout `incolumns`. The layout sets exercises or any other content in columns, and takes the keys `columns` and `rule`. It is the form `columns` rather than a role: a role states what its content means, whereas the layout only arranges its content.

Each form takes its options as keys in one optional argument. Thus the four forms share one syntax: `\begin{tipbox}[title=…, provisional]`, `\tipmark[title=…]`, `\tiptag[title=…]` and `\tipbadge[…]`. The rewrite script turns the title argument of a current call, `[<title>]`, into `[title={<title>}]`. A mark stands in a paragraph of its own, as the [skin interface](#skin-interface) states, whereas a tag stays in the line.

A package declares each of its roles with `\scholiaDeclareRole{<package>}{<role>}{<keys>}`. The command takes nine keys:

- `icon`, the icon name of the role, required;
- `label`, the name of the string that holds the label, by default the name of the role;
- `counter`, the name of an existing counter;
- `block name`, `mark name`, `tag name` and `badge name`, the names of the four forms in place of the default names;
- `keys`, further keys of the component of the role, with their defaults, such as `{kind=autonomous, level=}`;
- `prepare`, a command that prepares each instance of the role.

The command enters the role in the role registry with the colour name `<package>-<role>`. The command also declares the role as a component of the setup command of the package. That component holds the defaults of two kinds of keys:

- the portable keys `color` and `icon`, whose defaults come from the role entry;
- the declared keys `provisional`, `number`, `block name`, `mark name`, `tag name` and `badge name`, and the keys that the key `keys` declares.

Thus a document renames a form in its preamble, such as `\scholiasetup{tip/block name=astuce}`. The command raises an error for an unknown key, for a missing icon and for a role declared twice.

At each instance of the role, the grammar first applies the keys of the instance and steps the counter. It then runs the command of the key `prepare` inside the group of the instance. The command reads the keys with `\scholiaKeyValue`, and gives further fields of the record with `\scholiaBlockFields{<fields>}`. These fields follow the fields of the grammar, so they replace the empty `extras` or the icon of the role entry. Thus `paideia` turns the key `kind` of an exercise into the icon of the kind, and the key `level` into the form `exercise level` in the field `extras`. A role without the key `prepare` passes its fields unchanged.

Amended on 2026-12-11: the keys `keys` and `prepare` and the command `\scholiaBlockFields`, and the explicit name of the role `hint`.

Amended on 2026-12-15: the roles `exercise`, `solution` and `hint` of `paideia` take the default names `exercisebox`, `solutionbox` and `hintbox`.

Amended on 2026-12-10: the syntax of the three forms, the paragraph of the mark, and the keys of the declaration command.

### Items

An *item* is a numbered unit of text inside an exercise or a method, such as a question. A role names a type of content, such as a warning, and a block draws a frame around its text; an item does neither. A package or a document declares each item with `\paideiaDeclareItem{<item>}{<keys>}`. The command takes four keys:

- `counter`, the name of an existing counter, required;
- `marker`, the name of the marker that a skin draws, required;
- `parent`, the item in which the item nests;
- `numbering`, the representation of the counter: `arabic`, `alph`, `Alph`, `roman` or `Roman`.

Each item of the parent restarts the counter of the nested item. A nested item cannot itself be a parent: the former numbering has two levels, and each skin would need a layout for a third. `paideia` declares the item `question` on the counter `paideia-question`, placed within `paideia-exercise`. The package also declares the item `subquestion`, nested in `question` and lettered. Each question and each subquestion restarts the counter `paideia-approach`. A consumer declares its own items, such as the steps of a method, with the same command.

A document opens an item as an environment, `\begin{question}[<keys>]`, or as a bare command, `\question[<keys>]`. The text of a bare item runs until the next item or the end of the paragraph. The thoth corpus calls `\question` bare 88 times. The keys of an instance are the portable keys and the key `statement`. That key sets the statement of a question apart before its answer, and replaces `\qstatement`. The setup of `paideia` holds one component per item, named after the item. The key `name` of that component renames both the environment and the bare command.

The form `item` is an environment form with the fields `number`, `marker`, `parent marker`, `joined` and `statement`. Its skin draws the whole opening of the item: the marker, the hanging indentation and the statement. The layout belongs to the skin, because the indentation follows the width of the marker that the look draws. A bare call runs the begin code through `\scholiaSkinOpen`. After the begin code, that command restores the record of the enclosing instance. Otherwise a bare question inside an exercise would replace the record of the exercise, and `\end{exercisebox}` would find the record of an item.

The field `joined` is `true` for a nested item that directly follows the opening of its parent, and `false` for every other item. Both looks set a joined item on the line of its parent, and start a paragraph for every other nested item. The mechanism decides the value, because only the mechanism knows where the opening of the parent ended. Each opening ends with a penalty that takes no width and forbids a line break, and the mechanism reads that mark when the next item opens. A `\label` directly after an opening would hide the mark, so the kernel hook `label` sets the mark again after it.

The mechanism uses neither a list environment nor `enumitem`. A list environment opens with `\begin` and closes with `\end`, so it cannot serve the bare call. A list also sets its own spacing and indentation, and the classic look reproduces the former numbering only after undoing both.

The classic look measures each marker as it draws it, in the font in force. Thus the continuation lines of an item hang under its first word. The fixed widths of the former numbering missed the text of a nested item. An item closed as an environment ends its paragraph. In both looks, the text below the title of an item starts under the title. The mechanism ignores the spaces between the opening of an item and its text, also around a `\label`.

Amended on 2026-12-15: the item mechanism, its form and the bare call. Amended on 2026-12-18: the layout of the classic items, the field `joined` and the text below a title.

### Grading

The module `paideia-grading` prints the points of a question, the grading scale of an exercise and the rubric of an assessment. The points and the tables are forms, so a look decides where the points stand and how it rules a table.

The form `points` is a command form with the field `points`. `\gradepoints{<points>}` replaces `\gradeq` and `\gradesubq`. The command takes the points as free text, such as `1,5 pt`, so that a document writes the unit and the decimal mark of its language. The package declares the form with `box=false`, so its skin places the points on the line in progress. The plain and classic skins set them at the right margin, whereas another skin may set them in the margin of the page.

The form `table` is a display form with four fields:

- `table`, the name of the table, such as `scale` or `rubric`; a skin draws a name that it does not know in its generic layout;
- `columns`, the kind of each column: `label`, `text`, `points`, `score` or `check`;
- `header`, the cells of the header row, empty for a table without a header;
- `rows`, the rows of the table.

A feature writes each row as `\paideia_table_row:nn {<kind>}{<cells>}`, with the kind `entry`, `group` or `total`. A group row holds one cell, and that cell spans the columns. A skin reads the rows through `\paideia_table_map_rows:n`. That command applies the code of the skin to the kind and the cells of each row. The feature collects the rows before it calls the skin, and the skin builds the whole table at once. In an alignment, `\hline` and `\rowcolor` must open a row before any assignment. A document command sets its keys before it draws, so a skin cannot draw each row when the document gives it. No page breaks after a title, a header or a group row. A skin ends such a row with `\\*`, and draws the rule below it with `\paideia_table_unbroken_rule:`. The command `\hline` of `longtable` would allow a page break inside that rule.

A skin draws a long table with `\paideia_table_longtable:nn {<columns>}{<rows>}`. In one column, that function calls `longtable`. In two-column text and in `multicols`, `longtable` raises an error, because its output routine repeats the header in one column only. There, the function sets the table in a box and releases the rows into the column. The column then breaks between the rows as a page does, and the header stands once. Both tools live in `paideia/src/skins/paideia-tables.tex`, which the table skins share.

The grade box is `gradebox`, the block of the role `grade`. Inside it, `\gradeitem{<label>}{<points>}` draws one line of a grading scale, and `\gradetotal{<points>}` its total. Each line is a table `scale` of one row, so the lines of a scale need no environment of their own. The environment `rubric` replaces `graderubric`, and `\criterion{<label>}{<criteria>}{<points>}` adds one of its rows. The rubric is a table `rubric` with the columns `label`, `text` and `score`, under a header of three strings. The key `rubric/name` of `\paideiasetup` renames the environment. The skin sets the widths of the columns, so the rubric drops the positional widths of `graderubric`.

The plain skin draws every table in one layout. The classic look draws the grade box and the points with the skin `classic-grading`, and the tables with the skin `classic-tables`. That skin draws a scale as lines, and every other table as a bordered table with a tinted header. When a table sets columns, it spans the line, in any class and inside a box. The skin computes the widths of the columns from `\linewidth`. The skin first subtracts the padding of each column and the vertical rules. Then the skin gives each right-aligned column the width of its widest cell, as for the points of a rubric. The label column and the text columns share the remaining width in the former ratio of 0.22 to 0.85. On a narrow line, the label column of both skins widens to the longest word of its header, as far as the text columns keep the longest word of theirs. The former rubric took fixed fractions of `\textwidth`, so it overflowed a default article, a frame of `beamer` and any box. In both skins, a title or a group row longer than the line wraps, and a shorter one keeps its natural width. The section [Competency grid and resource index](#competency-grid-and-resource-index) describes the layouts of those two tables.

In the bordered layout, a text cell starts as a minipage starts, so that a list opening the cell adds no space above its first line. Therefore, the criteria of each row start on the line of its label. The strut of the table pads their last line as it pads the other cells.

Amended on 2026-12-15: the forms `points` and `table`, the grade box, the scale and the rubric.

Amended on 2026-12-15: the first line of a text cell. The former rubric set that line one line below the label.

Amended on 2026-12-16: the widths of the columns of the classic tables.

### Competency grid and resource index

The module `paideia-competencies` prints the competency grid of a chapter. The module `paideia-resources` prints the resource index of a chapter. Each draws its table on the table form.

The environment `competencies` replaces `summaryTable`, and two row commands serve inside it:

- `\competencygroup{<title>}` replaces `\summarySection` and adds a group row;
- `\competency{<statement>}{<resources>}` replaces `\summaryCompetenceStar*` and adds an entry row.

The grid is a table `competencies`. Its columns are `check`, `text` and `text`, and its header holds an empty cell and two strings. A check column draws an empty square for the reader to tick, so its cells hold no content. Every row of the thoth corpus draws the square, so the grid always draws it. The corpus calls neither the unstarred `\summaryCompetenceStar` nor `\summarySetRowColor`, so the grid drops both. The key `competencies/name` of `\paideiasetup` renames the environment.

The grid has a module of its own, apart from `paideia-defaults`. The load key `defaults=false` omits the resource types of that module. A document that declares its own types still uses the grid.

The environment `resourceindex` replaces `indexTypeTable`, and `\resource{<number>}{<title>}` replaces `\indexEntry`. The environment takes the resource type as its argument, as `\paideiaresource` does, and an undeclared type raises the error of that command. The index is a table `index` with the columns `label` and `text` and no header row. Its title is the label string of the type, and its colour and its icon are those of the type. The keys `title`, `color` and `icon` replace each of the three. The thoth corpus never draws the header row of the starred `indexTypeTable`, so the index drops that row. The key `resource index/name` renames the environment.

Each row command exists inside its environment only, as `\criterion` exists inside the rubric.

The skin `classic-tables` draws the grid and the index in the layouts of `summaryTable` and `indexTypeTable`. The header row of the grid takes the colour of the table, or black when the table has none. The index opens on a banner. The banner holds the icon of the type in the icon badge of `semeia`, then the title in the colour of the type. Each number of the index stands in the frame of a tag. Each row is a `tabular` on a line of its own, so the index breaks across pages and columns. A `longtable` would raise an error in two columns. The last row stays with the row before it. In a cell of the grid, `\paideiaresource` frames the label of the type with the number, whereas the former `\summaryRef` framed the number alone.

The skin `classic-tables` sizes the columns of the grid to the line. The check column takes the width of the square, and the statement and the resources share the rest of the line as 5 to 4. The resources column is ragged right, so the tags of one cell break between tags rather than stretch the line. In the former grid, the square overflowed its column of `0.01\linewidth`, and the columns exceeded any line narrower than 400pt. The number and the title of the index share the line as 18 to 75. The former index took `0.18\linewidth` and `0.75\linewidth`, so it overflowed any line narrower than 343pt, such as a frame of `beamer`.

The plain skin sets the title of a table in a row across the columns. A table with a title is a `longtable`, so the plain skin separates each index from the next by the space of a display.

Amended on 2026-12-15: the competency grid, its module and the resource index.

Amended on 2026-12-15: the widths of the columns of the grid and its ragged resources column.

### Disclosure

The module `paideia-disclosure` prints the answer of a worksheet, or a placeholder in its place. `\answer[<keys>]{<answer>}` replaces `\solutionBlank` and `\solutionDotsBlank`. The component `disclosure` of `\paideiasetup` declares four keys:

- `policy`, `blank` or `shown`: `blank` prints the placeholder, and `shown` prints the answer;
- `placeholder`, `line` or `dots`: a line to write on, or a row of ellipses;
- `count`, the number of ellipses, `3` by default;
- `name`, the name of the command, `answer` by default.

The portable key `width` gives the length of the line. The static gate admits no length in a feature, so the component declares no default for `width`. Each skin draws a line of 3cm when the instance gives no width. An invalid value of `policy` or `placeholder` raises an error, and so does a taken name, whose message names the key `disclosure/name`.

The policy of an answer is the first value given in this order:

1. the key `policy` of the answer;
2. `shown`, when the build defines `\ForceSolutions` before the end of the preamble;
3. the key `disclosure/policy` of `\paideiasetup`;
4. `blank`.

A build prints the solutions through `\ForceSolutions` without editing the document, so the macro overrides the default of the document. The key of an answer overrides the macro in turn. Thus the former `\dotsBlank`, whose dots stay in every version, becomes an answer with `policy=blank`.

The form `disclosure placeholder` is a command form with the fields `placeholder` and `count`. The package declares the form with `box=false`, so its skin draws on the line in progress. In the classic look, `\dotuline` of `ulem` draws the dotted line with leaders. Leaders align their dots on the enclosing box. Therefore, a box around the form would set the dots at other positions than the former blanks. The skin `classic-disclosure` draws the dotted underline and the ellipses. That skin loads `ulem` with its option `normalem`, unless the document loaded `ulem` before.

The package drops two values of the former blanks. The policy `hidden` served only the clickable answers of the deleted option `interactive`. The blank line, an unmarked placeholder, has no known use.

Amended on 2026-12-15: the disclosure command, its policy and its placeholder.

### Sequences

A sequence orders named stages. A link joins two of its stages, and a drawing marks one stage as current. A document declares each sequence by name, and each stage, each link and each drawing names its sequence. The package raises an error for an undeclared sequence or stage. Thus the course sequence and the outline of a deck never share their stages, and a document can draw more than one outline. Four commands declare and draw a sequence:

- `\scholiaDeclareSequence{<sequence>}{<keys>}` declares a sequence with keys of the component `sequence`;
- `\scholiaDeclareStage{<sequence>}{<stage>}{<keys>}` declares a stage with the keys `title`, `subtitle`, `color` and `engine/<engine>={…}`;
- `\scholiaDeclareLink{<sequence>}{<from>}{<to>}{<keys>}` declares a link between two stages, with engine groups as its only keys;
- `\scholiasequence[<keys>]{<sequence>}` draws the sequence with keys of the component `sequence`.

The keys of a sequence declaration give the defaults of that sequence. These defaults take effect after the setup and before the keys of a drawing. A stage requires the key `title`. The order of declaration gives the number of each stage. A second declaration of a stage replaces its keys and keeps its place. A stage name may be a number, such as `1`, so the rewrite keeps the indices of the current stages as names.

A document declares a sequence, a stage or a link in the preamble or in the body, before the drawing. A session deck needs the body, because it inputs its list of sessions inside a frame. At each drawing, the package checks that both ends of each link exist.

The component `sequence` declares two keys. The key `form` takes the value `list` or `diagram` and selects the form `sequence list` or `sequence diagram`. Both forms are of kind `display`. The key `current` names the current stage. Within a drawing, the current stage has the state `current`, and every other stage has the state `other`. When `current` is empty, every stage has the state `neutral`.

The record of both forms holds the fields `sequence` and `current`. A skin reads the stages and links of the sequence through five commands:

- `\scholiaMapStages{<sequence>}{<command>}` applies `<command>{<stage>}` to each stage, in order;
- `\scholiaStageProperty{<sequence>}{<stage>}{<property>}` expands to the property `title`, `subtitle`, `color`, `number` or `engine/<engine>` of a stage;
- `\scholiaStageState{<stage>}` expands to the state of a stage within the current drawing;
- `\scholiaMapLinks{<sequence>}{<command>}` applies `<command>{<link>}` to each link, in order;
- `\scholiaLinkProperty{<sequence>}{<link>}{<property>}` expands to the property `from`, `to` or `engine/<engine>` of a link.

The package stores the engine groups of stages and links itself, and it notes the engine of each group to the core. The core treats these engines as the engines of component groups. The warning at the end of the document lists each of them that has no registered skin.

The diagram skin of `scholia-classic` names the node of each stage after the stage, so the path of a link may name a stage node, such as `5.north`. A link gives the path between its ends in the key `path` of its group `engine/tikz`, by default `--`. Every other key of that group styles the arrow. A stage without the key `color` takes the portable key `color` of the drawing, else black.

A course deck declares its sessions as the stages of a sequence `course`. The deck declares that sequence with `\scholiaDeclareSequence{course}{form=list}`. A deck writes that declaration in one line, and each session uses only a number and a title. Therefore, `paideia` ships no course module. A deck inputs the sessions of its chapter inside a frame. Then the deck draws the sequence with `\scholiasequence[current=<session>]{course}`.

Amended on 2026-12-11: the sequences, the path of a link and the colour of a stage.

Amended on 2026-12-15: a deck declares the course sequence without a module of `paideia`.

### Skin interface

A *form* is a type of rendered output, such as a block or an inline tag. Each form declares its own record of fields. Two packages declare forms:

- `scholia`: block, mark, tag, badge, sequence list and sequence diagram;
- `paideia`: resource tag, typed-page frame, typed-page banner, table, points, item and disclosure placeholder.

The table form of `paideia` draws the grading tables, the competency grid and the resource index. The section [Grading](#grading) defines the fields of the table form and of the form `points`, and the section [Disclosure](#disclosure) those of the form `disclosure placeholder`. The section [Competency grid and resource index](#competency-grid-and-resource-index) defines the column kind `check`.

Each package that declares a form ships a plain skin for that form, written without a box engine, TikZ or icons. The plain skin of each form of a role prints the label of the role, so that the role remains legible without colour or icon. Its sign holds the label and the number in bold and the provisional string of `scholia` in italics, and its heading adds the title in parentheses, then the extras. The block opens its body with the heading, unless the key `title row` is `false`. The heading forms the first words of the first paragraph of the body, so a long heading breaks across lines. The mark prints the heading as its paragraph, with the vertical space of a block, and the tag prints it in brackets. The badge prints the sign alone, as a look draws the icon alone. The plain skins draw no box, so they ignore the keys `breakable` and `title align` and every engine group. These skins read the key `width` only as the length of a placeholder line. The plain skin of both sequence forms is a list. The plain skin of the resource tag prints the label of the type and the number in bold, then the title in parentheses, all in brackets. When the key `arrow` is `true`, an arrow precedes the brackets. The plain skin of the typed-page banner prints the label of the type in bold, the chapter on the next line, then the title, large and in bold. The plain skin of the typed-page frame draws no border around the pages. The plain skin of the exercise level prints one star per level. The plain skin of the column layout sets the columns of `multicol`, and draws the default rule of `multicol` when the key `rule` is `true`. The plain skin of the item prints the number in bold with a full stop for every marker, and indents the continuation lines by 2em, or by 4em in a nested item. The plain skin of the points prints them in brackets at the right margin of the line. The plain skin of the disclosure placeholder underlines a blank as long as the key `width`, or 3cm without that key. For dots, that skin prints the ellipses. The plain skin of the table sets every table in one layout. That layout sets the title row, the header, the labels and a total in bold, and sets the label and text cells ragged right. The layout draws a rule under the header and above a total, a blank before the points of a score, and an empty square in a check cell. The word *plain* means without colour, frame or icon, and the plain colour and font themes of SlateFlow use the word in the same sense.

A package or a theme registers each skin with a name, the name of its engine and the forms that the skin implements. A registered skin serves any instance that names it with the key `skin`. A *theme*, such as `scholia-classic`, also assigns skins: one skin to each form that it draws, and optionally one skin to a role. The bridge of Diakosmos for a card only registers a skin, so it assigns no skin to a form or a role. Registering a skin activates its engine, so the warning at the end of the document no longer lists that engine.

A skin may implement several forms. A theme assigns one skin to a role. Therefore, when a role changes the look of several forms, its skin implements each of these forms. Thus the skin `classic-attached` draws the block of the role `proof` with an attached title, and its mark as a dotted bar.

When a look varies one of its drawings for some roles, it declares each variant as a skin of its own, named after its drawing, and its theme assigns that skin to the roles. Thus the theme `classic` assigns `classic-outlined` to the role `summary` and `classic-caption` to the role `example`. The code of a skin never names a role, so a role that a document declares can take any of these looks, through a theme or through the key `skin`. When the skin of a role does not implement a form, that form takes the skin of the form: the mark of the role `example` stays a title-bar mark.

A document that loads one theme uses it. A document that loads several themes lists them in the key `skins/theme` of `\scholiasetup`, in order of preference. Like `strings`, the component `skins` is reserved: no package declares it, and the portable keys do not apply to it. Without that key, the core raises an error at `\begin{document}`, which names the key. The core reads the order once, at `\begin{document}`, so a setup of the key in the body raises an error. The load order never decides between two themes.

The core resolves the skin of each instance in this order:

1. the key `skin` of the instance; a skin that does not implement the main form of the instance raises an error;
2. the default of the key `skin` that a document sets for a role with `\scholiasetup`, when that skin implements the form; otherwise the form takes the next step, and the log names the skin and the form once;
3. the first theme, in the order of the key `skins/theme`, that assigns a skin to the instance's role or to its form; within that theme, the skin assigned to the role precedes the skin assigned to the form, and serves only when it implements the form;
4. the plain skin of the form.

An instance draws its *main form* first. A feature may then draw an *inner form* with the keys of the same instance, such as the form `exercise level` in the heading of an exercise, or the form `typed-page banner` inside the form `typed-page frame`. The key `skin` of the instance chooses the drawing of the main form. An inner form takes that skin only when the skin implements it. Otherwise, the form passes to step 3, and the log names the skin and the form once. A feature that gives the field `skin` in its call names a skin of that form, so any other skin raises an error.

The core resolves each instance before it calls the skin. The skin reads the resolved record through an accessor. The record of every form holds three kinds of fields:

- the fields of the core: `form`, `role`, `skin` and `engine`; the field `engine` holds the option group addressed to the skin's engine;
- the portable keys given on the instance, such as `color`, `width` and `breakable`;
- the declared fields of the form: the feature gives them in its call to the skin, and a field of the call may also override a portable key, such as `title`.

The four forms of a role declare four fields:

- `label`, the label of the role, read from the string table of its package;
- `number`, the declared key `number`, or else the value of the counter of the role;
- `extras`, a further title slot, empty for the roles of `scholia`, which the preparing command of a role fills, as the level of an exercise;
- `provisional`, the declared key `provisional`.

The colour name and the icon name of the role reach the record through the portable keys `color` and `icon`, whose defaults the component of the role takes from the role entry. The title slot `title` is the portable key of that name.

The skin decides where and in which order the title slots appear. A block skin supplies begin code and end code, and TeX typesets the body between them. The skin never receives the body as a macro argument, so verbatim content remains valid inside a block. A tag or badge skin supplies one code, which the core sets in a horizontal box. A command form declared with `box=false` runs its code in a group on the line in progress, without the box. Then its skin places the output on the line and boxes each part that must not break, as the skins of the points do at the right margin. A mark skin also supplies one code. The core ends the paragraph in progress, runs the code, and ends the paragraph of the mark, so the mark stands in a paragraph of its own.

A skin reads the data that only its drawing uses from the option group addressed to its engine. Thus the sequence diagram of `scholia-classic` reads the position of each stage and the path of each link from the group `engine/tikz` of the stage or the link, and the plain list skin ignores that group.

Packages, themes and features call nine commands of the core:

- `\scholiaDeclareForm{<form>}{kind=<kind>, fields={…}, plain=<skin>}` declares a form with its kind, its fields and its plain skin; the kind is `environment`, as for the block, `display`, as for the mark, or `command`, as for the tag and the badge; the key `box=false` of a command form runs its code on the line in progress without a box;
- `\scholiaDeclareSkin{<skin>}{<engine>}` registers a skin with its engine; a skin without an engine gives an empty engine name;
- `\scholiaDeclareSkinForm{<skin>}{<form>}{…}` gives the code of a skin for one form: the parts `begin` and `end` for an environment form, and the part `code` for a command or display form;
- `\scholiaDeclareTheme{<theme>}{form/<form>=<skin>, role/<role>=<skin>, …}` declares a theme with its assignments;
- `\scholiaExtendTheme{<theme>}{form/<form>=<skin>, role/<role>=<skin>, …}` assigns further skins to forms and roles in a declared theme, so that a look can add the skins of the forms of another package once that package has loaded;
- `\scholiaSkinBegin{<form>}{<fields>}` and `\scholiaSkinEnd{<form>}` open and close an instance of an environment form;
- `\scholiaSkinOpen{<form>}{<fields>}` opens an instance of an environment form without a matching end, and restores the record of the enclosing instance after the begin code;
- `\scholiaSkinUse{<form>}{<fields>}` draws an instance of a command or display form;
- `\scholiaField{<field>}` reads a field of the current record; a declared field absent from the call reads as empty.

At `\begin{document}`, the core checks four facts and raises an error for each one that fails:

1. the plain skin of each form implements the form;
2. each implementation of an environment form gives `begin` and `end`, and each implementation of a command or display form gives `code`;
3. each theme assigns to a form a registered skin of that form, and to a role a registered skin;
4. the key `skins/theme` names declared themes.

Amended on 2026-12-10: the commands of the skin interface, the fields of the record, the key `skins/theme` and the role skin that does not implement the form.

Amended on 2026-12-10: the kind `display` of the mark form, the four fields of the forms of a role, the heading of the plain skins, and the badge form.

Amended on 2026-12-18: the default skin of a role that does not implement the form, the key `skins/theme` in the body, and the inner forms of an instance.

Amended on 2026-12-10: the requirement of `scholia-classic`, the skins that implement several forms, and the variant looks of a drawing.

Amended on 2026-12-11: the command that extends a theme, and the form `resource tag` with its plain skin. Amended on 2026-12-11: the heading of the plain block, which breaks across lines.

Amended on 2026-12-15: the form `item` and its plain skin, and `\scholiaSkinOpen`.

Amended on 2026-12-15: the key `box` of a command form, and the forms `points` and `table` with their plain skins.

### Keys

Each package takes its defaults from one setup command: `\semeiasetup`, `\scholiasetup`, `\paideiasetup` and `\scholiaclassicsetup`. A setup command sets defaults under one subtree per component, `<component>/<key>`. An instance option uses the same key name as its default. An instance accepts three kinds of keys:

- the keys of the component: the portable keys and the keys declared by its package;
- `engine/<engine>={…}` groups: only a skin of that engine reads them;
- any other key: the core raises an error.

The core fixes the portable keys. Every component that a form draws accepts them, and every skin maps them onto its engine:

- `skin`, `color`, `icon`, `title` and `width`, with any value;
- `title align`, with the value `left`, `center` or `right`;
- `title row` and `breakable`, with the value `true` or `false`, and `true` when the key has no value.

A package declares each further key of a component together with its default. A declared key may serve the skins as well: every block skin reads the declared keys `provisional` and `number` of the block. A declared key whose default is `true` or `false` is boolean: it takes the value `true` or `false`, and `true` when the key has no value.

The packages call eight commands of the core:

- `\scholiaDeclareSetup{<command>}{<package>}` declares the setup command of a package, and the core declares `\scholiasetup` with it;
- `\scholiaDeclareComponent{<package>}{<component>}{<key>=<default>, …}` declares a component and its keys. The starred form declares a component of settings, which no form draws, such as the sizes of a sequence in `scholia-classic`. That component takes its declared keys only, so a portable key or an engine group raises an error;
- `\scholiaDeclareName{<package>}{<component>/<key>}{<kind>}{<construct>}{<code>}` declares that a key holds the name of an environment or of a command, and gives the code that defines the name;
- `\scholiaSetKeys{<package>}{<component>}{<keys>}` applies the keys of one instance;
- `\scholiaKeyValue{<key>}` and `\scholiaEngineGroup{<engine>}` read the keys of the current instance;
- `\scholiaSetupValue{<package>}{<component>}{<key>}` reads the default in force of a key. It expands, and a skin can call it inside the instance of another component, for example to read the key `color/darken` of `scholia-classic`;
- `\scholiaNoteEngineGroup{<engine>}` notes the engine of a group that a package stores outside a component, such as the group of a stage.

Because `semeia` loads without Scholia, it defines the keys of `\semeiasetup` itself.

The group of an engine joins two sources. A setup replaces the setup group of that engine, and the group of an instance follows the setup group.

The core ignores each group addressed to an engine without an active skin. At the end of the document, one warning lists these engines, together with each engine noted by `\scholiaNoteEngineGroup` that has no active skin.

The core is written in expl3 and defines its keys with the key interface of the LaTeX kernel, so it requires no package. Amended on 2026-12-09.

Amended on 2026-12-10: the key scheme of the core, and the boolean declared keys. Amended on 2026-12-11: the name of the setup command of `scholia-classic`, and the command that notes the engine of a group stored outside a component. Amended on 2026-12-18: the components of settings.

### Names

The public names follow one convention, so that each name states its object:

- a declaration command takes the name `\<package>Declare<Object>`, such as `\semeiaDeclareIcon`, `\scholiaDeclareRole`, `\scholiaDeclareAdapter`, `\paideiaDeclareResourceType` and `\paideiaDeclareItem`;
- a command that draws a declared object from its name carries the package prefix, such as `\semeiaicon`, `\scholiasequence` and `\paideiaresource`;
- a command that reads declared objects for a package carries the package prefix and capitalized words naming the object read or the action, such as `\scholiaEntryProperty` and `\scholiaMapEntries`;
- a command that tests whether an object is declared takes the name `\<package>If<Object>TF`, such as `\scholiaIfEntryTF`, where `TF` names its true and false branches as in `\IfBlankTF` of the kernel;
- every command of `semeia` carries the package prefix, such as `\semeiaarrow` and `\semeiahalo`, because graphics packages also define these common words, as `tikz-cd` defines `\arrow`;
- a name used in the body of a document states its object without a prefix, such as `exercise`, `solution`, `typedpage` and `\answer`;
- a key consists of lowercase words separated by spaces, such as `title align` and `stage width`;
- a skin takes the name `<look>-<drawing>`, such as `classic-titlebar`, because the skins of every look share one registry, and the plain skins of a package take the name `<package>-plain`;
- a theme takes the name of its look, such as `classic`.

Amended on 2026-12-10: the names of the commands that read and test declared objects.

Amended on 2026-12-10: the names of skins and themes.

The convention names new interfaces and rewrite targets but renames no persisting interface.

One name denotes one concept, and one concept takes one name.

^one-name

The task `naming` applied this rule to five names:

- The resource type `notion` holds theoretical contents, in contrast with practical methods, so it becomes `knowledge`.
- The resource type `autocheck` becomes `selfcheck`, the name of its English label. A self-check receives no grade, whereas an `assessment` receives one.
- The resource type `diagnostic` holds the sheet that diagnoses the errors of one student after an assessment, so its labels become "Student Diagnostic" and "Diagnostic individuel".
- The block that follows an exercise and the resource type of the pages of solutions hold the same content at two scales. Both take the name `solution`, as the role and the resource type `exercise` share theirs.
- A step is an action of a procedure, such as an item of a method. An element of a sequence is a *stage*, a position in a progression.

Amended on 2026-12-11: the names settled by the task `naming`.

The core defines the body names of the declarations of each package at the end of the preamble, after checking each name. A package declares such a name with `\scholiaDeclareName`, with the key that holds the name and the construct that takes it. A taken name raises an error, which names the construct and its renaming key, such as `exercise/block name`, `columns/name`, `typedpage/name` or `points/name`. An empty name raises an error, which names the key. A renaming key belongs to the preamble, so a setup of that key in the body raises an error. The key of one instance raises an error too, because a name holds for the whole document. The name `\paideiaresource` has no key, because it carries the prefix of the package. The check runs after every package has loaded, so it detects a clash in either load order. Two clashes occur with current packages:

- the environment `solutionbox` of the class `exam`, under which the adapter `paideia-exam` sets the key `solution/block name` to `paideiasolutionbox`;
- the command `\answer` of several exam-sheet packages, with which a document sets the key `disclosure/name`.

The core defines the names in the hook `begindocument/before`, under the label `scholia-core`, in the order of their declarations. A consumer changes a body through the hooks `env/<name>/begin` and `env/<name>/end` of the kernel, or redefines the body in `\AtBeginDocument`. A `\renewenvironment` of a body name in the preamble fails with an error, because the name does not exist yet. Amended on 2026-12-10: the ways in which a consumer changes a body. Amended on 2026-12-18: the command that declares a name, and the errors of a renaming key in the body, on one instance and without a value.

### Strings and language

Each package owns its string tables, and the core owns the lookup. A table holds the strings of one package in one language. A code, such as `en` or `fr`, names the language. Five commands of the core serve the tables:

- `\scholiaDeclareStrings{<package>}{<code>}{<string>=<text>, …}` declares strings of a table, and a later declaration of a string replaces it;
- `\scholiaDeclareStringFiles{<package>}{<prefix>}` gives the core the prefix of the table files of a package, so the core knows no file name of a package;
- `\scholiaDeclareLanguage{<code>}{<names>}` maps language names to a code;
- `\scholiaString{<package>}{<string>}` reads a string, and raises an error before `\begin{document}`;
- `\scholiaIfStringTF{<package>}{<string>}` tests whether `\scholiaString` finds a text.

Two keys under the reserved component `strings` complete the commands. The key `strings/<string>` of a setup command overrides that string of its package in every language. The key `strings/language` of `\scholiasetup` sets the language explicitly, and raises an error after `\begin{document}`. The portable keys do not apply to this component.

The core selects the strings in four steps:

1. When a package gives its prefix, the core inputs the English file `<prefix>-en.tex`. English serves as the fallback, and its strings form the keys `strings/<string>` that the setup command of the package accepts.
2. At `\begin{document}`, the core takes the language from the key `strings/language`, or else from `\languagename`. Both babel and polyglossia define `\languagename`, and the core runs after both, so a language selected in the preamble after loading still applies.
3. The alias list maps the language name to a code. A name with a region, such as `french-ca`, maps by the part before its hyphen. A name without a code selects English, with one information message.
4. For each package, the core inputs the file of the selected code, unless that table is already declared. The core reads the file with the standard catcodes of a document, so a character made active by babel, such as `?` in French, stays a character. A string missing from the table falls back to English, and one information message lists the missing strings.

At `\begin{document}`, `scholia-blocks` raises an error for each role without an English label, and `paideia-resources` raises an error for each resource type without one. Each message gives the declaration to write.

A document adds a language with `\scholiaDeclareLanguage` and a table, in a file or in its preamble.

Amended on 2026-12-10: the tables and their files, the aliases, and the keys under `strings`.

Amended on 2026-12-18: the test of a string, the checks of the role labels and of the type labels, and the language key in the body.

### Icons

A registered icon name is the interface. `semeia-icons` declares the names of its icon set, and `\semeiaDeclareIcon` registers or overrides a name. `\semeiaicon` draws the icon of a registered name. A file name raises an error that names `\semeiaDeclareIcon`. A role entry or a resource-type entry holds an icon name. A skin of a look draws the icon with `\semeiaicon`, and a plain skin draws no icon. An icon takes the colour in force, unless the look gives it a colour of its own. Thus the banner skin of `scholia-classic` draws an icon in the colour `scholia-classic-icon-<icon>` when the palette of the look defines that colour. The palette defines that colour for the star, in gold. The rewrite script replaces `\scholiaicon` with `\semeiaicon`, and each file name of the registered set with its icon name.

### Adapters

The core holds an adapter registry. A package declares each of its adapter modules with `\scholiaDeclareAdapter{<class>}{<module>}`. At the end of the package, the core loads each module declared for the loaded class. The class value `*` declares a fallback module. The core loads the fallback modules of a package only when that package declares no module for the loaded class. Thus `paideia` declares `paideia-article` for `article` and for `*`. Therefore, other paged classes, such as `report` and `scrartcl`, receive the article behaviour. `paideia` also declares `paideia-exam` for `exam`. That class loads `article`, so the core loads both adapters. No file of `scholia` names a file of `paideia`. Amended on 2026-12-09: the class value `*`.

An adapter acts through a hook that the feature runs where the behaviour of the class enters. Thus `paideia-pages` runs the hook `paideia/typedpage` at the start of each typed page, once it has set the state of the page. `paideia-article` sets the page style in that hook. The header and the footer read the state of the page at shipout. By then a block on the page may have rebound the keys of the instance, so the feature keeps the state in variables of its own until the page ends.

The adapter writes the page style with the interface of the kernel, and does not load `fancyhdr`. That package stops under a class that defines `\lhead`, such as `exam`, and the class `elpres` forbids its command `\fancyhead`. The package also replaces the section marks of the document. As the fallback of every paged class, the adapter must not depend on commands that a class may already define.

An adapter may also give a name of the package another default value, when the class defines that name. Thus `paideia-exam` names the block of the role `solution` `paideiasolutionbox`. The adapter sets the key before the setup of the document, so a name that the document sets replaces it.

Amended on 2026-12-11: the hook through which an adapter acts. Amended on 2026-12-18: the page style without `fancyhdr`, and the adapter `paideia-exam`.

## Load-time options

Each former load-time option of `scholia.sty` becomes a key or disappears:

| Former option | Replacement |
| --- | --- |
| `english`, `french` | automatic detection; the key `language` overrides it |
| `solutions` | the document-level default of the disclosure policy, the key `disclosure/policy` of `\paideiasetup`; a `\ForceSolutions` defined before the end of the preamble still sets it to `shown`, because builds select solutions through that macro |
| `interactive` | deleted; the disclosure command of `paideia` takes a `policy` key: `blank` or `shown` |
| `noicons` | deleted; no maintained document uses it, and the plain skins draw no icon |
| `beamer` | deleted; the adapter registry loads the adapters declared for the loaded class |
| `minimal` | deleted; a document loads only the modules that it uses |
| `draft` | deleted |

^flag-map

## Public boundary

The public entry points are `\usepackage{semeia-icons}`, `\usepackage{semeia-shapes}`, `\usepackage{scholia}`, `\usepackage{scholia-math}`, `\usepackage{scholia-sequence}`, `\usepackage{scholia-classic}` and `\usepackage{paideia}`. No umbrella package remains. Maintained documents migrate in the same change set as the release that introduces the packages. A document that stays at an earlier release keeps its behavior there.

An interface persists only for one of three reasons:

- the name is used in maintained documents, and no mechanical rewrite can migrate those documents;
- the behavior is wired into a consumer's build;
- another interface that persists requires the behavior.

^persistence-rule

The split deletes every interface without such a reason, including commands with no known use, unread strings, icons with no registered name and duplicate definitions. Internal module paths remain private.

The supported classes are `article`, `beamer` and `exam`. The classes `article` and `beamer` have regression fixtures, and the class `exam`, for which `paideia` declares the adapter `paideia-exam`, has the document cases of the group `exam` of `paideia` and of the group `classic-exam` of `scholia-classic`. Fallback code for other paged classes does not add those classes to the supported set.

Amended on 2026-12-24: the class `exam` among the supported classes.

Until the task `repository-split`, the repository holds the four packages as four l3build modules, so that a change to a shared interface lands in one commit. That task moves `semeia`, `scholia-classic` and `paideia`, each with its history, to their repositories. SlateFlow moves to a repository of its own, without a bridge to `scholia`. No package of this repository requires Diakosmos, SlateFlow or a private build tool.

## Acceptance gates

Before source moves, the [public-surface inventory](public-surface-inventory.md) must assign every exported command and load-time option to an owner or to deletion. Afterward, every slice must pass four gates.

### Contract gate

A minimal test skin must render each feature without importing a value from a look. The [static gate](#static-gate) rejects each adapter that imports a skin module.

When a package declares no form, as `semeia` does, it has no skin to test. Such a package passes the gate when four facts hold:

- a test document loads the package and draws each feature without loading Scholia;
- no file of the package names Scholia, Diakosmos or SlateFlow;
- no file of the package defines a colour, so each icon and shape takes the colour in force unless a key sets one;
- the package loads only packages used by its features: `graphicx`, `xcolor`, `pgfkeys` and `tikz` for `semeia`.

Amended on 2026-12-10: the gate for a package without forms, and the static rule that rejects an adapter that imports a skin module.

### Static gate

The target record `tests/targets.yaml` of each package assigns each production file to a target unit with one layer. The production files of a package are the `.sty` and `.tex` files of its folder `src/`. The checker discards text after an unescaped `%`, then scans the remaining token stream. The scan includes every macro body. The scan also includes the right side of `\let`, so a local wrapper does not hide a forbidden token.

Core and feature files reject the following detectable syntax. Each row names one class, and lists every member that the checker rejects, including the expl3 forms:

| Class | Rejected syntax |
| --- | --- |
| Color definition | `\definecolor`, `\providecolor`, `\colorlet`, `\definecolors`, `\providecolors`, `\definecolorset`, `\providecolorset`, `\definecolorseries`; a control sequence beginning with `\color_set` or `\color_model_new` |
| Color use | `\color`, `\textcolor`, `\colorbox`, `\fcolorbox`, `\pagecolor`, `\nopagecolor`, `\normalcolor`; a control sequence beginning with `\color_select`, `\color_fill` or `\color_stroke` |
| Length | a numeric value followed by a TeX unit; `\newlength`, `\setlength`, `\addtolength`, `\newdimen`, `\newskip`, `\settowidth`, `\settoheight`, `\settodepth`, `\settototalheight`; a control sequence beginning with `\dim_new`, `\dim_set`, `\dim_gset`, `\dim_const`, `\dim_add`, `\dim_gadd`, `\dim_sub`, `\dim_gsub`, `\skip_new`, `\skip_set`, `\skip_gset`, `\skip_const`, `\skip_add`, `\skip_gadd`, `\skip_sub` or `\skip_gsub` |
| Horizontal spacing | `\hspace`, `\hskip`, `\kern`, `\mkern`, `\quad`, `\qquad`, `\enskip`, `\enspace`, `\thinspace`, `\negthinspace`, `\hfill`, `\hfil`, `\hss`, `\hglue`, `\hphantom`, `\mskip`, `\,`, `\;`, `\!`; a control sequence beginning with `\skip_horizontal`, `\tex_hskip` or `\tex_kern` |
| Vertical spacing | `\vspace`, `\vskip`, `\raisebox`, `\smallskip`, `\medskip`, `\bigskip`, `\vfill`, `\vfil`, `\vss`, `\vglue`, `\addvspace`, `\vphantom`, `\raise`, `\lower`; a control sequence beginning with `\skip_vertical`, `\tex_vskip`, `\box_move_up` or `\box_move_down` |
| Drawing command | `\rule`, `\hrule`, `\vrule`, `\hrulefill`, `\dotfill`, `\leaders`, `\fbox`, `\framebox`; a control sequence beginning with `\tikz`, `\pgf`, `\tcb` or `\draw_` |
| Drawing environment | `tikzpicture`, `tcolorbox` or `picture` |
| Box constructor A | `\newtcolorbox`, `\renewtcolorbox`, `\providetcolorbox`, `\DeclareTColorBox`, `\NewTColorBox`, `\RenewTColorBox`, `\ProvideTColorBox`, `\DeclareTotalTColorBox`, `\NewTotalTColorBox`, `\RenewTotalTColorBox`, `\ProvideTotalTColorBox` |
| Box constructor B | `\newtcbox`, `\renewtcbox`, `\tcbox`, `\DeclareTCBox`, `\NewTCBox`, `\RenewTCBox`, `\ProvideTCBox`, `\DeclareTotalTCBox`, `\NewTotalTCBox`, `\RenewTotalTCBox`, `\ProvideTotalTCBox` |
| Box color key | `colback`, `colframe`, `coltext`, `coltitle`, `colbacktitle`, `colupper`, `collower`, `colbacklower`, `opacityback`, `opacityframe` followed by `=` |
| Box rule key | `boxrule`, `arc`, `outer arc`, `sharp corners`, `leftrule`, `rightrule`, `toprule`, `bottomrule`, `titlerule` |
| Box spacing key A | `boxsep`, `left`, `right`, `top`, `before skip`, `after skip` followed by `=` |
| Box spacing key B | `bottom`, `lefttitle`, `righttitle`, `toptitle`, `bottomtitle`, `leftupper`, `rightupper`, `leftlower`, `rightlower` followed by `=` |
| Box skin key | `enhanced`, `breakable`, `boxed title style`, `attach boxed title`, `frame hidden`, `drop shadow`, `borderline` |
| Table color | `\rowcolor`, `\arrayrulecolor`, `\cellcolor`, `\rowcolors`, `\columncolor`, `\doublerulesepcolor` |
| Font family | `\rmfamily`, `\sffamily`, `\ttfamily`, `\textrm`, `\textsf`, `\texttt` |
| Font series | `\mdseries`, `\bfseries`, `\textmd`, `\textbf`, `\boldmath`, `\unboldmath` |
| Font shape | `\upshape`, `\itshape`, `\slshape`, `\scshape`, `\textup`, `\textit`, `\textsl`, `\textsc` |
| Font selector | `\fontfamily`, `\fontseries`, `\fontshape`, `\fontsize`, `\selectfont`, `\usefont`, `\normalfont`, `\fontspec`, `\setmainfont`, `\setsansfont`, `\setmonofont`, `\newfontfamily` |
| Asset command | `\includegraphics`, `\includepdf`, `\pdfximage`, `\pdfrefximage`, `\saveimageresource`, `\useimageresource`, `\XeTeXpicfile`, `\XeTeXpdffile`; a control sequence beginning with `\graphics_include`; a path starting with `icons/` |
| Asset suffix | a path ending in `.pdf`, `.png`, `.svg`, `.jpg`, `.jpeg` or `.eps` |
| Import | `xcolor`, `color`, `tikz`, `pgf`, `pgfplots`, `tcolorbox`, `graphicx`, `graphics` or `l3draw` in a package import; `\usetikzlibrary`, `\usepgflibrary`, `\usepgfplotslibrary`, `\tcbuselibrary` |

Font-size commands match this regular-expression alternative:

```text
tiny|scriptsize|footnotesize|small|normalsize|large|Large|LARGE|huge|Huge
```

Files outside adapters reject the following detectable syntax:

| Class | Rejected syntax |
| --- | --- |
| Beamer | `\frametitle`, `\framesubtitle`, `\pause`, `\onslide`, `\only`, `\uncover`, `\visible`, `\invisible`, `\alt`, `\temporal`, `\againframe`, `\mode`, `\usetheme`, `\usecolortheme`, `\usefonttheme`, `\useinnertheme`, `\useoutertheme`, `\AtBeginSection`, `\AtBeginSubsection`; a control sequence beginning with `\beamer`, `\setbeamer`, `\usebeamer`, `\insertframe`, `\insertshort`, `\insertsection`, `\insertsubsection`, `\inserttitle`, `\insertsubtitle`, `\insertauthor`, `\insertdate`, `\insertinstitute`, `\insertpagenumber` or `\inserttotal` |
| Page style | `\pagestyle`, `\thispagestyle`, `\markboth`, `\markright`, `\lhead`, `\chead`, `\rhead`, `\lfoot`, `\cfoot`, `\rfoot`; a control sequence beginning with `\fancy` or `\ps@` |
| Section style | `\titleformat`, `\titlespacing`, `\titlelabel`, `\titlecontents`, `\@startsection`, `\@seccntformat`, `\allsectionsfont`, `\sectionfont`, `\subsectionfont` |
| Page geometry | `\geometry`, `\newgeometry`, `\restoregeometry`, `\savegeometry`, `\loadgeometry`, `\enlargethispage`, `\typearea`, `\areaset` |
| Class call | `\@ifclassloaded`, `\@ifclasswith`, `\@ifclasslater`; a control sequence beginning with `\IfClassLoaded` or `\IfClassAtLeast` |
| Import | `beamer`, `beamerarticle`, `fancyhdr`, `scrlayer-scrpage`, `titlesec`, `titletoc`, `titleps`, `sectsty`, `geometry` or `typearea` in a package import |

Adapter files reject the following detectable syntax:

| Class | Rejected syntax |
| --- | --- |
| Skin import | `\usepackage`, `\RequirePackage`, `\RequirePackageWithOptions`, `\input`, `\@@input`, `\@input`, `\include`, `\InputIfFileExists`; a control sequence beginning with `\file_input:`, `\file_input_raw:` or `\file_if_exist_input:`; each one when it loads a file of a target of the skins layer, or a name built from a control sequence |

The checker resolves a package name to the file `<name>.sty`, and an input name without extension to the file `<name>.tex`. Then it compares that file name with the file names of the targets of the skins layer, because TeX finds an installed file by its name alone. The checker reads these targets from the target record of the package and from the records of its requirements. A package entry or a feature may load the plain skins of its package, so only adapter files reject a skin import.

Only three cases bypass these scans. Tests and examples lie outside the production-file inventory. The skin interface may name record fields, and the key scheme may declare portable key names such as `breakable`, but neither may contain other rejected syntax. Finally, the adapter registry of the core may use the class calls only to load the declared adapters.

Code that builds a control-sequence name at runtime requires an explicit allowlist entry. The entry must name a declared core or feature interface. Three kinds of commands build a name from text:

- the primitives `\csname` and `\ifcsname`, and the kernel commands `\@namedef`, `\@nameuse`, `\@ifundefined`, `\UseName` and `\ExpandArgs`;
- each command of `etoolbox` that takes a command name as text, such as `\csdef`, `\csappto`, `\csnumdef`, `\ifcsdef` and `\listcsadd`;
- each expl3 function with an argument of type `c` or `v`, such as `\use:c`, and `\cs:w`.

Outside an allowlisted interface, each of these commands fails the check in core and feature files. For each table row and bypass case, a test must plant matching source and confirm the expected result.

The command `support/static-boundary check --package <name>` runs this gate in the check of each package. Its option `--requires` names each requirement of the package. The gate reads the layers from the target record of the package, and it rejects each production file that this record does not assign. The mapping `static-gate` of a target holds its allowances. Its key `declares-key-names` admits the key names of a core target, its key `adapter-registry` admits the class tests of a core target, and its list `name-builders` admits the interfaces that build control-sequence names.

Amended on 2026-12-10: the table of adapter files, and the commands that build a name from text.

Amended on 2026-12-24: the target record of each package, in place of the table of target units and of the gate record `tests/static-boundary/gate.yaml`.

### Palette gate

The colours of `scholia-classic` have one source, the records of the folder `scholia-classic/palette/`. Chromata compiles these records into LaTeX layers, as the manifest `scholia-classic/chromata.yml` lists them. The layers are committed, so a document loads them without Chromata. The records divide the colours by their readers:

| Record | Content | Names in LaTeX |
| --- | --- | --- |
| `hues.palette.yml` | every colour value, named after its hue | `scholia-classic-hue-<hue>`, private to the look |
| `scholia.palette.yml` | the hue of each role of `scholia` and `scholia-math` | `scholia-<role>` |
| `paideia.palette.yml` | the hue of each role of `paideia` | `paideia-<role>` |
| `resources.palette.yml` | the hue of each resource type of `paideia-defaults` | `paideia-resource-<type>` |
| `marks.palette.yml` | the hue of each colour that a skin reads by a name of its own | `scholia-classic-<name>` |

A record holds the names of one prefix, because Chromata writes one layer per record with one prefix. A skin mixes its tints itself. A layer that held a tint would copy it when the look loads, so the tint would ignore a colour that the document redefines.

The command `scholia-classic/scripts/palette check` runs this gate, and `scholia-classic/scripts/palette write` refreshes the layers after an edit of a record. The gate rejects three states. The last two concern the colours darkened by the share that the manual recommends for the key `color/darken`:

- a layer that differs from its record;
- an icon of a role whose contrast on its badge is below 3, the minimum of WCAG 2.1 for a graphic that carries information (criterion 1.4.11);
- a text in the colour of a role, in that of a resource type or in a grey of the skins, whose contrast on its ground is below 4.5, the minimum of WCAG 2.1 for a text (criterion 1.4.3).

By default, the look draws the texts and the icons of a role in its original colour, and some of these colours are below both minimums. The key `color/darken` of `\scholiaclassicsetup` gives the percentage of black to mix with them, 0 by default. The command `\__scholia_classic_darken:n` of `scholia-classic-colors.tex` computes the mixture. The skins pass through it the titles with their icons, the caption of an example, the label of a typed page, the points of a question, the icon of a badge, and the grey texts, which are the chapter of a typed page and the stages of a sequence other than the current one. The key leaves the title of the competency grid unchanged, because the document alone gives its colour, which the header row shares.

Chromata mixes a colour with white only, so no record can hold a mixture with black. Therefore, the gate reads the recommended share in the manual of `scholia-classic`, the fill of the badges in `scholia-classic-colors.tex`, and the colour and the ground of each title and of each grey text in the skins. It computes the mixtures for each role of `scholia` and `paideia`, and for each resource type. Then `chromata-check` measures each pair. The measure excludes the colour that a document or a key gives.

The gate fails when Chromata is absent, as the other gates do for their tools.

### Behavior and visual gate

The examples must compile through the public entry points. Article and Beamer fixtures must pass with `scholia-classic`, and with the plain skins alone. `scholia-classic` reproduces the current rendering of each role and form, so a slice that moves a role shows no visual change. A change that alters the rendering on purpose is a separate reviewed change.

Visual baseline files live below `<package>/tests/visual-baselines/<family>/<adapter>/`. The [visual-baseline protocol](visual-baselines.md) defines their capture, comparison and upgrade workflow. Each family records these fields in `baseline.yaml`:

| Field | Recorded value |
| --- | --- |
| `fixture` | source fixture path |
| `toolchain` | exact external build and comparison environment |
| `dpi` | 144 dots per inch |
| `images` | selected pages, image paths, hashes and visual target identifiers |

Before a feature moves, maintainers build its declared fixtures and commit the selected page images. After the move, they use the same toolchain releases and external TeX inputs to build those fixtures. The [visual-baseline protocol](visual-baselines.md) states the one exception: the external inputs of a rewritten fixture. The comparator decodes both images and counts pixels with unequal channel values. The boundary gate admits zero unequal pixels. Its report records the two hashes, the unequal-pixel count and a diff image under `build/visual-baselines/`.

The coverage registry classifies every target unit as visual or assigns it to a nonvisual gate. A visual target must occur in at least one image record. Each image names the targets exercised by its selected page.

Reviewers inspect every committed page for its pedagogical role and visual layout. A non-zero comparison fails the boundary slice. When authors intentionally alter a rendered page, they submit a separate reviewed change. That change updates the images and `baseline.yaml`.

### Delivery gate

Each package is a standalone l3build module with its own `ctanpkg` and its own build file in its folder. The build file at the repository root runs each target in the four packages. Before its checks, each package installs the packages that it requires into its check tree, and its fixtures, cases and baselines compile against that tree alone. The package `scholia-classic` checks the skins for the forms of `paideia` with `paideia` installed as a test dependency, so `paideia` never depends on `scholia-classic`. A release runs `l3build ctan` in each package. The build file of each package holds its version, and `l3build tag` writes that version and the tag date into every module of the package. A date test follows each `\RequirePackage` of a module of another package. `l3build tag` writes into it the minimum date of that package, from the table `requirements` of the build file. With an older required package, the test stops the document with an error that names that package and its minimum date. The modules of `scholia` install as one CTAN package, into one folder. Each package finds its strings in its own installed folder, and `semeia` finds its icons in its own. Each module loads its dependencies by bare package name, so that package hooks such as `package/scholia-core/after` match. Each package typesets its manual from its folder `docs/manual/` with the preamble `support/manual.tex`, and its archive ships the PDF of the manual. The manual of `scholia-classic` prints the examples of the manuals of `scholia` and `paideia` drawn. The check of `scholia-classic` compares the image of the worksheet that opens the manual of `paideia` with its reference page. The build file at the root also compiles the complete examples of the manuals against the four installed packages, as written and with the look `scholia-classic`, and `l3build manifest` regenerates the manifest of each package.

^delivery-gate

Amended on 2026-12-24: the module of each package, its version and its date tests, its manual, and the task that moves three packages to repositories of their own.

## Consequences

The source moves in five slices:

1. the `semeia` primitives, because the skins of `scholia-classic` draw icons, badges and arrows with them;
2. the core, the block grammar, the plain skins, `scholia-math` and the block skins of `scholia-classic`, with the callout roles as the first instances, because they exercise roles, icons and box geometry together;
3. the sequence module with its plain list skin, and the sequence skins of `scholia-classic`;
4. the `paideia` features and `paideia-defaults`, with their plain skins and the skins of `scholia-classic` for their forms;
5. the transfer of the headline modes and the deck look to the repository of SlateFlow, and their deletion from this repository.

Each slice deletes each replaced interface that has no reason to persist. In return for the up-front design of the grammar, a new role costs one declaration. A new theme restyles every block through one to three skins.
