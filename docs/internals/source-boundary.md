# Source boundary

**Status:** Accepted on 2026-12-05. Amended on 2026-12-06 after an independent review of the record, and on 2026-12-07 after the decisions of the [decision log](refactoring-handoff.md#decision-log). The record accepted at commit `afcfa2b` is replaced by this version.

In this record, each functionality of the Scholia repository is assigned to one owner, and the interfaces between owners are fixed. Four packages are shipped by the repository, and the members of each package are admitted by one rule:

- `semeia`: graphic primitives (icons, arrows, halos, icon badges and circled numbers) without meaning or house values, placed by a document among its content or inside figures;
- `scholia`: semantic blocks and sequences for any document, with a neutral rendering;
- `scholia-classic`: one look for the forms of `scholia` and `paideia`, namely the look of the current repository;
- `paideia`: the teaching concepts and mechanisms common to teachers, with a default configuration that can be omitted or overridden by a document.

SlateFlow, a Beamer theme, leaves this repository for a repository of its own, because it serves presentations without Scholia. The packages `semeia`, `scholia-classic` and `paideia` will also move to repositories of their own, because each package is published for its own users, with its own releases and issues. The package `scholia` stays in this repository.

## Criteria

The source boundary must satisfy these criteria:

- Each functionality has one owner, chosen by the concern implemented in it, not by the file in which it is held today.
- Two variants that differ only by data share one command, and are distinguished by a registry entry or a key.
- Dependencies point from concrete code toward declared interfaces, and the dependency graph is acyclic.
- A package holds concepts or a look, never both. A feature can be tested with a skin made only for tests, and no box engine, drawing package or icon is loaded by a package of concepts.
- Each name of `semeia` and `scholia` reads as native in a document of another domain, such as a business presentation for a name born in teaching.
- A default can be changed by a document or a theme through a key, a registry entry or a skin registration, without new package code.
- A default configuration drawn from one consumer may be shipped by a package, as a module that can be omitted or overridden by a document, once the configuration serves other users.
- An interface persists only under the [persistence rule](#^persistence-rule). Its current use by a document is not a reason to persist.
- Each package remains usable without a private checkout, without Diakosmos and without SlateFlow.

## Alternatives

Under the former plan, each feature family had its own contract and its own renderer, with 17 contracts and 16 renderers in all. Every renderer would then have to be implemented by a theme that restyled every block, and a new block type would cost a contract, a renderer and a fixture. The plan would win only if some family had to be drawn outside a box by a theme. None of the observed families requires such a geometry: callouts, labels, cards, exercise frames, grade boxes and summaries differ by colour, icon, title and a small set of box layouts.

Instead, one block grammar is used in Scholia. A block combines a role and a skin, and it appears in one of four forms. Each form is implemented by a skin through an interface in which no box engine is named. A theme is a set of skins, so every role can be restyled by one skin. One such theme is the current look, provided by the package `scholia-classic`. Each form of a package of concepts also has a plain skin, shipped by that package, so that a document can render without any theme. This route requires the grammar before any source moves, and in the first implementation, the skin interface is tested on one engine only.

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
| bridges, the code that connects two general packages, such as the registration of the card of a Beamer theme as a skin of `scholia` | the consumer's preamble or house style, as stated in the [dependency criterion](#^dependency-direction) |
| behavior already provided by a standard package | that package |

^owners

A primitive belongs to `semeia` when it carries no meaning and no house value, whether it is placed by a document among its content or inside a figure. Figure elements of a discipline, page composition and house-tuned values stay with their owners. Thus the three-dimensional axes, the page canvas, the layered shadow of the panels and the tuned styles of Diakosmos stay in Diakosmos, and its tapered arrow moves to `semeia`.

## Packages and modules

| Package | Module | Owns | Requires |
| --- | --- | --- | --- |
| `semeia` | `semeia-icons` | the icon set, the icon-name registry, the commands `\semeiaDeclareIcon` and `\semeiaicon` | `graphicx`, `xcolor` and `pgfkeys`; neither Scholia nor Diakosmos |
| `semeia` | `semeia-shapes` | the inline arrow, drawn by the command `\semeiaarrow`, the halo, the icon badge, the circled number, and the tapered arrow as a TikZ `pic` | TikZ; `semeia-icons` for the badge; neither Scholia nor Diakosmos |
| `scholia` | `scholia-core` | the registry mechanism, the adapter registry, the command `\scholiasetup`, string lookup, the skin interface | no box engine and no drawing package |
| `scholia` | `scholia-blocks` | the block grammar, the neutral roles, the declared keys `provisional` and `number`, the declaration command | `scholia-core`, `scholia-plain` |
| `scholia` | `scholia-plain` | the plain skins of the block, mark, tag and badge forms | `scholia-core` |
| `scholia` | `scholia-math` | the roles of mathematical exposition | `scholia-blocks` |
| `scholia` | `scholia-sequence` | named sequences of declared stages and links, the current stage and stage states, with a list as the plain skin of both sequence forms | `scholia-core` |
| `scholia-classic` | its skin modules | the skins of the current look for the forms of `scholia` and `paideia`, the colour values, the drawing of icons and the sequence diagram | `scholia-blocks`, `tcolorbox`, TikZ, `semeia` |
| `paideia` | its feature modules | the teaching mechanisms and concepts listed under [owners](#^owners), each declared on the block grammar, with plain skins for the forms of `paideia` | `scholia` |
| `paideia` | `paideia-defaults` | the eleven resource types | the feature modules of `paideia` |

The command `\semeiasetup` is defined in a base file, loaded by both modules of `semeia`. The defaults of these modules are taken from the key tree of that file. Both modules belong to the skins layer, because no semantic state is held by `semeia`.

The modules `scholia-core`, `scholia-blocks` and `scholia-plain` are loaded together by the line `\usepackage{scholia}`, so every block of a document can be rendered without a theme. The plain skins of the four forms of a block, held by the module `scholia-plain`, are also loaded by the module `scholia-blocks` itself, so the module `scholia-math` and the package `scholia-classic` also work alone. The modules `scholia-math` and `scholia-sequence` must be loaded separately by a document that uses them. The package `scholia`, the teaching features and the module `paideia-defaults` are loaded together by the line `\usepackage{paideia}`. The module `paideia-defaults` can be omitted by a load key of `paideia`, and any entry of that module can be redeclared by a document with the declaration command.

The current look is loaded by the line `\usepackage{scholia-classic}`. The theme `classic` is declared by the package, and a skin is assigned to each form of a role by that theme. The module `scholia-blocks` is required by the package, because any skin of an undeclared form is rejected by the core at `\begin{document}`. The skins of the forms of `scholia-sequence` and `paideia` are registered by the package through the hooks `package/scholia-sequence/after` and `package/paideia/after`. In each hook, these skins are added to the theme `classic` with the command `\scholiaExtendTheme`. Thus the load order does not matter, and neither package depends on the look.

The direction of each dependency between packages follows two references. The Stable Dependencies Principle reads "Depend in the direction of stability" (R. C. Martin, column "Engineering Notebook", *C++ Report*, February 1997; *Clean Architecture*, Prentice Hall, 2017, chapter 14). A general package serves the documents of many consumers, whereas a house style serves the documents of one consumer and changes with them. Hence a house style may depend on a general package, and a general package must never depend on a house style. Under the Composition Root pattern, the code that connects independent modules is placed in the application, near its entry point, and never in a library (M. Seemann, "Composition Root", 2011, <https://blog.ploeh.dk/2011/07/28/CompositionRoot/>; *Dependency Injection in .NET*, Manning, 2011). For a document, the composition root is its preamble, or the house style loaded by its preamble.
^dependency-direction

Thus no dependency exists, in either direction, between SlateFlow and `scholia`, two general packages. The code that connects them, a *bridge*, belongs to a composition root, so no bridge to `scholia` is shipped by SlateFlow. A bridge differs from an adapter of the [adapter registry](#adapters): an adapter connects one package to one document class. Bridges may be held by a house style such as Diakosmos, because a house style belongs to its consumer. A card, that of Diakosmos or that of SlateFlow, is registered as a skin of `scholia` by a bridge of Diakosmos, through the hook `package/scholia-core/after`. That hook runs when the module `scholia-core` loads, and immediately when `scholia-core` loaded earlier, so the skin takes effect in either load order. Within this repository, `scholia` is required by `scholia-classic`. The forms of `paideia` are also drawn by `scholia-classic`, through a package hook. At runtime, `paideia` is not required by `scholia-classic`, but it is required by the checks and the manual of that package. Both relations point from the look toward the concepts: a look changes with its drawings, whereas the roles and forms of `scholia` and `paideia` stay stable.

The frame chrome held by this repository before the transfer belongs to SlateFlow. The headline, the frame title and the footline are drawn by one outer theme, which can be loaded alone by a presentation with `\useoutertheme{SlateFlow}`. One of four layouts, `ribbon`, `banner`, `title-banner` or `progress-bar`, is selected by the option `layout` of this theme. The templates of the three Beamer elements `headline`, `frametitle` and `footline` are set by each layout. Two outer themes cannot combine, because these three templates are set by the last one loaded. Therefore the former headline modes are layouts of the theme that also draws the section ribbon of SlateFlow.

The former headline modes are drawn by the last three layouts. The mode `objective` becomes the layout `banner`, in which an icon and a statement are drawn. The statement is set by the command `\SlateFlowBannerStatement`, and the icon by the Beamer template `slateflow banner icon`, empty by default. The mode `frametitle` becomes the layout `title-banner`, because the name `frametitle` is already taken by the Beamer element, and the mode `progressbar` becomes `progress-bar`. The former deck look forms a plain colour theme and a plain font theme. Both are composed with the layout `banner` by the theme `SlateFlowPlain`, so that the composition need not be repeated in presentations. The command `\titlebackground` has no replacement command, because the same image is drawn by the Beamer template `background canvas`.

A statement in the banner serves presentations of every domain, such as the objective of a lesson or the goal of a meeting. Therefore the banner command belongs to SlateFlow, under the neutral name `\SlateFlowBannerStatement`. No command for the banner is defined by `scholia` or by `paideia`. In the teaching presentations of one consumer, the banner is set by a command of another name, `\setobjective`. Such a command is assigned to the preamble of the consumer by the [owners table](#^owners). Therefore, before the presentations of the consumer migrate, `\setobjective` will be defined on the banner command in that preamble, and the icon of the banner will be set there. Each call of `\setobjective` is replaced with the banner command by the rewrite script, except in a document that loads a package or a preamble file listed in the option `--keep` of the script. For the migration of that consumer, its preamble file must be listed in that option, so that the command `\setobjective` is kept in its presentations. No consumer is named in the published script.

Inside each package, the code falls into four layers. Each choice is assigned by one owner test.

| Layer | Owner test | Owns | Must not own |
| --- | --- | --- | --- |
| Core | How do the parts compose? | registries, keys, lookup and the skin interface | semantic or visual policy |
| Features | What does a structure mean and do? | public commands, state, behavior and registry entries | rendering or class calls |
| Skins | How does a form look? | visual tokens, assets and implementations of the skin interface | semantic state or class calls |
| Adapters | How does a feature use one document class? | calls to the `article` or `beamer` interface | semantic roles or visual values |

## Interfaces

### Registries

The registry mechanism of the core is used by packages through five commands:

- a registry and the properties of its entries are declared with `\scholiaDeclareRegistry{<registry>}{required={…}, optional={…}}`;
- an entry is declared with `\scholiaDeclareEntry{<registry>}{<entry>}{<property>=<value>, …}`, and all the properties of an entry are replaced by a second declaration, whereas its place in the order is kept;
- the value of a property is read with `\scholiaEntryProperty{<registry>}{<entry>}{<property>}`, which expands to that value, or to an empty value for an optional property absent from the entry;
- the presence of an entry is tested with `\scholiaIfEntryTF{<registry>}{<entry>}{<true>}{<false>}`, which expands to `<true>` when the entry exists in the registry and to `<false>` otherwise;
- a command is applied to each entry, as `<command>{<entry>}`, with `\scholiaMapEntries{<registry>}{<command>}`, in the order in which the entries were first declared.

Amended on 2026-12-10: the commands of the registry mechanism.

These entries are declared by the packages and their modules:

- `scholia`: the neutral roles `error`, `example`, `idea`, `instruction`, `method`, `objective`, `question`, `remark`, `summary`, `tip` and `warning`, and its plain skins;
- `scholia-math`: the roles of mathematical exposition, `definition`, `theorem`, `proof` and `notation`;
- `paideia`: its own roles `exercise`, `solution`, `approach`, `hint` and `grade` in the same block-role registry;
- `paideia`: the registry `exercise kind`, with the kinds `guided`, `semiguided`, `autonomous` and `modeling`, each with its icon;
- `paideia`: the resource-type registry, in which eleven resource types are declared by the module `paideia-defaults`.

A role of `scholia` must pass one test: its name and its label read as native in a document of another domain, such as a business presentation. The roles of mathematical exposition serve mathematical documents of research and of teaching alike, so they form a module of `scholia` rather than a part of `paideia`.

A role entry holds a colour name, an icon name and a label string, and names its package, in whose string table the label is held. The same three properties are held by a resource-type entry. One icon serves every form of an entry, and can be overridden by key in a document.

The entries of each registry belong to that registry, and neither the colour name nor the forms of an entry are reused by an entry of another registry. The names derived from the entries also follow a pattern specific to each registry, so they never coincide for a role and a resource type of the same name, such as `method` or `exercise`:

- the colour of a role entry is named `<package>-<role>`, such as `scholia-warning` and `paideia-exercise`, and its forms are named `<role>box`, `<role>mark`, `<role>tag` and `<role>badge`;
- the colour of a resource-type entry is named `<package>-resource-<type>`, such as `paideia-resource-knowledge` and `paideia-resource-exercise`, and its label string is named `resource <type>` in the string table of `paideia`. The entry has no command of its own: the form `resource tag` of `paideia` is drawn for every resource type by the single command `\paideiaresource{<type>}`, with the keys `number`, `title` and `arrow`. That form is declared by `paideia` with the key `box=false`. In each skin, a tag that fits its line must be kept in one box, and a longer tag must be allowed to break between the words of its title.

The resource types differ only by data, so all of them are served by one command with the type as argument, as required by the criteria. The value of each colour name read by the skins of a look must be defined by that look, as stated in the [palette gate](#palette-gate) for `scholia-classic`. To apply its own palette, a document can redefine a name after the look is loaded. No colour is read by a plain skin.

A counter may also be named by a role entry. That counter is stepped by the block grammar at each instance of a form of the role, and its value fills the title slot `number`. That value is recorded by a command `\label` inside the instance. For one instance, that value can be replaced by the declared key `number`, and the counter is left unchanged by that instance. The counter of a role can be reset by a package with the standard command `\counterwithin*`. An instance numbered by key still opens a new unit, so the counters placed within the counter of its role are reset by the grammar. One counter, `paideia-exercise`, and one label string are named by the roles `exercise` and `solution` of `paideia`, so that the solutions of a sheet follow the numbering of its exercises. The name `exercise` is not given to the counter, because that name is already taken by a counter of the package `xsim`. The counter of the role `approach` is `paideia-approach`, placed within `paideia-exercise`. Thus the approaches restart at each exercise and each solution. That counter is also restarted by the items `question` and `subquestion`, as stated in the section [items](#items).

Amended on 2026-12-10: the package of a role entry, and the instance that gives its number by key. Amended on 2026-12-11: the label string and the form of a resource type; the counters reset by an instance numbered by key, and the counter of the approaches.

### Blocks

A block combines two axes:

- the *role* states what the block means, and selects its colour, icon and label;
- the *skin* selects how the block is drawn.

A positive or a negative variant of content is a role of its own, such as `improvement` or `failure`. Such a role can be declared by a document or a package with the declaration command. Content that is not final, such as a draft, a pending task, an open question or a hypothesis, is marked by the declared key `provisional`. This key must be rendered by every skin, for example with a dashed border.

A block appears in one of four forms: a *block* environment, a title-only *mark*, an inline *tag* and an inline *badge*. The badge draws the sign of the role: under a look, this sign is the icon of the role entry, drawn in its colour. In contrast, the command `\semeiabadge` takes an icon and a colour as arguments and carries no meaning. The four forms are named by the declaration command: by default, `<role>box` for the block form, `<role>mark` for the mark form, `<role>tag` for the tag form and `<role>badge` for the badge form. An explicit name may be given in a declaration instead. The roles of `paideia` keep the default names, such as `exercisebox` and `solutionbox`. Bare names such as `solution` would clash with the many classes and packages that define them, the class `beamer` and the package `xsim` among them. Kind, level, skin and colour are keys with defaults, never parts of a name. For example, an exercise is `\begin{exercisebox}[kind=guided, level=2]`, and the default kind is `autonomous`. A shorter name can be declared by a consumer in its own preamble with the same declaration command. Columns of exercises or of any other content are set by the environment `incolumns`, a column layout also declared by `paideia`. The keys of this layout are `columns` and `rule`. The layout is the form `columns` rather than a role: a role states what its content means, whereas the layout only arranges its content.

The options of each form are given as keys in one optional argument. Thus the four forms share one syntax: `\begin{tipbox}[title=…, provisional]`, `\tipmark[title=…]`, `\tiptag[title=…]` and `\tipbadge[…]`. The title argument of a current call, `[<title>]`, is turned by the rewrite script into `[title={<title>}]`. A mark stands in a paragraph of its own, as stated in the [skin interface](#skin-interface), whereas a tag stays in the line.

Each role of a package is declared with the command `\scholiaDeclareRole{<package>}{<role>}{<keys>}`. The command takes nine keys:

- `icon`, the icon name of the role, required;
- `label`, the name of the string that holds the label, by default the name of the role;
- `counter`, the name of an existing counter;
- `block name`, `mark name`, `tag name` and `badge name`, the names of the four forms in place of the default names;
- `keys`, further keys of the component of the role, with their defaults, such as `{kind=autonomous, level=}`;
- `prepare`, a command that prepares each instance of the role.

The role is entered in the role registry by the command, with the colour name `<package>-<role>`. The role is also declared as a component of the setup command of the package. In that component, defaults are held for two kinds of keys:

- the portable keys `color` and `icon`, whose defaults come from the role entry;
- the declared keys `provisional`, `number`, `block name`, `mark name`, `tag name` and `badge name`, and the keys declared by the key `keys`.

Thus a form can be renamed by a document in its preamble, as with `\scholiasetup{tip/block name=astuce}`. An error is raised by a declaration when an unknown key is given, when the icon is omitted, or when the role is already declared.

At each instance of the role, the keys of the instance are first applied by the grammar, and the counter is stepped. The command of the key `prepare` is then run inside the group of the instance. Inside that command, the keys can be read with the command `\scholiaKeyValue`, and further fields of the record can be given with the command `\scholiaBlockFields{<fields>}`. These fields follow the fields of the grammar, so they replace the empty field `extras` or the icon of the role entry. Thus the key `kind` of an exercise is turned by `paideia` into the icon of the kind, and the key `level` into the form `exercise level` in the field `extras`. Without the key `prepare`, the fields of a role are passed unchanged.

Amended on 2026-12-11: the keys `keys` and `prepare` and the command `\scholiaBlockFields`, and the explicit name of the role `hint`.

Amended on 2026-12-15: the roles `exercise`, `solution` and `hint` of `paideia` take the default names `exercisebox`, `solutionbox` and `hintbox`.

Amended on 2026-12-10: the syntax of the three forms, the paragraph of the mark, and the keys of the declaration command.

Amended on 2026-12-30: the key `provisional`, a declared key and not a portable one.

### Items

An *item* is a numbered unit of text inside an exercise or a method, such as a question. A role names a type of content, such as a warning, and a block draws a frame around its text; an item does neither. Each item is declared by a package or a document with the command `\paideiaDeclareItem{<item>}{<keys>}`. The command takes four keys:

- `counter`, the name of an existing counter, required;
- `marker`, the name of the marker drawn by a skin, required;
- `parent`, the item in which the item nests;
- `numbering`, the representation of the counter: `arabic`, `alph`, `Alph`, `roman` or `Roman`.

The counter of the nested item is restarted by each item of the parent. A nested item cannot itself be a parent: the former numbering has two levels, and a third level would require a layout in each skin. The item `question` is declared by the package `paideia` on the counter `paideia-question`, placed within the counter `paideia-exercise`. The item `subquestion`, nested in `question` and lettered, is also declared by the package. The counter `paideia-approach` is restarted by each question and each subquestion. A consumer's own items, such as the steps of a method, can be declared with the same command.

An item can be opened in a document as an environment, `\begin{question}[<keys>]`, or as a bare command, `\question[<keys>]`. The text of a bare item runs until the next item or the end of the paragraph. In the thoth corpus, the command `\question` is called bare 88 times. The keys of an instance are the portable keys and the key `statement`. The statement of a question is set apart before its answer by that key, which replaces the command `\qstatement`. Each item has one component in the setup of `paideia`, named after the item. Both the environment and the bare command can be renamed by the key `name` of that component.

The form `item` is an environment form with the fields `number`, `marker`, `parent marker`, `joined` and `statement`. The whole opening of the item is drawn by its skin: the marker, the hanging indentation and the statement. The layout belongs to the skin, because the indentation follows the width of the marker drawn by the look. The begin code of a bare call is run through the command `\scholiaSkinOpen`. After the begin code, the record of the enclosing instance is restored by that command. Otherwise the record of an exercise would be replaced by a bare question inside the exercise, and the record of an item would be found by `\end{exercisebox}`.

The field `joined` is `true` for a nested item that directly follows the opening of its parent, and `false` for every other item. Both looks set a joined item on the line of its parent, and start a paragraph for every other nested item. The value of the field is decided by the mechanism, because the position where the opening of the parent ended is known only to the mechanism. Each opening ends with a penalty that takes no width and forbids a line break, and that mark is read by the mechanism when the next item opens. The mark would be hidden by a `\label` directly after an opening, so it is set again after that command by the kernel hook `label`.

Neither a list environment nor the package `enumitem` is used by the mechanism. A list environment opens with `\begin` and closes with `\end`, so it cannot serve the bare call. A list also sets its own spacing and indentation, and the former numbering could be reproduced by the classic look only after both were undone.

In the classic look, each marker is measured as it is drawn, in the font in force. Thus the continuation lines of an item hang under its first word. The fixed widths of the former numbering missed the text of a nested item. An item closed as an environment ends its paragraph. In both looks, the text below the title of an item starts under the title. The spaces between the opening of an item and its text are ignored by the mechanism, also around a `\label`.

Amended on 2026-12-15: the item mechanism, its form and the bare call. Amended on 2026-12-18: the layout of the classic items, the field `joined` and the text below a title.

### Grading

The points of a question, the grading scale of an exercise and the rubric of an assessment are printed by the module `paideia-grading`. The points and the tables are forms, so the place of the points and the rule lines of a table are decided by a look.

The form `points` is a command form with the field `points`. The commands `\gradeq` and `\gradesubq` are replaced by the command `\gradepoints{<points>}`. The points are given to that command as free text, such as `1,5 pt`, so that the unit and the decimal mark can be written in a document according to its language. The form is declared by the package with the key `box=false`, so the points are placed by its skin on the line in progress. The points are set at the right margin by the plain and classic skins, whereas they may be set in the margin of the page by another skin.

The form `table` is a display form with four fields:

- `table`, the name of the table, such as `scale` or `rubric`; a table whose name is unknown to a skin is drawn in the generic layout of that skin;
- `columns`, the kind of each column: `label`, `text`, `points`, `score` or `check`;
- `header`, the cells of the header row, empty for a table without a header;
- `rows`, the rows of the table.

Each row is written by a feature with the function `\paideia_table_row:nn {<kind>}{<cells>}`, with the kind `entry`, `group` or `total`. A group row holds one cell, and that cell spans the columns. The rows are read by a skin through the function `\paideia_table_map_rows:n`. The code of the skin is applied by that function to the kind and the cells of each row. The rows are collected by the feature before the skin is called, and the whole table is built at once by the skin. In an alignment, the commands `\hline` and `\rowcolor` must open a row, before any assignment. The keys of a document command are set before the command draws, so a row cannot be drawn by a skin at the moment when that row is given by the document. A title, a header and a group row must not be followed by a page break. Such a row must be ended by a skin with the command `\\*`, and the rule below it must be drawn with the function `\paideia_table_unbroken_rule:`, because a page break inside the rule would be allowed by the command `\hline` of the package `longtable`.

A long table is drawn by a skin with the function `\paideia_table_longtable:nn {<columns>}{<rows>}`. In one column, the environment `longtable` is called by that function. In two-column text and in the environment `multicols`, an error is raised by `longtable`, because the header is repeated by its output routine in one column only. There, the table is set in a box by the function, and the rows are released into the column. The column then breaks between the rows as a page does, and the header stands once. Both tools live in the file `paideia/src/skins/paideia-tables.tex`, shared by the table skins.

The grade box is the environment `gradebox`, the block of the role `grade`. Inside it, one line of a grading scale is drawn by the command `\gradeitem{<label>}{<points>}`, and its total by the command `\gradetotal{<points>}`. Each line is a table `scale` of one row, so the lines of a scale need no environment of their own. The environment `graderubric` is replaced by the environment `rubric`, whose rows are each added by the command `\criterion{<label>}{<criteria>}{<points>}`. The rubric is a table `rubric` with the columns `label`, `text` and `score`, under a header of three strings. The environment can be renamed by the key `rubric/name` of the setup command `\paideiasetup`. The widths of the columns are set by the skin, so the positional widths of `graderubric` are dropped from the rubric.

Every table is drawn by the plain skin in one layout. In the classic look, the grade box and the points are drawn by the skin `classic-grading`, and the tables by the skin `classic-tables`. In that skin, a scale is drawn as lines, and every other table as a bordered table with a tinted header. When a table sets columns, it spans the line, in any class and inside a box. The widths of the columns are computed by the skin from the length `\linewidth`. First, the padding of each column and the vertical rules are subtracted. Then each right-aligned column receives the width of its widest cell, as for the points of a rubric. The label column and the text columns share the remaining width in the former ratio of 0.22 to 0.85. On a narrow line, the label column of both skins widens to the longest word of its header, as far as the text columns keep the longest word of theirs. The former rubric took fixed fractions of the length `\textwidth`, so it overflowed a default article, a frame of the class `beamer` and any box. In both skins, a title or a group row longer than the line wraps, and a shorter one keeps its natural width. The layouts of the competency grid and of the resource index are described in the section [Competency grid and resource index](#competency-grid-and-resource-index).

In the bordered layout, a text cell starts as a minipage starts, so that no space is added above the first line of a list opening the cell. Therefore, the criteria of each row start on the line of its label. Their last line is padded by the strut of the table, as the other cells are.

Amended on 2026-12-15: the forms `points` and `table`, the grade box, the scale and the rubric.

Amended on 2026-12-15: the first line of a text cell. In the former rubric, that line was set one line below the label.

Amended on 2026-12-16: the widths of the columns of the classic tables.

### Competency grid and resource index

The competency grid of a chapter is printed by the module `paideia-competencies`. The resource index of a chapter is printed by the module `paideia-resources`. Each of these two tables is drawn on the table form.

The environment `summaryTable` is replaced by the environment `competencies`, and two row commands serve inside the new environment:

- a group row is added by `\competencygroup{<title>}`, which replaces the command `\summarySection`;
- an entry row is added by `\competency{<statement>}{<resources>}`, which replaces the command `\summaryCompetenceStar*`.

The grid is a table `competencies`. Its columns are `check`, `text` and `text`, and its header holds an empty cell and two strings. In a check column, an empty square is drawn for the reader to tick, so the cells of the column hold no content. In the thoth corpus, the square is drawn in every row, so it is always drawn in the grid. The unstarred command `\summaryCompetenceStar` and the command `\summarySetRowColor` are never called in the corpus, so both are dropped from the grid. The environment can be renamed by the key `competencies/name` of the setup command `\paideiasetup`.

The grid has a module of its own, apart from `paideia-defaults`. The resource types of that module can be omitted by the load key `defaults=false`. The grid can still be used by a document that declares its own types.

The environment `indexTypeTable` is replaced by the environment `resourceindex`, and the command `\indexEntry` by the command `\resource{<number>}{<title>}`. The resource type is given as the argument of the new environment, as in the command `\paideiaresource`, and the error of that command is raised for an undeclared type. The index is a table `index` with the columns `label` and `text` and no header row. Its title is the label string of the type, and its colour and its icon are those of the type. Each of the three can be replaced by the keys `title`, `color` and `icon`. The header row of the starred environment `indexTypeTable` is never drawn in the thoth corpus, so that row is dropped from the index. The environment can be renamed by the key `resource index/name`.

Each row command exists inside its environment only, as the command `\criterion` exists inside the rubric.

The grid and the index are drawn by the skin `classic-tables` in the layouts of the environments `summaryTable` and `indexTypeTable`. The header row of the grid takes the colour of the table, or black when the table has none. The index opens on a banner. The banner holds the icon of the type in the icon badge of `semeia`, then the title in the colour of the type. Each number of the index stands in the frame of a tag. Each row is an environment `tabular` on a line of its own, so the index breaks across pages and columns. In two columns, an error would be raised by an environment `longtable`. The last row stays with the row before it. In a cell of the grid, the label of the type is framed with the number by the command `\paideiaresource`, whereas the number alone was framed by the former command `\summaryRef`.

The columns of the grid are sized to the line by the skin `classic-tables`. The check column takes the width of the square, and the statement and the resources share the rest of the line as 5 to 4. The resources column is ragged right, so the tags of one cell break between tags rather than stretch the line. In the former grid, the square overflowed its column of `0.01\linewidth`, and the columns exceeded any line narrower than 400pt. The number and the title of the index share the line as 18 to 75. The former index took `0.18\linewidth` and `0.75\linewidth`, so it overflowed any line narrower than 343pt, such as a frame of the class `beamer`.

The title of a table is set by the plain skin in a row across the columns. A table with a title is an environment `longtable`, so in the plain skin, each index is separated from the next by the space of a display.

Amended on 2026-12-15: the competency grid, its module and the resource index.

Amended on 2026-12-15: the widths of the columns of the grid and its ragged resources column.

### Disclosure

The answer of a worksheet, or a placeholder in its place, is printed by the module `paideia-disclosure`. The commands `\solutionBlank` and `\solutionDotsBlank` are replaced by the command `\answer[<keys>]{<answer>}`. The component `disclosure` of the setup command `\paideiasetup` declares four keys:

- `policy`, `blank` or `shown`: the placeholder is printed under `blank`, and the answer under `shown`;
- `placeholder`, `line` or `dots`: a line to write on, or a row of ellipses;
- `count`, the number of ellipses, `3` by default;
- `name`, the name of the command, `answer` by default.

The length of the line is given by the portable key `width`. No length is admitted in a feature by the static gate, so no default is declared for `width` by the component. A line of 3cm must be drawn by each skin when no width is given by the instance. An error is raised for an invalid value of `policy` or `placeholder`. An error is also raised for a taken name, and the key `disclosure/name` is named in its message.

The policy of an answer is the first value given in this order:

1. the key `policy` of the answer;
2. `shown`, when the macro `\ForceSolutions` is defined by the build before the end of the preamble;
3. the key `disclosure/policy` of `\paideiasetup`;
4. `blank`.

The solutions can be printed by a build through the macro `\ForceSolutions` without editing the document, so the default of the document is overridden by the macro. The macro is overridden in turn by the key of an answer. Thus the former command `\dotsBlank`, whose dots stay in every version, becomes an answer with `policy=blank`.

The form `disclosure placeholder` is a command form with the fields `placeholder` and `count`. The form is declared by the package with the key `box=false`, so its skin draws on the line in progress. In the classic look, the dotted line is drawn by the command `\dotuline` of the package `ulem` with leaders. The dots of leaders are aligned on the enclosing box. Therefore, with a box around the form, the dots would be set at other positions than the former blanks. The dotted underline and the ellipses are drawn by the skin `classic-disclosure`. The package `ulem` is loaded by that skin with its option `normalem`, unless `ulem` was loaded by the document before.

Two values of the former blanks are dropped by the package. The policy `hidden` served only the clickable answers of the deleted option `interactive`. The blank line, an unmarked placeholder, has no known use.

Amended on 2026-12-15: the disclosure command, its policy and its placeholder.

### Sequences

A sequence orders named stages. Each link joins two of its stages, and one stage is marked as current in each drawing. Each sequence is declared by name in a document, and is named by each of its stages, links and drawings. An error is raised for an undeclared sequence or stage. Thus the course sequence and the outline of a deck never share their stages, and more than one outline can be drawn in a document. A sequence is declared and drawn through four commands:

- a sequence is declared with `\scholiaDeclareSequence{<sequence>}{<keys>}`, which takes keys of the component `sequence`;
- a stage is declared with `\scholiaDeclareStage{<sequence>}{<stage>}{<keys>}`, which takes the keys `title`, `subtitle`, `color` and `engine/<engine>={…}`;
- a link between two stages is declared with `\scholiaDeclareLink{<sequence>}{<from>}{<to>}{<keys>}`, which takes engine groups as its only keys;
- the sequence is drawn with `\scholiasequence[<keys>]{<sequence>}`, which takes keys of the component `sequence`.

The defaults of a sequence are given by the keys of its declaration. These defaults take effect after the setup and before the keys of a drawing. The key `title` is required for a stage. The number of each stage is given by the order of declaration. The keys of a stage are replaced by a second declaration, whereas its place is kept. A stage name may be a number, such as `1`, so the indices of the current stages are kept as names by the rewrite.

A sequence, a stage or a link can be declared by a document in the preamble or in the body, before the drawing. The body is needed by a session deck, because its list of sessions is input inside a frame. At each drawing, the existence of both ends of each link is checked by the package.

The component `sequence` declares two keys. The form `sequence list` or `sequence diagram` is selected by the key `form`, with the value `list` or `diagram`. Both forms are of kind `display`. The current stage is named by the key `current`. Within a drawing, the current stage has the state `current`. A stage numbered before the current stage has the state `past`, and a stage numbered after it has the state `upcoming`. When `current` is empty, every stage has the state `neutral`.

The fields of the record of both forms are `sequence` and `current`. The stages and links of the sequence are read by a skin through five commands:

- a command is applied to each stage, in order, as `<command>{<stage>}`, with `\scholiaMapStages{<sequence>}{<command>}`;
- the property `title`, `subtitle`, `color`, `number` or `engine/<engine>` of a stage is read with `\scholiaStageProperty{<sequence>}{<stage>}{<property>}`, which expands to it;
- the state of a stage within the current drawing is read with `\scholiaStageState{<stage>}`, which expands to it;
- a command is applied to each link, in order, as `<command>{<link>}`, with `\scholiaMapLinks{<sequence>}{<command>}`;
- the property `from`, `to` or `engine/<engine>` of a link is read with `\scholiaLinkProperty{<sequence>}{<link>}{<property>}`, which expands to it.

The engine groups of stages and links are stored by the package itself, and the engine of each group is noted to the core. These engines are treated by the core as the engines of component groups. Each of them that has no registered skin is listed in the warning at the end of the document.

In the diagram skin of `scholia-classic`, the node of each stage is named after the stage, so a stage node, such as `5.north`, may be named in the path of a link. The path between the ends of a link is given in the key `path` of its group `engine/tikz`, by default `--`. The arrow is styled by every other key of that group. A stage without the key `color` takes the portable key `color` of the drawing, else black.

The sessions of a course deck can be declared as the stages of a sequence `course`. That sequence must be declared by the deck with the command `\scholiaDeclareSequence{course}{form=list}`. That declaration takes one line, and only a number and a title are used by each session. Therefore, no course module is shipped by `paideia`. The sessions of a chapter can be input by its deck inside a frame, and the sequence can then be drawn with the command `\scholiasequence[current=<session>]{course}`.

Amended on 2026-12-11: the sequences, the path of a link and the colour of a stage.

Amended on 2026-12-15: the course sequence is declared by a deck, without a module of `paideia`.

Amended on 2027-01-01: the states `past` and `upcoming` replace the state `other`.

### Skin interface

A *form* is a type of rendered output, such as a block or an inline tag. Each form declares its own record of fields. Forms are declared by two packages:

- `scholia`: block, mark, tag, badge, sequence list and sequence diagram;
- `paideia`: resource tag, typed-page frame, typed-page banner, exercise level, column layout, table, points, item and disclosure placeholder.

The grading tables, the competency grid and the resource index are drawn by the table form of the package `paideia`. The fields of the table form and of the form `points` are defined in the section [Grading](#grading), and those of the form `disclosure placeholder` in the section [Disclosure](#disclosure). The column kind `check` is defined in the section [Competency grid and resource index](#competency-grid-and-resource-index).

Each form must have a plain skin, shipped by the package that declares the form and written without a box engine, TikZ or icons. The label of a role is printed by the plain skin of each form of the role, so that the role remains legible without colour or icon. In the sign of that skin, the label and the number are set in bold, and the provisional string of the package `scholia` in italics. In its heading, the sign is followed by the title in parentheses, then by the extras. The body of a block opens with the heading, unless the key `title row` is `false`. The heading forms the first words of the first paragraph of the body, so a long heading breaks across lines. In a mark, the heading is printed as the paragraph of the mark, with the vertical space of a block, and in a tag, it is printed in brackets. In a badge, the sign is printed alone, as the icon is drawn alone by a look. No box is drawn by the plain skins, so the keys `breakable` and `title align` and every engine group are ignored by them. The key `width` is read by these skins only as the length of a placeholder line. In their plain skins, the other forms have the following renderings. In both sequence forms, the sequence is a list. In a resource tag, the label of the type and the number are printed in bold, then the title in parentheses, all in brackets. When the key `arrow` is `true`, the brackets are preceded by an arrow. In a typed-page banner, the label of the type is printed in bold, the chapter on the next line, then the title, large and in bold. In a typed-page frame, no border is drawn around the pages. An exercise level is printed as one star per level. In a column layout, the columns are those of the package `multicol`, and the default rule of that package is drawn when the key `rule` is `true`. The number of an item is printed in bold with a full stop for every marker, and the continuation lines are indented by 2em, or by 4em in a nested item. The points are printed in brackets at the right margin of the line. In a disclosure placeholder, a line is an underlined blank as long as the key `width`, or 3cm without that key, and dots are printed as the ellipses. Every table is set in one layout. In that layout, the title row, the header, the labels and a total are set in bold, and the label and text cells are set ragged right. A rule is drawn under the header and above a total, a blank before the points of a score, and an empty square in a check cell. The word *plain* means without colour, frame or icon, and is used in the same sense for the plain colour and font themes of SlateFlow.

Each skin must be registered, by a package or a theme, with a name, the name of its engine and the forms implemented by the skin. A registered skin serves any instance that names it with the key `skin`. A *theme*, such as the theme `classic` of the package `scholia-classic`, also assigns skins: one skin to each form drawn by it, and optionally one skin to a role. The skin of a card is only registered by the bridge of Diakosmos, so no skin is assigned by that bridge to a form or a role. The engine of a skin is activated by the registration of that skin, so that engine is no longer listed in the warning at the end of the document.

Several forms may be implemented by one skin. Each role can receive at most one skin from a theme. Therefore, when the look of several forms is changed by a role, each of these forms must be implemented by the skin of that role. Thus the block of the role `proof` is drawn by the skin `classic-attached` with an attached title, and its mark as a dotted bar.

When one drawing of a look varies for some roles, each variant must be declared by the look as a skin of its own, named after its drawing, and that skin must be assigned to the roles by the theme of the look. Thus the skin `classic-outlined` is assigned to the role `summary` by the theme `classic`, and the skin `classic-caption` to the role `example`. No role should be named in the code of a skin, so that a role declared by a document can take any of these looks, through a theme or through the key `skin`. The one exception is the skin `classic-exercise`, in whose code the role `solution` is named to be drawn on white. When a form is not implemented by the skin of a role, that form takes the skin of the form: the mark of the role `example` stays a title-bar mark.

When one theme is loaded by a document, that theme is used. When several themes are loaded by a document, these themes must be listed in the key `skins/theme` of the setup command `\scholiasetup`, in order of preference. Like the component `strings`, the component `skins` is reserved: it must not be declared by a package, and the portable keys do not apply to it. Without the key `skins/theme`, an error that names the key is raised by the core at `\begin{document}`. The order is read once by the core, at `\begin{document}`, so an error is raised by a setup of the key in the body. The choice between two themes never depends on the load order.

The skin of each instance is resolved by the core in this order:

1. the key `skin` of the instance; an error is raised for a skin that does not implement the main form of the instance;
2. the default of the key `skin` set by a document for a role with the setup command `\scholiasetup`, when the form is implemented by that skin; otherwise the form takes the next step, and the skin and the form are named once in the log;
3. the first theme, in the order of the key `skins/theme`, that assigns a skin to the instance's role or to its form; within that theme, the skin assigned to the role precedes the skin assigned to the form, and serves only when it implements the form;
4. the plain skin of the form.

The *main form* of an instance is drawn first. An *inner form* may then be drawn by a feature with the keys of the same instance, such as the form `exercise level` in the heading of an exercise, or the form `typed-page banner` inside the form `typed-page frame`. The drawing of the main form is chosen by the key `skin` of the instance. An inner form takes that skin only when the form is implemented by the skin. Otherwise, the form passes to step 3, and the skin and the form are named once in the log. When the field `skin` is given by a feature in its call, that field must name a skin of the form, so an error is raised for any other skin.

Each instance is resolved by the core before the skin is called. The resolved record is read by the skin through an accessor. The record of every form holds three kinds of fields:

- the fields of the core: `form`, `role`, `skin` and `engine`; the option group addressed to the skin's engine is held by the field `engine`;
- the portable keys given on the instance, such as `color`, `width` and `breakable`;
- the declared fields of the form: they are given by the feature in its call to the skin, and a portable key, such as `title`, may also be overridden by a field of the call.

The four forms of a role declare four fields:

- `label`, the label of the role, read from the string table of its package;
- `number`, the declared key `number`, or else the value of the counter of the role;
- `extras`, a further title slot, empty for the roles of the package `scholia` and filled by the preparing command of a role, as with the level of an exercise;
- `provisional`, the declared key `provisional`.

The colour name and the icon name of the role reach the record through the portable keys `color` and `icon`, whose defaults are taken from the role entry by the component of the role. The title slot `title` is the portable key of that name.

The position and the order of the title slots are decided by the skin. Begin code and end code are supplied by a block skin, and the body is typeset between them by TeX. The body is never passed to the skin as a macro argument, so verbatim content remains valid inside a block. The code of a tag or badge skin is a single part, set by the core in a horizontal box. For a command form declared with `box=false`, the code is run in a group on the line in progress, without the box. The output is then placed on the line by the skin, and each part that must not break is boxed by the skin, as in the skins of the points at the right margin. The code of a mark skin is also a single part. The mark stands in a paragraph of its own, because the paragraph in progress is ended by the core before the code is run, and the paragraph of the mark is ended after it.

The data used only by the drawing of a skin are read by that skin from the option group addressed to its engine. Thus the position of each stage and the path of each link are read by the diagram skin of the package `scholia-classic` from the group `engine/tikz` of the stage or the link, and that group is ignored by the plain list skin.

Forms, skins and themes are declared and used through ten commands of the core, called by packages, themes and features:

- a form is declared, with its kind, its fields and its plain skin, by `\scholiaDeclareForm{<form>}{kind=<kind>, fields={…}, plain=<skin>}`; the kind is `environment`, as for the block, `display`, as for the mark, or `command`, as for the tag and the badge; the code of a command form runs on the line in progress, without a box, when the form is declared with the key `box=false`;
- a skin is registered with its engine by `\scholiaDeclareSkin{<skin>}{<engine>}`; the engine name is empty for a skin without an engine;
- the code of a skin for one form is given by `\scholiaDeclareSkinForm{<skin>}{<form>}{…}`, in the parts `begin` and `end` for an environment form, and in the part `code` for a command or display form;
- a theme is declared with its assignments by `\scholiaDeclareTheme{<theme>}{form/<form>=<skin>, role/<role>=<skin>, …}`;
- further skins are assigned to forms and roles in a declared theme by `\scholiaExtendTheme{<theme>}{form/<form>=<skin>, role/<role>=<skin>, …}`, so that the skins of the forms of another package can be added by a look once that package has loaded;
- an instance of an environment form is opened by `\scholiaSkinBegin{<form>}{<fields>}` and closed by `\scholiaSkinEnd{<form>}`;
- an instance of an environment form is opened without a matching end by `\scholiaSkinOpen{<form>}{<fields>}`, and the record of the enclosing instance is restored after the begin code;
- an instance of a command or display form is drawn by `\scholiaSkinUse{<form>}{<fields>}`;
- a field of the current record is read by `\scholiaField{<field>}`; a declared field absent from the call reads as empty.

Four facts are checked by the core at `\begin{document}`, and an error is raised for each one that fails:

1. each form is implemented by its plain skin;
2. the parts `begin` and `end` are given by each implementation of an environment form, and the part `code` by each implementation of a command or display form;
3. each skin assigned by a theme is registered, and each skin assigned to a form is a skin of that form;
4. each theme named by the key `skins/theme` is declared.

Amended on 2026-12-10: the commands of the skin interface, the fields of the record, the key `skins/theme` and the role skin that does not implement the form.

Amended on 2026-12-10: the kind `display` of the mark form, the four fields of the forms of a role, the heading of the plain skins, and the badge form.

Amended on 2026-12-18: the default skin of a role that does not implement the form, the key `skins/theme` in the body, and the inner forms of an instance.

Amended on 2026-12-10: the requirement of the package `scholia-classic`, the skins that implement several forms, and the variant looks of a drawing.

Amended on 2026-12-11: the command that extends a theme, and the form `resource tag` with its plain skin. Amended on 2026-12-11: the heading of the plain block, which breaks across lines.

Amended on 2026-12-15: the form `item` and its plain skin, and the command `\scholiaSkinOpen`.

Amended on 2026-12-15: the key `box` of a command form, and the forms `points` and `table` with their plain skins.

Amended on 2026-12-30: the number of commands of the skin interface, the name of the theme `classic`, and the role named by the skin `classic-exercise`.

### Keys

The defaults of each package are set by one setup command: `\semeiasetup`, `\scholiasetup`, `\paideiasetup` and `\scholiaclassicsetup`. These defaults are grouped under one subtree per component, `<component>/<key>`. The same key name is used for an instance option and for its default. The keys given on an instance are of three kinds:

- the keys of the component: the portable keys and the keys declared by its package;
- `engine/<engine>={…}` groups, read only by a skin of that engine;
- any other key, rejected by the core with an error.

The portable keys are fixed by the core. These keys are accepted by every component drawn by a form, and are mapped by every skin onto its engine:

- `skin`, `color`, `icon`, `title` and `width`, with any value;
- `title align`, with the value `left`, `center` or `right`;
- `title row` and `breakable`, with the value `true` or `false`, and `true` when the key has no value.

Each further key of a component is declared by a package together with its default. A declared key may serve the skins as well: the declared keys `provisional` and `number` of the block are read by every block skin. A declared key whose default is `true` or `false` is boolean: it takes the value `true` or `false`, and `true` when the key has no value.

The setup commands and the keys of the packages are declared, applied and read through eight commands of the core, called by the packages:

- the setup command of a package is declared by `\scholiaDeclareSetup{<command>}{<package>}`, with which the setup command `\scholiasetup` is also declared by the core;
- a component and its keys are declared by `\scholiaDeclareComponent{<package>}{<component>}{<key>=<default>, …}`. A component of settings, which is drawn by no form, is declared by the starred command `\scholiaDeclareComponent*`. An example is the sizes of a sequence in the package `scholia-classic`. Such a component takes its declared keys only, so an error is raised for a portable key or an engine group;
- a key that holds the name of an environment or of a command is declared as such by `\scholiaDeclareName{<package>}{<component>/<key>}{<kind>}{<construct>}{<code>}`, with the code that defines the name;
- the keys of one instance are applied by `\scholiaSetKeys{<package>}{<component>}{<keys>}`;
- the keys of the current instance are read by `\scholiaKeyValue{<key>}` and `\scholiaEngineGroup{<engine>}`;
- the default in force of a key is read by `\scholiaSetupValue{<package>}{<component>}{<key>}`. The command expands, and can be called by a skin inside the instance of another component, for example to read the key `color/darken` of the package `scholia-classic`;
- the engine of a group stored by a package outside a component, such as the group of a stage, is noted by `\scholiaNoteEngineGroup{<engine>}`.

The keys of the setup command `\semeiasetup` are defined by the package `semeia` itself, because that package loads without Scholia.

The group of an engine joins two sources. The setup group of that engine is replaced by a setup, and the group of an instance follows the setup group.

Each group addressed to an engine without an active skin is ignored by the core. At the end of the document, these engines are listed in one warning, together with each engine noted by the command `\scholiaNoteEngineGroup` that has no active skin.

The core is written in expl3, and its keys are defined with the key interface of the LaTeX kernel, so no package is required by the core. Amended on 2026-12-09.

Amended on 2026-12-10: the key scheme of the core, and the boolean declared keys. Amended on 2026-12-11: the name of the setup command of the package `scholia-classic`, and the command that notes the engine of a group stored outside a component. Amended on 2026-12-18: the components of settings.

### Names

The public names follow one convention, so that each name states its object:

- a declaration command takes the name `\<package>Declare<Object>`, such as `\semeiaDeclareIcon`, `\scholiaDeclareRole`, `\scholiaDeclareAdapter`, `\paideiaDeclareResourceType` and `\paideiaDeclareItem`;
- a command that draws a declared object from its name carries the package prefix, such as `\semeiaicon`, `\scholiasequence` and `\paideiaresource`;
- a command that reads declared objects for a package carries the package prefix and capitalized words naming the object read or the action, such as `\scholiaEntryProperty` and `\scholiaMapEntries`;
- a command that tests whether an object is declared takes the name `\<package>If<Object>TF`, such as `\scholiaIfEntryTF`, where its true and false branches are named by `TF`, as in the command `\IfBlankTF` of the kernel;
- every command of the package `semeia` carries the package prefix, such as `\semeiaarrow` and `\semeiahalo`, because these common words are also defined by graphics packages, such as the command `\arrow` of the package `tikz-cd`;
- a name used in the body of a document states its object without a prefix, such as `exercise`, `solution`, `typedpage` and `\answer`;
- a key consists of lowercase words separated by spaces, such as `title align` and `stage width`;
- a skin takes the name `<look>-<drawing>`, such as `classic-titlebar`, because the skins of every look share one registry, and the plain skins of a package take the name `<package>-plain`;
- a theme takes the name of its look, such as `classic`.

Amended on 2026-12-10: the names of the commands that read and test declared objects.

Amended on 2026-12-10: the names of skins and themes.

New interfaces and rewrite targets are named by the convention, but no persisting interface is renamed.

One name denotes one concept, and one concept takes one name.

^one-name

This rule was applied to five names by the task `naming`:

- The resource type `notion` holds theoretical contents, in contrast with practical methods, so it becomes `knowledge`.
- The resource type `autocheck` becomes `selfcheck`, the name of its English label. A self-check receives no grade, whereas a resource of the type `assessment` receives one.
- The resource type `diagnostic` holds the sheet that diagnoses the errors of one student after an assessment, so its labels become "Student Diagnostic" and "Diagnostic individuel".
- The block that follows an exercise and the resource type of the pages of solutions hold the same content at two scales. Both take the name `solution`, as the role and the resource type `exercise` share theirs.
- A step is an action of a procedure, such as an item of a method. An element of a sequence is a *stage*, a position in a progression.

Amended on 2026-12-11: the names settled by the task `naming`.

The body names of the declarations of each package are defined by the core at the end of the preamble, after a check of each name. Such a name is declared by a package with the command `\scholiaDeclareName`, with the key that holds the name and the construct that takes it. When a name is taken, an error is raised that names the construct and its renaming key, such as `exercise/block name`, `columns/name`, `typedpage/name` or `points/name`. When a name is empty, an error is raised that names the key. A renaming key belongs to the preamble, so an error is raised by a setup of that key in the body. An error is also raised when that key is given on one instance, because a name holds for the whole document. The name of the command `\paideiaresource` has no key, because it carries the prefix of the package. The check runs after every package has loaded, so a clash is detected in either load order. Two clashes occur with current packages:

- the environment `solutionbox` of the class `exam`, under which the key `solution/block name` is set to `paideiasolutionbox` by the adapter `paideia-exam`;
- the command `\answer` of several exam-sheet packages, with which the key `disclosure/name` must be set by a document.

The names are defined by the core in the hook `begindocument/before`, under the label `scholia-core`, in the order of their declarations. A body can be changed by a consumer through the hooks `env/<name>/begin` and `env/<name>/end` of the kernel, or redefined in the argument of the command `\AtBeginDocument`. The command `\renewenvironment` applied to a body name in the preamble fails with an error, because the name does not exist yet. Amended on 2026-12-10: the ways in which a body is changed by a consumer. Amended on 2026-12-18: the command that declares a name, and the errors of a renaming key in the body, on one instance and without a value.

### Strings and language

The string tables of each package are owned by that package, and their lookup is owned by the core. A table holds the strings of one package in one language. The language is named by a code, such as `en` or `fr`. The tables are served by five commands of the core:

- the strings of a table are declared by `\scholiaDeclareStrings{<package>}{<code>}{<string>=<text>, …}`, and a string is replaced by a later declaration of that string;
- the prefix of the table files of a package is given to the core by `\scholiaDeclareStringFiles{<package>}{<prefix>}`, so no file name of a package is known to the core;
- language names are mapped to a code by `\scholiaDeclareLanguage{<code>}{<names>}`;
- a string is read by `\scholiaString{<package>}{<string>}`, and an error is raised by that command before `\begin{document}`;
- the availability of a text through the command `\scholiaString` is tested by `\scholiaIfStringTF{<package>}{<string>}`.

The commands are completed by two keys under the reserved component `strings`. A string of a package is overridden in every language by the key `strings/<string>` of the setup command of that package. The language is set explicitly by the key `strings/language` of the setup command `\scholiasetup`. After `\begin{document}`, an error is raised by that key. The portable keys do not apply to the component `strings`.

The strings are selected by the core in four steps:

1. When the prefix of a package is given, the English file `<prefix>-en.tex` is input by the core. English serves as the fallback, and its strings form the keys `strings/<string>` accepted by the setup command of the package.
2. At `\begin{document}`, the language is taken by the core from the key `strings/language`, or else from the macro `\languagename`. The macro `\languagename` is defined by both packages babel and polyglossia, and the core runs after both, so a language selected in the preamble after loading still applies.
3. The language name is mapped to a code by the alias list. A name with a region, such as `french-ca`, maps by the part before its hyphen. English is selected for a name without a code, with one information message.
4. For each package, the file of the selected code is input by the core, unless that table is already declared. This file is read with the standard catcodes of a document, so a character made active by the package babel, such as `?` in French, stays a character. A string missing from the table falls back to English, and the missing strings are listed in one information message.

At `\begin{document}`, each role without an English label is rejected with an error by the module `scholia-blocks`, and each resource type without one by the module `paideia-resources`. The declaration to write is given in each message.

A language can be added by a document with the command `\scholiaDeclareLanguage` and a table, in a file or in its preamble.

Amended on 2026-12-10: the tables and their files, the aliases, and the keys under `strings`.

Amended on 2026-12-18: the test of a string, the checks of the role labels and of the type labels, and the language key in the body.

### Icons

The interface of an icon is its registered name. The names of the icon set are declared by the module `semeia-icons`, and a name can be registered or overridden by the command `\semeiaDeclareIcon`. The icon of a registered name is drawn by the command `\semeiaicon`. For a file name, an error is raised that names the command `\semeiaDeclareIcon`. An icon name is held by a role entry or a resource-type entry. The icon is drawn by a skin of a look with the command `\semeiaicon`, and no icon is drawn by a plain skin. An icon takes the colour in force, unless a colour of its own is given to it by the look. Thus an icon is drawn by the banner skin of the package `scholia-classic` in the colour `scholia-classic-icon-<icon>` when that colour is defined by the palette of the look. For the star, that colour is defined by the palette, in gold. The command `\scholiaicon` is rewritten as the command `\semeiaicon` by the rewrite script, and each file name of the registered set as its icon name.

### Adapters

The adapter registry is held by the core. Each adapter module is declared by its package with the command `\scholiaDeclareAdapter{<class>}{<module>}`. Each module declared for the loaded class is loaded by the core at the end of the package. A fallback module is declared with the class value `*`. The fallback modules of a package are loaded by the core only when no module is declared by that package for the loaded class. Thus the adapter `paideia-article` is declared by the package `paideia` for the class `article` and for the class value `*`. Therefore, other paged classes, such as `report` and `scrartcl`, receive the article behaviour. The adapter `paideia-exam` is also declared by the package `paideia`, for the class `exam`. That class loads the class `article`, so both adapters are loaded by the core. No file of the package `paideia` is named in a file of the package `scholia`. Amended on 2026-12-09: the class value `*`.

An adapter acts through a hook run by the feature where the behaviour of the class enters. Thus the hook `paideia/typedpage` is run by the module `paideia-pages` at the start of each typed page, once the state of the page has been set by that module. The page style is set in that hook by the adapter `paideia-article`. The state of the page is read at shipout by the header and the footer. By then the keys of the instance may have been rebound by a block on the page, so that state is kept by the feature in variables of its own until the page ends.

The page style is written by the adapter with the interface of the kernel, without the package `fancyhdr`. That package stops under a class that defines the command `\lhead`, such as the class `exam`, and its command `\fancyhead` is forbidden by the class `elpres`. The section marks of the document are also replaced by that package. As the fallback of every paged class, the adapter must not depend on commands that may already be defined by a class.

A name of the package may also be given another default value by an adapter, when that name is defined by the class. Thus the block of the role `solution` is named `paideiasolutionbox` by the adapter `paideia-exam`. The key of that name is set by the adapter before the setup of the document, so this default is replaced by a name set by the document.

Amended on 2026-12-11: the hook through which an adapter acts. Amended on 2026-12-18: the page style without the package `fancyhdr`, and the adapter `paideia-exam`.

## Load-time options

Each former load-time option of the file `scholia.sty` becomes a key or disappears:

| Former option | Replacement |
| --- | --- |
| `english`, `french` | automatic detection; it can be overridden by the key `strings/language` of the setup command `\scholiasetup` |
| `solutions` | the document-level default of the disclosure policy, the key `disclosure/policy` of the setup command `\paideiasetup`; it is still set to `shown` by a macro `\ForceSolutions` defined before the end of the preamble, because solutions are selected by builds through that macro |
| `interactive` | deleted; the policy, `blank` or `shown`, is given by the key `policy` of the disclosure command of the package `paideia` |
| `noicons` | deleted; it is not used in any maintained document, and no icon is drawn by the plain skins |
| `beamer` | deleted; the adapters declared for the loaded class are loaded from the adapter registry |
| `minimal` | deleted; only the modules used in a document should be loaded by it |
| `draft` | deleted |

^flag-map

Amended on 2026-12-30: the key `strings/language`, formerly named `language` in the table.

## Public boundary

The public entry points are the loading lines `\usepackage{semeia-icons}`, `\usepackage{semeia-shapes}`, `\usepackage{scholia}`, `\usepackage{scholia-math}`, `\usepackage{scholia-sequence}`, `\usepackage{scholia-classic}` and `\usepackage{paideia}`. No umbrella package remains. Maintained documents must migrate in the same change set as the release that introduces the packages. A document that stays at an earlier release keeps its behavior there.

An interface persists only for one of three reasons:

- the name is used in maintained documents, and those documents cannot be migrated by a mechanical rewrite;
- the behavior is wired into a consumer's build;
- the behavior is required by another interface that persists.

^persistence-rule

Every interface without such a reason must be deleted by the split, including commands with no known use, unread strings, icons with no registered name and duplicate definitions. Internal module paths remain private.

The supported classes are `article`, `beamer` and `exam`. The classes `article` and `beamer` have regression fixtures, and the class `exam`, for which the adapter `paideia-exam` is declared by the package `paideia`, has the document cases of the group `exam` of that package and of the group `classic-exam` of the package `scholia-classic`. Other paged classes are not added to the supported set by their fallback code.

Amended on 2026-12-24: the class `exam` among the supported classes.

Until the task `repository-split`, the four packages are held by the repository as four l3build modules, so that a change to a shared interface lands in one commit. The packages `semeia`, `scholia-classic` and `paideia` will be moved by that task, each with its history, to their repositories. SlateFlow moves to a repository of its own, without a bridge to the package `scholia`. No package of this repository requires Diakosmos, SlateFlow or a private build tool.

## Acceptance gates

Before source moves, every exported command and load-time option must be assigned to an owner or to deletion in the [public-surface inventory](public-surface-inventory.md). Afterward, every slice must pass four gates.

### Contract gate

Each feature must be rendered by a minimal test skin that imports no value from a look. Each adapter that imports a skin module is rejected by the [static gate](#static-gate).

A package that declares no form, such as the package `semeia`, has no skin to test. Such a package passes the gate when four facts hold:

- each feature is drawn by a test document that loads the package without loading Scholia;
- Scholia, Diakosmos and SlateFlow are not named in any file of the package;
- no colour is defined in a file of the package, so each icon and shape takes the colour in force unless a colour is set by a key;
- the only packages loaded by the package are those used by its features: `graphicx`, `xcolor`, `pgfkeys` and `tikz` for the package `semeia`.

Amended on 2026-12-10: the gate for a package without forms, and the static rule that rejects an adapter that imports a skin module.

### Static gate

Each production file is assigned to a target unit with one layer by the target record `tests/targets.yaml` of its package. The production files of a package are the `.sty` and `.tex` files of its folder `src/`. Text after an unescaped `%` is discarded by the checker, then the remaining token stream is scanned. Every macro body is included in the scan. The right side of the primitive `\let` is also included, so a forbidden token is not hidden by a local wrapper.

Core and feature files must not contain the following detectable syntax. In each row, one class is named, and every member rejected by the checker is listed, including the expl3 forms:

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

Files outside adapters must not contain the following detectable syntax:

| Class | Rejected syntax |
| --- | --- |
| Beamer | `\frametitle`, `\framesubtitle`, `\pause`, `\onslide`, `\only`, `\uncover`, `\visible`, `\invisible`, `\alt`, `\temporal`, `\againframe`, `\mode`, `\usetheme`, `\usecolortheme`, `\usefonttheme`, `\useinnertheme`, `\useoutertheme`, `\AtBeginSection`, `\AtBeginSubsection`; a control sequence beginning with `\beamer`, `\setbeamer`, `\usebeamer`, `\insertframe`, `\insertshort`, `\insertsection`, `\insertsubsection`, `\inserttitle`, `\insertsubtitle`, `\insertauthor`, `\insertdate`, `\insertinstitute`, `\insertpagenumber` or `\inserttotal` |
| Page style | `\pagestyle`, `\thispagestyle`, `\markboth`, `\markright`, `\lhead`, `\chead`, `\rhead`, `\lfoot`, `\cfoot`, `\rfoot`; a control sequence beginning with `\fancy` or `\ps@` |
| Section style | `\titleformat`, `\titlespacing`, `\titlelabel`, `\titlecontents`, `\@startsection`, `\@seccntformat`, `\allsectionsfont`, `\sectionfont`, `\subsectionfont` |
| Page geometry | `\geometry`, `\newgeometry`, `\restoregeometry`, `\savegeometry`, `\loadgeometry`, `\enlargethispage`, `\typearea`, `\areaset` |
| Class call | `\@ifclassloaded`, `\@ifclasswith`, `\@ifclasslater`; a control sequence beginning with `\IfClassLoaded` or `\IfClassAtLeast` |
| Import | `beamer`, `beamerarticle`, `fancyhdr`, `scrlayer-scrpage`, `titlesec`, `titletoc`, `titleps`, `sectsty`, `geometry` or `typearea` in a package import |

Adapter files must not contain the following detectable syntax:

| Class | Rejected syntax |
| --- | --- |
| Skin import | `\usepackage`, `\RequirePackage`, `\RequirePackageWithOptions`, `\input`, `\@@input`, `\@input`, `\include`, `\InputIfFileExists`; a control sequence beginning with `\file_input:`, `\file_input_raw:` or `\file_if_exist_input:`; each one when it loads a file of a target of the skins layer, or a name built from a control sequence |

A package name is resolved by the checker to the file `<name>.sty`, and an input name without extension to the file `<name>.tex`. Then that file name is compared with the file names of the targets of the skins layer, because in TeX an installed file is found by its name alone. These targets are read by the checker from the target record of the package and from the records of its requirements. The plain skins of a package may be loaded by its entry or by one of its features, so a skin import is rejected in adapter files only.

These scans are bypassed in three cases only. Tests and examples lie outside the production-file inventory. Record fields may be named by the skin interface, and portable key names such as `breakable` may be declared by the key scheme, but no other rejected syntax may occur in either. Finally, the class calls may be used by the adapter registry of the core only to load the declared adapters.

An explicit allowlist entry is required for code that builds a control-sequence name at runtime. The entry must name a declared core or feature interface. A name is built from text by three kinds of commands:

- the primitives `\csname` and `\ifcsname`, and the kernel commands `\@namedef`, `\@nameuse`, `\@ifundefined`, `\UseName` and `\ExpandArgs`;
- each command of the package `etoolbox` that takes a command name as text, such as `\csdef`, `\csappto`, `\csnumdef`, `\ifcsdef` and `\listcsadd`;
- each expl3 function with an argument of type `c` or `v`, such as `\use:c`, and `\cs:w`.

Outside an allowlisted interface, each of these commands fails the check in core and feature files. For each table row and bypass case, matching source must be planted in a test, and the expected result must be confirmed by that test.

This gate is run by the command `support/static-boundary check --package <name>` in the check of each package. Each requirement of the package is named by the option `--requires` of the command. The layers are read by the gate from the target record of the package, and each production file not assigned by this record is rejected. The allowances of a target are held by its mapping `static-gate`. The key names of a core target are admitted by the key `declares-key-names` of that mapping, the class tests of a core target by its key `adapter-registry`, and the interfaces that build control-sequence names by its list `name-builders`.

Amended on 2026-12-10: the table of adapter files, and the commands that build a name from text.

Amended on 2026-12-24: the target record of each package, in place of the table of target units and of the gate record `tests/static-boundary/gate.yaml`.

### Palette gate

The colours of the package `scholia-classic` have one source, the records of the folder `scholia-classic/palette/`. These records are compiled by the palette compiler Chromata into LaTeX layers, as listed in the manifest `scholia-classic/chromata.yml`. The layers are committed, so they can be loaded by a document without Chromata. The colours are divided among the records by their readers:

| Record | Content | Names in LaTeX |
| --- | --- | --- |
| `hues.palette.yml` | every colour value, named after its hue | `scholia-classic-hue-<hue>`, private to the look |
| `scholia.palette.yml` | the hue of each role of the package `scholia` and of its module `scholia-math` | `scholia-<role>` |
| `paideia.palette.yml` | the hue of each role of the package `paideia` | `paideia-<role>` |
| `resources.palette.yml` | the hue of each resource type of the module `paideia-defaults` | `paideia-resource-<type>` |
| `marks.palette.yml` | the hue of each colour read by a skin under a name of its own | `scholia-classic-<name>` |

The names of a record share one prefix, because one layer per record is written by Chromata, with one prefix. The tints of a skin must be mixed by the skin itself. A tint held by a layer would be copied when the look loads, so a colour redefined by the document would be ignored by the tint.

This gate is run by the command `scholia-classic/scripts/palette check`, and the layers must be refreshed by the command `scholia-classic/scripts/palette write` after an edit of a record. Three states are rejected by the gate. The last two concern the colours darkened by the share recommended by the manual for the key `color/darken`:

- a layer that differs from its record;
- an icon of a role whose contrast on its badge is below 3, the minimum of WCAG 2.1 for a graphic that carries information (criterion 1.4.11);
- a text in the colour of a role, in that of a resource type or in a grey of the skins, whose contrast on its ground is below 4.5, the minimum of WCAG 2.1 for a text (criterion 1.4.3).

By default, the texts and the icons of a role are drawn by the look in the original colour of the role, and some of these colours are below both minimums. The percentage of black to mix with them, 0 by default, is given by the key `color/darken` of the setup command `\scholiaclassicsetup`. The mixture is computed by the command `\__scholia_classic_darken:n` of the file `scholia-classic-colors.tex`. That command is applied by the skins to the titles with their icons, the caption of an example, the label of a typed page, the points of a question, the icon of a badge, and the grey texts, which are the chapter of a typed page and the stages of a sequence other than the current one. One text departs from the original colour by default: the title of a mark in the skin `classic-run-in` always holds at least 40% black, so that title is changed by the key only above 40. The title of the competency grid is left unchanged by that key, because its colour is given by the document alone and shared by the header row.

A colour is mixed by Chromata with white only, so a mixture with black cannot be held by a record. Therefore, the recommended share is read by the gate in the manual of the package `scholia-classic`, the fill of the badges in the file `scholia-classic-colors.tex`, and the colour and the ground of each title and of each grey text in the skins. The mixtures are computed by the gate for each role of the packages `scholia` and `paideia`, and for each resource type. Then each pair is measured by the command `chromata-check`. The colour given by a document or a key is excluded from the measure.

The ground of each grey text is read by the gate from one option group: the group whose key holds the text. The ground follows from the key `fill` of that group:

- a fill `black!<share>` gives a grey ground;
- a fill `#1!<share>` gives a tint of the colour of the instance. Then the text is measured on that tint of each role, of each resource type and of black, since black is the colour of an instance without the key `color`;
- a group without the key `fill` sets its text on the page, whose ground is white.

Any other fill stops the gate.

The gate fails when Chromata is absent, as the other gates do for their tools.

Amended on 2026-12-30: the title of a mark in the skin `classic-run-in`.

Amended on 2027-01-01: the ground of a grey text, read from its option group.

### Behavior and visual gate

The examples must compile through the public entry points. Article and Beamer fixtures must pass with the look `scholia-classic`, and with the plain skins alone. The current rendering of each role and form must be reproduced by that look, so a slice that moves a role must show no visual change. A change that alters the rendering on purpose must be a separate reviewed change.

Visual baseline files live below `<package>/tests/visual-baselines/<family>/<adapter>/`. Their capture, comparison and upgrade workflow is defined in the [visual-baseline protocol](visual-baselines.md). These fields are recorded by each family in the file `baseline.yaml`:

| Field | Recorded value |
| --- | --- |
| `fixture` | source fixture path |
| `toolchain` | exact external build and comparison environment |
| `dpi` | 144 dots per inch |
| `images` | selected pages, image paths, hashes and visual target identifiers |

Before a feature moves, maintainers must build its declared fixtures and commit the selected page images. After the move, those fixtures must be built with the same toolchain releases and external TeX inputs. The one exception, stated in the [visual-baseline protocol](visual-baselines.md), is the external inputs of a rewritten fixture. Both images are decoded by the comparator, and the pixels with unequal channel values are counted. No unequal pixel is admitted by the boundary gate. A failed comparison is reported with its unequal-pixel count and a diff image under `build/visual-baselines/`, and a passed comparison with the hashes of both images.

Every target unit is classified as visual or assigned to a nonvisual gate by the coverage registry. A visual target must occur in at least one image record. The targets exercised by the selected page of each image are named by that image.

Every committed page must be inspected by reviewers for its pedagogical role and visual layout. The boundary slice fails on a non-zero comparison. When authors intentionally alter a rendered page, they must submit a separate reviewed change. The images and the file `baseline.yaml` must be updated in that change.

Amended on 2026-12-30: the report of a comparison, in which the hashes of both images are given only when the comparison passes.

### Delivery gate

Each package is a standalone l3build module with its own value of the variable `ctanpkg` and its own build file in its folder. Each target of the build file at the repository root is run in the four packages. Before the checks of each package, its required packages are installed into its check tree, and its fixtures, cases and baselines compile against that tree alone. The skins for the forms of the package `paideia` are checked in the package `scholia-classic`, with `paideia` installed as a test dependency, so `paideia` never depends on `scholia-classic`. For a release, the command `l3build ctan` must be run in each package. The version of each package is held by its build file, and that version is written with the tag date into every module of the package by the command `l3build tag`. Each command `\RequirePackage` for a module of another package is followed by a date test. The minimum date of that package is written into the test by the command `l3build tag`, from the table `requirements` of the build file. With an older required package, the document is stopped by the test with an error that names that package and its minimum date. The modules of the package `scholia` install as one CTAN package, into one folder. The strings of each package are found in its own installed folder, and the icons of the package `semeia` in the installed folder of `semeia`. The dependencies of each module are loaded by bare package name, so that package hooks such as `package/scholia-core/after` match. The manual of each package is typeset from the folder `docs/manual/` of that package with the preamble `support/manual.tex`, and the PDF of the manual is shipped in the archive of the package. The examples of the manuals of the packages `scholia` and `paideia` are printed in the manual of the package `scholia-classic`, drawn by its skins. The image of the worksheet that opens the manual of `paideia` is compared with its reference page by the check of `scholia-classic`. The complete examples of the manuals are also compiled by the build file at the root against the four installed packages, as written and with the look `scholia-classic`, and the manifest of each package is regenerated by the command `l3build manifest`.

^delivery-gate

Amended on 2026-12-24: the module of each package, its version and its date tests, its manual, and the task that moves three packages to repositories of their own.

## Consequences

The source moves in five slices:

1. the primitives of the package `semeia`, because icons, badges and arrows are drawn with them by the skins of the package `scholia-classic`;
2. the core, the block grammar, the plain skins, the module `scholia-math` and the block skins of the package `scholia-classic`, with the callout roles as the first instances, because they exercise roles, icons and box geometry together;
3. the sequence module with its plain list skin, and the sequence skins of the package `scholia-classic`;
4. the features of the package `paideia` and its module `paideia-defaults`, with their plain skins and the skins of the package `scholia-classic` for their forms;
5. the transfer of the headline modes and the deck look to the repository of SlateFlow, and their deletion from this repository.

In each slice, each replaced interface that has no reason to persist must be deleted. In return for the up-front design of the grammar, a new role costs one declaration. Every block can be restyled by a new theme through one to three skins.
