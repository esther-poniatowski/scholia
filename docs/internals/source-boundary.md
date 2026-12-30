# Source boundary

**Status:** Accepted on 2026-12-05. Amended on 2026-12-06 after an independent review of the record, and on 2026-12-07 after the decisions of the [decision log](refactoring-handoff.md#decision-log). This version replaces the record accepted at commit `afcfa2b`.

This record assigns each functionality of the Scholia repository to one owner and fixes the interfaces between owners. The repository ships four packages, and each package admits its members by one rule:

- `semeia` provides graphic primitives without meaning or house values, placed by a document among its content or inside figures: icons, arrows, halos, icon badges and circled numbers;
- `scholia` provides semantic blocks and sequences for any document, with a neutral rendering;
- `scholia-classic` provides one look for the forms of `scholia` and `paideia`: the look of the current repository;
- `paideia` provides the teaching concepts and mechanisms common to teachers, with a default configuration that can be omitted or overridden by a document.

SlateFlow, a Beamer theme, leaves this repository for a repository of its own, because it serves presentations without Scholia. The packages `semeia`, `scholia-classic` and `paideia` will also move to repositories of their own, because each package is published for its own users, with its own releases and issues. This repository keeps `scholia`.

## Criteria

The source boundary must satisfy these criteria:

- Each functionality has one owner, chosen by the concern implemented in it, not by the file that holds it today.
- Two variants that differ only by data share one command, and are distinguished by a registry entry or a key.
- Dependencies point from concrete code toward declared interfaces, and the dependency graph is acyclic.
- A package holds concepts or a look, never both. A feature can be tested with a skin made only for tests, and no package of concepts loads a box engine, a drawing package or an icon.
- Each name of `semeia` and `scholia` reads as native in a document of another domain, such as a business presentation for a name born in teaching.
- A default can be changed by a document or a theme through a key, a registry entry or a skin registration, without new package code.
- A package may ship a default configuration drawn from one consumer, as a module that can be omitted or overridden by a document, once the configuration serves other users.
- An interface persists only under the [persistence rule](#^persistence-rule). Current use by a document is not a reason to persist.
- Each package remains usable without a private checkout, without Diakosmos and without SlateFlow.

## Alternatives

The former plan gave each feature family its own contract and its own renderer, with 17 contracts and 16 renderers in all. Under that plan, a theme that restyled every block would have to implement every renderer, and a new block type would cost a contract, a renderer and a fixture. The plan would win only if a theme had to draw some family outside a box. None of the observed families requires such a geometry: callouts, labels, cards, exercise frames, grade boxes and summaries differ by colour, icon, title and a small set of box layouts.

Instead, Scholia uses one block grammar. A block combines a role and a skin, and it appears in one of four forms. Each form is implemented by a skin through an interface that names no box engine. A theme is a set of skins, so one skin can restyle every role. The current look is one such theme, provided by the package `scholia-classic`, and each package of concepts ships a plain skin for each of its forms, so that a document can render without any theme. This route requires the grammar before any source moves, and its first implementation tests the skin interface on one engine only.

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

A primitive belongs to `semeia` when it carries no meaning and no house value, whether it is placed by a document among its content or inside a figure. Figure elements of a discipline, page composition and house-tuned values stay with their owners. Thus Diakosmos keeps its three-dimensional axes, its page canvas, the layered shadow of its panels and its tuned styles, and its tapered arrow moves to `semeia`.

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

The command `\semeiasetup` is defined in a base file, loaded by both modules of `semeia`, which take their defaults from the key tree of that file. Both modules belong to the skins layer, because `semeia` holds no semantic state.

The modules `scholia-core`, `scholia-blocks` and `scholia-plain` are loaded together by the line `\usepackage{scholia}`, so a document can render every block without a theme. The plain skins of the four forms of a block, held by the module `scholia-plain`, are also loaded by the module `scholia-blocks` itself, so the module `scholia-math` and the package `scholia-classic` also work alone. The modules `scholia-math` and `scholia-sequence` must be loaded separately by a document that uses them. The package `scholia`, the teaching features and the module `paideia-defaults` are loaded together by the line `\usepackage{paideia}`. The module `paideia-defaults` can be omitted by a load key of `paideia`, and any entry of that module can be redeclared by a document with the declaration command.

The current look is loaded by the line `\usepackage{scholia-classic}`. The package declares the theme `classic`, and that theme assigns a skin to each form of a role. The package requires the module `scholia-blocks`, because at `\begin{document}` the core rejects any skin of an undeclared form. The package registers the skins of the forms of `scholia-sequence` and `paideia` through the hooks `package/scholia-sequence/after` and `package/paideia/after`. In each hook, these skins are added to the theme `classic` with the command `\scholiaExtendTheme`. Thus the load order does not matter, and neither package depends on the look.

The direction of each dependency between packages follows two references. The Stable Dependencies Principle reads "Depend in the direction of stability" (R. C. Martin, column "Engineering Notebook", *C++ Report*, February 1997; *Clean Architecture*, Prentice Hall, 2017, chapter 14). A general package serves the documents of many consumers, whereas a house style serves the documents of one consumer and changes with them. Hence a house style may depend on a general package, and a general package must never depend on a house style. The Composition Root places the code that connects independent modules in the application, near its entry point, and never in a library (M. Seemann, "Composition Root", 2011, <https://blog.ploeh.dk/2011/07/28/CompositionRoot/>; *Dependency Injection in .NET*, Manning, 2011). For a document, the composition root is its preamble, or the house style loaded by its preamble.
^dependency-direction

Thus SlateFlow and `scholia`, two general packages, hold no dependency between them in either direction. The code that connects them, a *bridge*, belongs to a composition root, so SlateFlow ships no bridge to `scholia`. A bridge differs from an adapter of the [adapter registry](#adapters): an adapter connects one package to one document class. A house style such as Diakosmos belongs to its consumer, so it may hold bridges. A bridge of Diakosmos registers a card, its own or the card of SlateFlow, as a skin of `scholia` through the hook `package/scholia-core/after`. That hook runs when the module `scholia-core` loads, and immediately when `scholia-core` loaded earlier, so the skin takes effect in either load order. Within this repository, `scholia-classic` requires `scholia`. It also draws the forms of `paideia`, through a package hook, without requiring `paideia` at runtime; its checks and its manual require `paideia`. Both relations point from the look toward the concepts: a look changes with its drawings, whereas the roles and forms of `scholia` and `paideia` stay stable.

The frame chrome held by this repository before the transfer belongs to SlateFlow. The headline, the frame title and the footline are drawn by one outer theme, which can be loaded alone by a presentation with `\useoutertheme{SlateFlow}`. One of four layouts, `ribbon`, `banner`, `title-banner` or `progress-bar`, is selected by the option `layout` of this theme. Each layout sets the templates of the three Beamer elements `headline`, `frametitle` and `footline`. Two outer themes cannot combine, because the last one loaded sets these three templates. Therefore the former headline modes are layouts of the theme that also draws the section ribbon of SlateFlow.

The former headline modes are drawn by the last three layouts. The mode `objective` becomes the layout `banner`, which draws an icon and a statement. The statement is set by the command `\SlateFlowBannerStatement`, and the icon by the Beamer template `slateflow banner icon`, empty by default. The mode `frametitle` becomes the layout `title-banner`, because `frametitle` already names the Beamer element, and the mode `progressbar` becomes `progress-bar`. The former deck look forms a plain colour theme and a plain font theme. Both are composed with the layout `banner` by the theme `SlateFlowPlain`, so that presentations need not repeat the composition. The command `\titlebackground` is replaced by no command, because the same image is drawn by the Beamer template `background canvas`.

A statement in the banner serves presentations of every domain, such as the objective of a lesson or the goal of a meeting. Therefore the banner command belongs to SlateFlow, under the neutral name `\SlateFlowBannerStatement`. No command for the banner is defined by `scholia` or by `paideia`. In the teaching presentations of one consumer, the banner is set by a command of another name, `\setobjective`. Such a command is assigned to the preamble of the consumer by the [owners table](#^owners). Therefore that preamble will define `\setobjective` on the banner command and set the icon of the banner before its presentations migrate. Each call of `\setobjective` is replaced with the banner command by the rewrite script, except in a document that loads a package or a preamble file listed in the option `--keep` of the script. The migration of that consumer must list its preamble file in that option, so that its presentations keep the command `\setobjective`. The published script names no consumer.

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
- an entry is declared with `\scholiaDeclareEntry{<registry>}{<entry>}{<property>=<value>, …}`, and a second declaration of the same entry replaces all its properties and keeps its place in the order;
- the value of a property is read with `\scholiaEntryProperty{<registry>}{<entry>}{<property>}`, which expands to that value, or to an empty value for an optional property absent from the entry;
- the presence of an entry is tested with `\scholiaIfEntryTF{<registry>}{<entry>}{<true>}{<false>}`, which expands to `<true>` when the registry holds the entry and to `<false>` otherwise;
- a command is applied to each entry, as `<command>{<entry>}`, with `\scholiaMapEntries{<registry>}{<command>}`, in the order in which the entries were first declared.

Amended on 2026-12-10: the commands of the registry mechanism.

The packages declare these entries:

- the package `scholia` declares the neutral roles `error`, `example`, `idea`, `instruction`, `method`, `objective`, `question`, `remark`, `summary`, `tip` and `warning`, and its plain skins;
- the module `scholia-math` declares the roles of mathematical exposition: `definition`, `theorem`, `proof` and `notation`;
- the package `paideia` declares its own roles `exercise`, `solution`, `approach`, `hint` and `grade` in the same block-role registry;
- the package `paideia` declares the registry `exercise kind`, with the kinds `guided`, `semiguided`, `autonomous` and `modeling`, each with its icon;
- the package `paideia` declares the resource-type registry, and its module `paideia-defaults` declares eleven resource types in it.

A role of `scholia` must pass one test: its name and its label read as native in a document of another domain, such as a business presentation. The roles of mathematical exposition serve mathematical documents of research and of teaching alike, so they form a module of `scholia` rather than a part of `paideia`.

A role entry holds a colour name, an icon name and a label string, and names its package, which holds the label in its string table. A resource-type entry holds the same three properties. Each entry carries one icon for every form, and the icon can be overridden by key in a document.

Each registry owns its entries, and no entry reuses the colour name or the forms of an entry in another registry. Each registry also derives its names by its own pattern, so a role and a resource type of the same name, such as `method` or `exercise`, never produce the same name:

- a role entry names its colour `<package>-<role>`, such as `scholia-warning` and `paideia-exercise`, and its forms `<role>box`, `<role>mark`, `<role>tag` and `<role>badge`;
- a resource-type entry names its colour `<package>-resource-<type>`, such as `paideia-resource-knowledge` and `paideia-resource-exercise`, and the name `resource <type>` of its label string in the string table of `paideia`. The entry produces no command of its own: the form `resource tag` of `paideia` is drawn for every resource type by the single command `\paideiaresource{<type>}`, with the keys `number`, `title` and `arrow`. That form is declared by `paideia` with the key `box=false`, and each skin must keep a tag that fits its line in one box, and must let a longer tag break between the words of its title.

The resource types differ only by data, so all of them are served by one command with the type as argument, as required by the criteria. A look must define the value of each colour name read by its skins, as stated in the [palette gate](#palette-gate) for `scholia-classic`, and a document can redefine a name after loading the look to apply its own palette. A plain skin reads no colour.

A role entry may also name a counter. That counter is stepped by the block grammar at each instance of a form of the role, and its value fills the title slot `number`. That value is recorded by a command `\label` inside the instance. For one instance, that value can be replaced by the declared key `number`, and that instance leaves the counter unchanged. The counter of a role can be reset by a package with the standard command `\counterwithin*`. An instance numbered by key still opens a new unit, so the counters placed within the counter of its role are reset by the grammar. The roles `exercise` and `solution` of `paideia` name one counter, `paideia-exercise`, and one label string, so that the solutions of a sheet follow the numbering of its exercises. The counter does not take the name `exercise`, because that name is already taken by a counter of the package `xsim`. The role `approach` names the counter `paideia-approach`, placed within `paideia-exercise`. Thus the approaches restart at each exercise and each solution. That counter is also restarted by the items `question` and `subquestion`, as stated in the section [items](#items).

Amended on 2026-12-10: the package of a role entry, and the instance that gives its number by key. Amended on 2026-12-11: the label string and the form of a resource type; the counters reset by an instance numbered by key, and the counter of the approaches.

### Blocks

A block combines two axes:

- the *role* states what the block means, and selects its colour, icon and label;
- the *skin* selects how the block is drawn.

A positive or a negative variant of content is a role of its own, such as `improvement` or `failure`. Such a role can be declared by a document or a package with the declaration command. Content that is not final, such as a draft, a pending task, an open question or a hypothesis, is marked by the declared key `provisional`. This key must be rendered by every skin, for example with a dashed border.

A block appears in one of four forms: a *block* environment, a title-only *mark*, an inline *tag* and an inline *badge*. The badge draws the sign of the role: under a look, this sign is the icon of the role entry, drawn in its colour. In contrast, the command `\semeiabadge` takes an icon and a colour as arguments and carries no meaning. The four forms are named by the declaration command: by default, `<role>box` for the block form, `<role>mark` for the mark form, `<role>tag` for the tag form and `<role>badge` for the badge form. A declaration may give an explicit name instead. The roles of `paideia` keep the default names, such as `exercisebox` and `solutionbox`. Bare names such as `solution` would clash with the many classes and packages that define them, the class `beamer` and the package `xsim` among them. Kind, level, skin and colour are keys with defaults, never parts of a name. For example, an exercise is `\begin{exercisebox}[kind=guided, level=2]`, and `autonomous` is the default kind. A shorter name can be declared by a consumer in its own preamble with the same declaration command. Columns of exercises or of any other content are set by the environment `incolumns`, a column layout also declared by `paideia`. The layout takes the keys `columns` and `rule`. It is the form `columns` rather than a role: a role states what its content means, whereas the layout only arranges its content.

Each form takes its options as keys in one optional argument. Thus the four forms share one syntax: `\begin{tipbox}[title=…, provisional]`, `\tipmark[title=…]`, `\tiptag[title=…]` and `\tipbadge[…]`. The title argument of a current call, `[<title>]`, is turned by the rewrite script into `[title={<title>}]`. A mark stands in a paragraph of its own, as stated in the [skin interface](#skin-interface), whereas a tag stays in the line.

Each role of a package is declared with the command `\scholiaDeclareRole{<package>}{<role>}{<keys>}`. The command takes nine keys:

- `icon`, the icon name of the role, required;
- `label`, the name of the string that holds the label, by default the name of the role;
- `counter`, the name of an existing counter;
- `block name`, `mark name`, `tag name` and `badge name`, the names of the four forms in place of the default names;
- `keys`, further keys of the component of the role, with their defaults, such as `{kind=autonomous, level=}`;
- `prepare`, a command that prepares each instance of the role.

The command enters the role in the role registry with the colour name `<package>-<role>`. It also declares the role as a component of the setup command of the package. That component holds the defaults of two kinds of keys:

- the portable keys `color` and `icon`, whose defaults come from the role entry;
- the declared keys `provisional`, `number`, `block name`, `mark name`, `tag name` and `badge name`, and the keys declared by the key `keys`.

Thus a document can rename a form in its preamble, such as `\scholiasetup{tip/block name=astuce}`. A declaration raises an error when it gives an unknown key, when it omits the icon, or when the role is already declared.

At each instance of the role, the grammar first applies the keys of the instance and steps the counter. It then runs the command of the key `prepare` inside the group of the instance. Inside that command, the keys can be read with the command `\scholiaKeyValue`, and further fields of the record can be given with the command `\scholiaBlockFields{<fields>}`. These fields follow the fields of the grammar, so they replace the empty field `extras` or the icon of the role entry. Thus the key `kind` of an exercise is turned by `paideia` into the icon of the kind, and the key `level` into the form `exercise level` in the field `extras`. A role without the key `prepare` passes its fields unchanged.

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

The counter of the nested item is restarted by each item of the parent. A nested item cannot itself be a parent: the former numbering has two levels, and a third level would require a layout in each skin. The item `question` is declared by the package `paideia` on the counter `paideia-question`, placed within the counter `paideia-exercise`. The item `subquestion`, nested in `question` and lettered, is also declared by the package. The counter `paideia-approach` is restarted by each question and each subquestion. A consumer can declare its own items, such as the steps of a method, with the same command.

An item can be opened in a document as an environment, `\begin{question}[<keys>]`, or as a bare command, `\question[<keys>]`. The text of a bare item runs until the next item or the end of the paragraph. In the thoth corpus, the command `\question` is called bare 88 times. The keys of an instance are the portable keys and the key `statement`. The statement of a question is set apart before its answer by that key, which replaces the command `\qstatement`. Each item has one component in the setup of `paideia`, named after the item. Both the environment and the bare command can be renamed by the key `name` of that component.

The form `item` is an environment form with the fields `number`, `marker`, `parent marker`, `joined` and `statement`. The whole opening of the item is drawn by its skin: the marker, the hanging indentation and the statement. The layout belongs to the skin, because the indentation follows the width of the marker drawn by the look. The begin code of a bare call is run through the command `\scholiaSkinOpen`. After the begin code, that command restores the record of the enclosing instance. Otherwise a bare question inside an exercise would replace the record of the exercise, and `\end{exercisebox}` would find the record of an item.

The field `joined` is `true` for a nested item that directly follows the opening of its parent, and `false` for every other item. A joined item is set by both looks on the line of its parent, and every other nested item starts a paragraph. The value of the field is decided by the mechanism, because only the mechanism knows where the opening of the parent ended. Each opening ends with a penalty that takes no width and forbids a line break, and that mark is read by the mechanism when the next item opens. The mark would be hidden by a `\label` directly after an opening, so it is set again after that command by the kernel hook `label`.

The mechanism uses neither a list environment nor the package `enumitem`. A list environment opens with `\begin` and closes with `\end`, so it cannot serve the bare call. A list also sets its own spacing and indentation, and the classic look could reproduce the former numbering only after undoing both.

In the classic look, each marker is measured as it is drawn, in the font in force. Thus the continuation lines of an item hang under its first word. The fixed widths of the former numbering missed the text of a nested item. An item closed as an environment ends its paragraph. In both looks, the text below the title of an item starts under the title. The spaces between the opening of an item and its text are ignored by the mechanism, also around a `\label`.

Amended on 2026-12-15: the item mechanism, its form and the bare call. Amended on 2026-12-18: the layout of the classic items, the field `joined` and the text below a title.

### Grading

The points of a question, the grading scale of an exercise and the rubric of an assessment are printed by the module `paideia-grading`. The points and the tables are forms, so a look decides where the points stand and how it rules a table.

The form `points` is a command form with the field `points`. The commands `\gradeq` and `\gradesubq` are replaced by the command `\gradepoints{<points>}`. The points are given to that command as free text, such as `1,5 pt`, so that a document can write the unit and the decimal mark of its language. The form is declared by the package with the key `box=false`, so the points are placed by its skin on the line in progress. The plain and classic skins set them at the right margin, whereas another skin may set them in the margin of the page.

The form `table` is a display form with four fields:

- `table`, the name of the table, such as `scale` or `rubric`; a table whose name is unknown to a skin is drawn in the generic layout of that skin;
- `columns`, the kind of each column: `label`, `text`, `points`, `score` or `check`;
- `header`, the cells of the header row, empty for a table without a header;
- `rows`, the rows of the table.

Each row is written by a feature with the function `\paideia_table_row:nn {<kind>}{<cells>}`, with the kind `entry`, `group` or `total`. A group row holds one cell, and that cell spans the columns. The rows are read by a skin through the function `\paideia_table_map_rows:n`. That function applies the code of the skin to the kind and the cells of each row. The feature collects the rows before it calls the skin, and the skin builds the whole table at once. In an alignment, the commands `\hline` and `\rowcolor` must open a row, before any assignment. A document command sets its keys before it draws, so a skin cannot draw each row when the row is given by the document. A title, a header and a group row must not be followed by a page break. A skin must end such a row with the command `\\*`, and must draw the rule below it with the function `\paideia_table_unbroken_rule:`, because the command `\hline` of the package `longtable` would allow a page break inside the rule.

A long table is drawn by a skin with the function `\paideia_table_longtable:nn {<columns>}{<rows>}`. In one column, that function calls the environment `longtable`. In two-column text and in the environment `multicols`, `longtable` raises an error, because its output routine repeats the header in one column only. There, the function sets the table in a box and releases the rows into the column. The column then breaks between the rows as a page does, and the header stands once. Both tools live in the file `paideia/src/skins/paideia-tables.tex`, shared by the table skins.

The grade box is the environment `gradebox`, the block of the role `grade`. Inside it, one line of a grading scale is drawn by the command `\gradeitem{<label>}{<points>}`, and its total by the command `\gradetotal{<points>}`. Each line is a table `scale` of one row, so the lines of a scale need no environment of their own. The environment `graderubric` is replaced by the environment `rubric`, whose rows are each added by the command `\criterion{<label>}{<criteria>}{<points>}`. The rubric is a table `rubric` with the columns `label`, `text` and `score`, under a header of three strings. The environment can be renamed by the key `rubric/name` of the setup command `\paideiasetup`. The widths of the columns are set by the skin, so the rubric drops the positional widths of `graderubric`.

Every table is drawn by the plain skin in one layout. In the classic look, the grade box and the points are drawn by the skin `classic-grading`, and the tables by the skin `classic-tables`, which draws a scale as lines, and every other table as a bordered table with a tinted header. When a table sets columns, it spans the line, in any class and inside a box. The widths of the columns are computed by the skin from the length `\linewidth`. First, the padding of each column and the vertical rules are subtracted. Then each right-aligned column receives the width of its widest cell, as for the points of a rubric. The label column and the text columns share the remaining width in the former ratio of 0.22 to 0.85. On a narrow line, the label column of both skins widens to the longest word of its header, as far as the text columns keep the longest word of theirs. The former rubric took fixed fractions of the length `\textwidth`, so it overflowed a default article, a frame of the class `beamer` and any box. In both skins, a title or a group row longer than the line wraps, and a shorter one keeps its natural width. The layouts of the competency grid and of the resource index are described in the section [Competency grid and resource index](#competency-grid-and-resource-index).

In the bordered layout, a text cell starts as a minipage starts, so that a list opening the cell adds no space above its first line. Therefore, the criteria of each row start on the line of its label. Their last line is padded by the strut of the table, as the other cells are.

Amended on 2026-12-15: the forms `points` and `table`, the grade box, the scale and the rubric.

Amended on 2026-12-15: the first line of a text cell. The former rubric set that line one line below the label.

Amended on 2026-12-16: the widths of the columns of the classic tables.

### Competency grid and resource index

The competency grid of a chapter is printed by the module `paideia-competencies`. The resource index of a chapter is printed by the module `paideia-resources`. Each of these two tables is drawn on the table form.

The environment `summaryTable` is replaced by the environment `competencies`, and two row commands serve inside the new environment:

- a group row is added by `\competencygroup{<title>}`, which replaces the command `\summarySection`;
- an entry row is added by `\competency{<statement>}{<resources>}`, which replaces the command `\summaryCompetenceStar*`.

The grid is a table `competencies`. Its columns are `check`, `text` and `text`, and its header holds an empty cell and two strings. A check column draws an empty square for the reader to tick, so its cells hold no content. In the thoth corpus, the square is drawn in every row, so the grid always draws it. The unstarred command `\summaryCompetenceStar` and the command `\summarySetRowColor` are never called in the corpus, so the grid drops both. The environment can be renamed by the key `competencies/name` of the setup command `\paideiasetup`.

The grid has a module of its own, apart from `paideia-defaults`. The resource types of that module can be omitted by the load key `defaults=false`. A document that declares its own types can still use the grid.

The environment `indexTypeTable` is replaced by the environment `resourceindex`, and the command `\indexEntry` by the command `\resource{<number>}{<title>}`. The new environment takes the resource type as its argument, as the command `\paideiaresource` does, and an undeclared type raises the error of that command. The index is a table `index` with the columns `label` and `text` and no header row. Its title is the label string of the type, and its colour and its icon are those of the type. Each of the three can be replaced by the keys `title`, `color` and `icon`. The header row of the starred environment `indexTypeTable` is never drawn in the thoth corpus, so the index drops that row. The environment can be renamed by the key `resource index/name`.

Each row command exists inside its environment only, as the command `\criterion` exists inside the rubric.

The grid and the index are drawn by the skin `classic-tables` in the layouts of the environments `summaryTable` and `indexTypeTable`. The header row of the grid takes the colour of the table, or black when the table has none. The index opens on a banner. The banner holds the icon of the type in the icon badge of `semeia`, then the title in the colour of the type. Each number of the index stands in the frame of a tag. Each row is an environment `tabular` on a line of its own, so the index breaks across pages and columns. An environment `longtable` would raise an error in two columns. The last row stays with the row before it. In a cell of the grid, the label of the type is framed with the number by the command `\paideiaresource`, whereas the number alone was framed by the former command `\summaryRef`.

The columns of the grid are sized to the line by the skin `classic-tables`. The check column takes the width of the square, and the statement and the resources share the rest of the line as 5 to 4. The resources column is ragged right, so the tags of one cell break between tags rather than stretch the line. In the former grid, the square overflowed its column of `0.01\linewidth`, and the columns exceeded any line narrower than 400pt. The number and the title of the index share the line as 18 to 75. The former index took `0.18\linewidth` and `0.75\linewidth`, so it overflowed any line narrower than 343pt, such as a frame of the class `beamer`.

The title of a table is set by the plain skin in a row across the columns. A table with a title is an environment `longtable`, so the plain skin separates each index from the next by the space of a display.

Amended on 2026-12-15: the competency grid, its module and the resource index.

Amended on 2026-12-15: the widths of the columns of the grid and its ragged resources column.

### Disclosure

The answer of a worksheet, or a placeholder in its place, is printed by the module `paideia-disclosure`. The commands `\solutionBlank` and `\solutionDotsBlank` are replaced by the command `\answer[<keys>]{<answer>}`. The component `disclosure` of the setup command `\paideiasetup` declares four keys:

- `policy`, `blank` or `shown`: `blank` prints the placeholder, and `shown` prints the answer;
- `placeholder`, `line` or `dots`: a line to write on, or a row of ellipses;
- `count`, the number of ellipses, `3` by default;
- `name`, the name of the command, `answer` by default.

The length of the line is given by the portable key `width`. No length is admitted in a feature by the static gate, so the component declares no default for `width`. Each skin must draw a line of 3cm when the instance gives no width. An invalid value of `policy` or `placeholder` raises an error. A taken name raises an error too, and its message names the key `disclosure/name`.

The policy of an answer is the first value given in this order:

1. the key `policy` of the answer;
2. `shown`, when the macro `\ForceSolutions` is defined by the build before the end of the preamble;
3. the key `disclosure/policy` of `\paideiasetup`;
4. `blank`.

The solutions can be printed by a build through the macro `\ForceSolutions` without editing the document, so the macro overrides the default of the document. The macro is overridden in turn by the key of an answer. Thus the former command `\dotsBlank`, whose dots stay in every version, becomes an answer with `policy=blank`.

The form `disclosure placeholder` is a command form with the fields `placeholder` and `count`. The form is declared by the package with the key `box=false`, so its skin draws on the line in progress. In the classic look, the dotted line is drawn by the command `\dotuline` of the package `ulem` with leaders. Leaders align their dots on the enclosing box. Therefore, a box around the form would set the dots at other positions than the former blanks. The dotted underline and the ellipses are drawn by the skin `classic-disclosure`. That skin loads `ulem` with its option `normalem`, unless `ulem` was loaded by the document before.

Two values of the former blanks are dropped by the package. The policy `hidden` served only the clickable answers of the deleted option `interactive`. The blank line, an unmarked placeholder, has no known use.

Amended on 2026-12-15: the disclosure command, its policy and its placeholder.

### Sequences

A sequence orders named stages. Each link joins two of its stages, and each drawing marks one stage as current. Each sequence is declared by name in a document, and each stage, each link and each drawing names its sequence. An undeclared sequence or stage raises an error. Thus the course sequence and the outline of a deck never share their stages, and a document can draw more than one outline. A sequence is declared and drawn through four commands:

- a sequence is declared with `\scholiaDeclareSequence{<sequence>}{<keys>}`, which takes keys of the component `sequence`;
- a stage is declared with `\scholiaDeclareStage{<sequence>}{<stage>}{<keys>}`, which takes the keys `title`, `subtitle`, `color` and `engine/<engine>={…}`;
- a link between two stages is declared with `\scholiaDeclareLink{<sequence>}{<from>}{<to>}{<keys>}`, which takes engine groups as its only keys;
- the sequence is drawn with `\scholiasequence[<keys>]{<sequence>}`, which takes keys of the component `sequence`.

The defaults of a sequence are given by the keys of its declaration. These defaults take effect after the setup and before the keys of a drawing. A stage requires the key `title`. The number of each stage is given by the order of declaration. A second declaration of a stage replaces its keys and keeps its place. A stage name may be a number, such as `1`, so the rewrite keeps the indices of the current stages as names.

A sequence, a stage or a link can be declared by a document in the preamble or in the body, before the drawing. A session deck needs the body, because it inputs its list of sessions inside a frame. At each drawing, the package checks that both ends of each link exist.

The component `sequence` declares two keys. The key `form` takes the value `list` or `diagram` and selects the form `sequence list` or `sequence diagram`. Both forms are of kind `display`. The key `current` names the current stage. Within a drawing, the current stage has the state `current`, and every other stage has the state `other`. When `current` is empty, every stage has the state `neutral`.

The record of both forms holds the fields `sequence` and `current`. The stages and links of the sequence are read by a skin through five commands:

- a command is applied to each stage, in order, as `<command>{<stage>}`, with `\scholiaMapStages{<sequence>}{<command>}`;
- the property `title`, `subtitle`, `color`, `number` or `engine/<engine>` of a stage is read with `\scholiaStageProperty{<sequence>}{<stage>}{<property>}`, which expands to it;
- the state of a stage within the current drawing is read with `\scholiaStageState{<stage>}`, which expands to it;
- a command is applied to each link, in order, as `<command>{<link>}`, with `\scholiaMapLinks{<sequence>}{<command>}`;
- the property `from`, `to` or `engine/<engine>` of a link is read with `\scholiaLinkProperty{<sequence>}{<link>}{<property>}`, which expands to it.

The engine groups of stages and links are stored by the package itself, and the engine of each group is noted to the core. The core treats these engines as the engines of component groups. Each of them that has no registered skin is listed in the warning at the end of the document.

In the diagram skin of `scholia-classic`, the node of each stage is named after the stage, so the path of a link may name a stage node, such as `5.north`. The path between the ends of a link is given in the key `path` of its group `engine/tikz`, by default `--`. Every other key of that group styles the arrow. A stage without the key `color` takes the portable key `color` of the drawing, else black.

A course deck can declare its sessions as the stages of a sequence `course`. That sequence must be declared by the deck with the command `\scholiaDeclareSequence{course}{form=list}`. That declaration takes one line, and each session uses only a number and a title. Therefore, `paideia` ships no course module. The deck can input the sessions of its chapter inside a frame, and then draw the sequence with the command `\scholiasequence[current=<session>]{course}`.

Amended on 2026-12-11: the sequences, the path of a link and the colour of a stage.

Amended on 2026-12-15: a deck declares the course sequence without a module of `paideia`.

### Skin interface

A *form* is a type of rendered output, such as a block or an inline tag. Each form declares its own record of fields. Forms are declared by two packages:

- `scholia`: block, mark, tag, badge, sequence list and sequence diagram;
- `paideia`: resource tag, typed-page frame, typed-page banner, table, points, item and disclosure placeholder.

The table form of the package `paideia` draws the grading tables, the competency grid and the resource index. The fields of the table form and of the form `points` are defined in the section [Grading](#grading), and those of the form `disclosure placeholder` in the section [Disclosure](#disclosure). The column kind `check` is defined in the section [Competency grid and resource index](#competency-grid-and-resource-index).

Each package that declares a form must ship a plain skin for that form, written without a box engine, TikZ or icons. The plain skin of each form of a role prints the label of the role, so that the role remains legible without colour or icon. Its sign holds the label and the number in bold and the provisional string of the package `scholia` in italics, and its heading adds the title in parentheses, then the extras. The block opens its body with the heading, unless the key `title row` is `false`. The heading forms the first words of the first paragraph of the body, so a long heading breaks across lines. The mark prints the heading as its paragraph, with the vertical space of a block, and the tag prints it in brackets. The badge prints the sign alone, as a look draws the icon alone. The plain skins draw no box, so they ignore the keys `breakable` and `title align` and every engine group. These skins read the key `width` only as the length of a placeholder line. The plain skin of both sequence forms is a list. The plain skin of the resource tag prints the label of the type and the number in bold, then the title in parentheses, all in brackets. When the key `arrow` is `true`, the brackets are preceded by an arrow. The plain skin of the typed-page banner prints the label of the type in bold, the chapter on the next line, then the title, large and in bold. The plain skin of the typed-page frame draws no border around the pages. The plain skin of the exercise level prints one star per level. The plain skin of the column layout sets the columns of the package `multicol`, and draws the default rule of that package when the key `rule` is `true`. The plain skin of the item prints the number in bold with a full stop for every marker, and indents the continuation lines by 2em, or by 4em in a nested item. The plain skin of the points prints them in brackets at the right margin of the line. The plain skin of the disclosure placeholder underlines a blank as long as the key `width`, or 3cm without that key. For dots, that skin prints the ellipses. The plain skin of the table sets every table in one layout. That layout sets the title row, the header, the labels and a total in bold, and sets the label and text cells ragged right. The layout draws a rule under the header and above a total, a blank before the points of a score, and an empty square in a check cell. The word *plain* means without colour, frame or icon, and the plain colour and font themes of SlateFlow use the word in the same sense.

Each skin must be registered, by a package or a theme, with a name, the name of its engine and the forms implemented by the skin. A registered skin serves any instance that names it with the key `skin`. A *theme*, such as the theme `classic` of the package `scholia-classic`, also assigns skins: one skin to each form drawn by it, and optionally one skin to a role. The bridge of Diakosmos for a card only registers a skin, so it assigns no skin to a form or a role. The engine of a skin is activated by the registration of that skin, so that engine is no longer listed in the warning at the end of the document.

A skin may implement several forms. Each role can receive at most one skin from a theme. Therefore, when a role changes the look of several forms, its skin must implement each of these forms. Thus the skin `classic-attached` draws the block of the role `proof` with an attached title, and its mark as a dotted bar.

When a look varies one of its drawings for some roles, it must declare each variant as a skin of its own, named after its drawing, and its theme must assign that skin to the roles. Thus the theme `classic` assigns the skin `classic-outlined` to the role `summary` and the skin `classic-caption` to the role `example`. The code of a skin should not name a role, so that a role declared by a document can take any of these looks, through a theme or through the key `skin`. The one exception is the skin `classic-exercise`, whose code names the role `solution` to draw it on white. When the skin of a role does not implement a form, that form takes the skin of the form: the mark of the role `example` stays a title-bar mark.

A document that loads one theme uses it. A document that loads several themes must list them in the key `skins/theme` of the setup command `\scholiasetup`, in order of preference. Like the component `strings`, the component `skins` is reserved: no package may declare it, and the portable keys do not apply to it. Without that key, the core raises an error at `\begin{document}`, which names the key. The order is read once by the core, at `\begin{document}`, so a setup of the key in the body raises an error. The choice between two themes never depends on the load order.

The skin of each instance is resolved by the core in this order:

1. the key `skin` of the instance; a skin that does not implement the main form of the instance raises an error;
2. the default of the key `skin` set by a document for a role with the setup command `\scholiasetup`, when that skin implements the form; otherwise the form takes the next step, and the log names the skin and the form once;
3. the first theme, in the order of the key `skins/theme`, that assigns a skin to the instance's role or to its form; within that theme, the skin assigned to the role precedes the skin assigned to the form, and serves only when it implements the form;
4. the plain skin of the form.

An instance draws its *main form* first. A feature may then draw an *inner form* with the keys of the same instance, such as the form `exercise level` in the heading of an exercise, or the form `typed-page banner` inside the form `typed-page frame`. The drawing of the main form is chosen by the key `skin` of the instance. An inner form takes that skin only when the skin implements it. Otherwise, the form passes to step 3, and the log names the skin and the form once. A feature that gives the field `skin` in its call must name a skin of that form, so any other skin raises an error.

Each instance is resolved by the core before the skin is called. The resolved record is read by the skin through an accessor. The record of every form holds three kinds of fields:

- the fields of the core: `form`, `role`, `skin` and `engine`; the field `engine` holds the option group addressed to the skin's engine;
- the portable keys given on the instance, such as `color`, `width` and `breakable`;
- the declared fields of the form: they are given by the feature in its call to the skin, and a portable key, such as `title`, may also be overridden by a field of the call.

The four forms of a role declare four fields:

- `label`, the label of the role, read from the string table of its package;
- `number`, the declared key `number`, or else the value of the counter of the role;
- `extras`, a further title slot, empty for the roles of the package `scholia` and filled by the preparing command of a role, as with the level of an exercise;
- `provisional`, the declared key `provisional`.

The colour name and the icon name of the role reach the record through the portable keys `color` and `icon`, whose defaults are taken from the role entry by the component of the role. The title slot `title` is the portable key of that name.

The position and the order of the title slots are decided by the skin. A block skin supplies begin code and end code, and the body is typeset between them by TeX. The body is never passed to the skin as a macro argument, so verbatim content remains valid inside a block. A tag or badge skin supplies one code, set by the core in a horizontal box. A command form declared with `box=false` runs its code in a group on the line in progress, without the box. Then its skin places the output on the line and boxes each part that must not break, as the skins of the points do at the right margin. A mark skin also supplies one code. The mark stands in a paragraph of its own, because the core ends the paragraph in progress, runs the code, and ends the paragraph of the mark.

The data used only by the drawing of a skin are read by that skin from the option group addressed to its engine. Thus the position of each stage and the path of each link are read by the diagram skin of the package `scholia-classic` from the group `engine/tikz` of the stage or the link, and that group is ignored by the plain list skin.

Forms, skins and themes are declared and used through ten commands of the core, called by packages, themes and features:

- `\scholiaDeclareForm{<form>}{kind=<kind>, fields={…}, plain=<skin>}` declares a form with its kind, its fields and its plain skin; the kind is `environment`, as for the block, `display`, as for the mark, or `command`, as for the tag and the badge; the code of a command form runs on the line in progress, without a box, when the form is declared with the key `box=false`;
- `\scholiaDeclareSkin{<skin>}{<engine>}` registers a skin with its engine; a skin without an engine gives an empty engine name;
- `\scholiaDeclareSkinForm{<skin>}{<form>}{…}` gives the code of a skin for one form: the parts `begin` and `end` for an environment form, and the part `code` for a command or display form;
- `\scholiaDeclareTheme{<theme>}{form/<form>=<skin>, role/<role>=<skin>, …}` declares a theme with its assignments;
- `\scholiaExtendTheme{<theme>}{form/<form>=<skin>, role/<role>=<skin>, …}` assigns further skins to forms and roles in a declared theme, so that a look can add the skins of the forms of another package once that package has loaded;
- `\scholiaSkinBegin{<form>}{<fields>}` and `\scholiaSkinEnd{<form>}` open and close an instance of an environment form;
- `\scholiaSkinOpen{<form>}{<fields>}` opens an instance of an environment form without a matching end, and restores the record of the enclosing instance after the begin code;
- `\scholiaSkinUse{<form>}{<fields>}` draws an instance of a command or display form;
- `\scholiaField{<field>}` reads a field of the current record; a declared field absent from the call reads as empty.

Four facts are checked by the core at `\begin{document}`, and each one that fails raises an error:

1. the plain skin of each form implements the form;
2. each implementation of an environment form gives `begin` and `end`, and each implementation of a command or display form gives `code`;
3. each theme assigns to a form a registered skin of that form, and to a role a registered skin;
4. the key `skins/theme` names declared themes.

Amended on 2026-12-10: the commands of the skin interface, the fields of the record, the key `skins/theme` and the role skin that does not implement the form.

Amended on 2026-12-10: the kind `display` of the mark form, the four fields of the forms of a role, the heading of the plain skins, and the badge form.

Amended on 2026-12-18: the default skin of a role that does not implement the form, the key `skins/theme` in the body, and the inner forms of an instance.

Amended on 2026-12-10: the requirement of the package `scholia-classic`, the skins that implement several forms, and the variant looks of a drawing.

Amended on 2026-12-11: the command that extends a theme, and the form `resource tag` with its plain skin. Amended on 2026-12-11: the heading of the plain block, which breaks across lines.

Amended on 2026-12-15: the form `item` and its plain skin, and the command `\scholiaSkinOpen`.

Amended on 2026-12-15: the key `box` of a command form, and the forms `points` and `table` with their plain skins.

Amended on 2026-12-30: the number of commands of the skin interface, the name of the theme `classic`, and the role named by the skin `classic-exercise`.

### Keys

The defaults of each package are set by one setup command: `\semeiasetup`, `\scholiasetup`, `\paideiasetup` and `\scholiaclassicsetup`. These defaults are grouped under one subtree per component, `<component>/<key>`. An instance option uses the same key name as its default. The keys given on an instance are of three kinds:

- the keys of the component: the portable keys and the keys declared by its package;
- `engine/<engine>={…}` groups, read only by a skin of that engine;
- any other key, rejected by the core with an error.

The portable keys are fixed by the core. These keys are accepted by every component drawn by a form, and are mapped by every skin onto its engine:

- `skin`, `color`, `icon`, `title` and `width`, with any value;
- `title align`, with the value `left`, `center` or `right`;
- `title row` and `breakable`, with the value `true` or `false`, and `true` when the key has no value.

Each further key of a component is declared by a package together with its default. A declared key may serve the skins as well: the declared keys `provisional` and `number` of the block are read by every block skin. A declared key whose default is `true` or `false` is boolean: it takes the value `true` or `false`, and `true` when the key has no value.

The setup commands and the keys of the packages are declared, applied and read through eight commands of the core, called by the packages:

- `\scholiaDeclareSetup{<command>}{<package>}` declares the setup command of a package, and the setup command `\scholiasetup` is declared with it by the core;
- `\scholiaDeclareComponent{<package>}{<component>}{<key>=<default>, …}` declares a component and its keys. A component of settings, which is drawn by no form, is declared by the starred command `\scholiaDeclareComponent*`. An example is the sizes of a sequence in the package `scholia-classic`. Such a component takes its declared keys only, so a portable key or an engine group raises an error;
- `\scholiaDeclareName{<package>}{<component>/<key>}{<kind>}{<construct>}{<code>}` declares that a key holds the name of an environment or of a command, and gives the code that defines the name;
- `\scholiaSetKeys{<package>}{<component>}{<keys>}` applies the keys of one instance;
- `\scholiaKeyValue{<key>}` and `\scholiaEngineGroup{<engine>}` read the keys of the current instance;
- `\scholiaSetupValue{<package>}{<component>}{<key>}` reads the default in force of a key. The command expands, and can be called by a skin inside the instance of another component, for example to read the key `color/darken` of the package `scholia-classic`;
- `\scholiaNoteEngineGroup{<engine>}` notes the engine of a group stored by a package outside a component, such as the group of a stage.

The keys of the setup command `\semeiasetup` are defined by the package `semeia` itself, because that package loads without Scholia.

The group of an engine joins two sources. A setup replaces the setup group of that engine, and the group of an instance follows the setup group.

Each group addressed to an engine without an active skin is ignored by the core. At the end of the document, these engines are listed in one warning, together with each engine noted by the command `\scholiaNoteEngineGroup` that has no active skin.

The core is written in expl3 and defines its keys with the key interface of the LaTeX kernel, so it requires no package. Amended on 2026-12-09.

Amended on 2026-12-10: the key scheme of the core, and the boolean declared keys. Amended on 2026-12-11: the name of the setup command of the package `scholia-classic`, and the command that notes the engine of a group stored outside a component. Amended on 2026-12-18: the components of settings.

### Names

The public names follow one convention, so that each name states its object:

- a declaration command takes the name `\<package>Declare<Object>`, such as `\semeiaDeclareIcon`, `\scholiaDeclareRole`, `\scholiaDeclareAdapter`, `\paideiaDeclareResourceType` and `\paideiaDeclareItem`;
- a command that draws a declared object from its name carries the package prefix, such as `\semeiaicon`, `\scholiasequence` and `\paideiaresource`;
- a command that reads declared objects for a package carries the package prefix and capitalized words naming the object read or the action, such as `\scholiaEntryProperty` and `\scholiaMapEntries`;
- a command that tests whether an object is declared takes the name `\<package>If<Object>TF`, such as `\scholiaIfEntryTF`, where `TF` names its true and false branches as in the command `\IfBlankTF` of the kernel;
- every command of the package `semeia` carries the package prefix, such as `\semeiaarrow` and `\semeiahalo`, because these common words are also defined by graphics packages, such as the command `\arrow` of the package `tikz-cd`;
- a name used in the body of a document states its object without a prefix, such as `exercise`, `solution`, `typedpage` and `\answer`;
- a key consists of lowercase words separated by spaces, such as `title align` and `stage width`;
- a skin takes the name `<look>-<drawing>`, such as `classic-titlebar`, because the skins of every look share one registry, and the plain skins of a package take the name `<package>-plain`;
- a theme takes the name of its look, such as `classic`.

Amended on 2026-12-10: the names of the commands that read and test declared objects.

Amended on 2026-12-10: the names of skins and themes.

The convention names new interfaces and rewrite targets but renames no persisting interface.

One name denotes one concept, and one concept takes one name.

^one-name

This rule was applied to five names by the task `naming`:

- The resource type `notion` holds theoretical contents, in contrast with practical methods, so it becomes `knowledge`.
- The resource type `autocheck` becomes `selfcheck`, the name of its English label. A self-check receives no grade, whereas a resource of the type `assessment` receives one.
- The resource type `diagnostic` holds the sheet that diagnoses the errors of one student after an assessment, so its labels become "Student Diagnostic" and "Diagnostic individuel".
- The block that follows an exercise and the resource type of the pages of solutions hold the same content at two scales. Both take the name `solution`, as the role and the resource type `exercise` share theirs.
- A step is an action of a procedure, such as an item of a method. An element of a sequence is a *stage*, a position in a progression.

Amended on 2026-12-11: the names settled by the task `naming`.

The body names of the declarations of each package are defined by the core at the end of the preamble, after a check of each name. Such a name is declared by a package with the command `\scholiaDeclareName`, with the key that holds the name and the construct that takes it. A taken name raises an error, which names the construct and its renaming key, such as `exercise/block name`, `columns/name`, `typedpage/name` or `points/name`. An empty name raises an error, which names the key. A renaming key belongs to the preamble, so a setup of that key in the body raises an error. The key of one instance raises an error too, because a name holds for the whole document. The name of the command `\paideiaresource` has no key, because it carries the prefix of the package. The check runs after every package has loaded, so it detects a clash in either load order. Two clashes occur with current packages:

- the environment `solutionbox` of the class `exam`, under which the key `solution/block name` is set to `paideiasolutionbox` by the adapter `paideia-exam`;
- the command `\answer` of several exam-sheet packages, with which the key `disclosure/name` must be set by a document.

The names are defined by the core in the hook `begindocument/before`, under the label `scholia-core`, in the order of their declarations. A body can be changed by a consumer through the hooks `env/<name>/begin` and `env/<name>/end` of the kernel, or redefined in the argument of the command `\AtBeginDocument`. The command `\renewenvironment` applied to a body name in the preamble fails with an error, because the name does not exist yet. Amended on 2026-12-10: the ways in which a consumer changes a body. Amended on 2026-12-18: the command that declares a name, and the errors of a renaming key in the body, on one instance and without a value.

### Strings and language

The string tables of each package are owned by that package, and their lookup is owned by the core. A table holds the strings of one package in one language. The language is named by a code, such as `en` or `fr`. The tables are served by five commands of the core:

- `\scholiaDeclareStrings{<package>}{<code>}{<string>=<text>, …}` declares strings of a table, and a later declaration of a string replaces it;
- `\scholiaDeclareStringFiles{<package>}{<prefix>}` gives the core the prefix of the table files of a package, so the core knows no file name of a package;
- `\scholiaDeclareLanguage{<code>}{<names>}` maps language names to a code;
- `\scholiaString{<package>}{<string>}` reads a string, and raises an error before `\begin{document}`;
- `\scholiaIfStringTF{<package>}{<string>}` tests whether a text is found by the command `\scholiaString`.

The commands are completed by two keys under the reserved component `strings`. A string of a package is overridden in every language by the key `strings/<string>` of the setup command of that package. The language is set explicitly by the key `strings/language` of the setup command `\scholiasetup`. After `\begin{document}`, that key raises an error. The portable keys do not apply to the component `strings`.

The strings are selected by the core in four steps:

1. When a package gives its prefix, the English file `<prefix>-en.tex` is input by the core. English serves as the fallback, and its strings form the keys `strings/<string>` accepted by the setup command of the package.
2. At `\begin{document}`, the language is taken by the core from the key `strings/language`, or else from the macro `\languagename`. The macro `\languagename` is defined by both packages babel and polyglossia, and the core runs after both, so a language selected in the preamble after loading still applies.
3. The language name is mapped to a code by the alias list. A name with a region, such as `french-ca`, maps by the part before its hyphen. A name without a code selects English, with one information message.
4. For each package, the file of the selected code is input by the core, unless that table is already declared. This file is read with the standard catcodes of a document, so a character made active by the package babel, such as `?` in French, stays a character. A string missing from the table falls back to English, and the missing strings are listed in one information message.

At `\begin{document}`, each role without an English label is rejected with an error by the module `scholia-blocks`, and each resource type without one by the module `paideia-resources`. The declaration to write is given in each message.

A language can be added by a document with the command `\scholiaDeclareLanguage` and a table, in a file or in its preamble.

Amended on 2026-12-10: the tables and their files, the aliases, and the keys under `strings`.

Amended on 2026-12-18: the test of a string, the checks of the role labels and of the type labels, and the language key in the body.

### Icons

A registered icon name is the interface. The names of the icon set are declared by the module `semeia-icons`, and a name can be registered or overridden by the command `\semeiaDeclareIcon`. The icon of a registered name is drawn by the command `\semeiaicon`. A file name raises an error that names the command `\semeiaDeclareIcon`. A role entry or a resource-type entry holds an icon name. The icon is drawn by a skin of a look with the command `\semeiaicon`, and a plain skin draws no icon. An icon takes the colour in force, unless the look gives it a colour of its own. Thus an icon is drawn by the banner skin of the package `scholia-classic` in the colour `scholia-classic-icon-<icon>` when that colour is defined by the palette of the look. For the star, that colour is defined by the palette, in gold. The command `\scholiaicon` is rewritten as the command `\semeiaicon` by the rewrite script, and each file name of the registered set as its icon name.

### Adapters

The adapter registry is held by the core. Each adapter module is declared by its package with the command `\scholiaDeclareAdapter{<class>}{<module>}`. Each module declared for the loaded class is loaded by the core at the end of the package. A fallback module is declared with the class value `*`. The fallback modules of a package are loaded by the core only when that package declares no module for the loaded class. Thus the adapter `paideia-article` is declared by the package `paideia` for the class `article` and for the class value `*`. Therefore, other paged classes, such as `report` and `scrartcl`, receive the article behaviour. The adapter `paideia-exam` is also declared by the package `paideia`, for the class `exam`. That class loads the class `article`, so both adapters are loaded by the core. No file of the package `scholia` names a file of the package `paideia`. Amended on 2026-12-09: the class value `*`.

An adapter acts through a hook run by the feature where the behaviour of the class enters. Thus the hook `paideia/typedpage` is run by the module `paideia-pages` at the start of each typed page, once that module has set the state of the page. The page style is set in that hook by the adapter `paideia-article`. The state of the page is read at shipout by the header and the footer. By then a block on the page may have rebound the keys of the instance, so that state is kept by the feature in variables of its own until the page ends.

The page style is written by the adapter with the interface of the kernel, without the package `fancyhdr`. That package stops under a class that defines the command `\lhead`, such as the class `exam`, and its command `\fancyhead` is forbidden by the class `elpres`. The package also replaces the section marks of the document. As the fallback of every paged class, the adapter must not depend on commands that may already be defined by a class.

An adapter may also give a name of the package another default value, when that name is defined by the class. Thus the block of the role `solution` is named `paideiasolutionbox` by the adapter `paideia-exam`. The key of that name is set by the adapter before the setup of the document, so this default is replaced by a name set by the document.

Amended on 2026-12-11: the hook through which an adapter acts. Amended on 2026-12-18: the page style without the package `fancyhdr`, and the adapter `paideia-exam`.

## Load-time options

Each former load-time option of the file `scholia.sty` becomes a key or disappears:

| Former option | Replacement |
| --- | --- |
| `english`, `french` | automatic detection; it can be overridden by the key `strings/language` of the setup command `\scholiasetup` |
| `solutions` | the document-level default of the disclosure policy, the key `disclosure/policy` of the setup command `\paideiasetup`; it is still set to `shown` by a macro `\ForceSolutions` defined before the end of the preamble, because solutions are selected by builds through that macro |
| `interactive` | deleted; the disclosure command of the package `paideia` takes a key `policy`: `blank` or `shown` |
| `noicons` | deleted; it is used by no maintained document, and the plain skins draw no icon |
| `beamer` | deleted; the adapters declared for the loaded class are loaded from the adapter registry |
| `minimal` | deleted; a document should load only the modules used in it |
| `draft` | deleted |

^flag-map

Amended on 2026-12-30: the key `strings/language`, formerly named `language` in the table.

## Public boundary

The public entry points are the loading lines `\usepackage{semeia-icons}`, `\usepackage{semeia-shapes}`, `\usepackage{scholia}`, `\usepackage{scholia-math}`, `\usepackage{scholia-sequence}`, `\usepackage{scholia-classic}` and `\usepackage{paideia}`. No umbrella package remains. Maintained documents must migrate in the same change set as the release that introduces the packages. A document that stays at an earlier release keeps its behavior there.

An interface persists only for one of three reasons:

- the name is used in maintained documents, and no mechanical rewrite can migrate those documents;
- the behavior is wired into a consumer's build;
- the behavior is required by another interface that persists.

^persistence-rule

Every interface without such a reason must be deleted by the split, including commands with no known use, unread strings, icons with no registered name and duplicate definitions. Internal module paths remain private.

The supported classes are `article`, `beamer` and `exam`. The classes `article` and `beamer` have regression fixtures, and the class `exam`, for which the adapter `paideia-exam` is declared by the package `paideia`, has the document cases of the group `exam` of that package and of the group `classic-exam` of the package `scholia-classic`. Fallback code for other paged classes does not add those classes to the supported set.

Amended on 2026-12-24: the class `exam` among the supported classes.

Until the task `repository-split`, the repository holds the four packages as four l3build modules, so that a change to a shared interface lands in one commit. That task will move the packages `semeia`, `scholia-classic` and `paideia`, each with its history, to their repositories. SlateFlow moves to a repository of its own, without a bridge to the package `scholia`. No package of this repository requires Diakosmos, SlateFlow or a private build tool.

## Acceptance gates

Before source moves, every exported command and load-time option must be assigned to an owner or to deletion in the [public-surface inventory](public-surface-inventory.md). Afterward, every slice must pass four gates.

### Contract gate

Each feature must be rendered by a minimal test skin that imports no value from a look. Each adapter that imports a skin module is rejected by the [static gate](#static-gate).

When a package declares no form, as the package `semeia` does, it has no skin to test. Such a package passes the gate when four facts hold:

- a test document loads the package and draws each feature without loading Scholia;
- no file of the package names Scholia, Diakosmos or SlateFlow;
- no file of the package defines a colour, so each icon and shape takes the colour in force unless a key sets one;
- the package loads only packages used by its features: `graphicx`, `xcolor`, `pgfkeys` and `tikz` for the package `semeia`.

Amended on 2026-12-10: the gate for a package without forms, and the static rule that rejects an adapter that imports a skin module.

### Static gate

Each production file is assigned to a target unit with one layer by the target record `tests/targets.yaml` of its package. The production files of a package are the `.sty` and `.tex` files of its folder `src/`. The checker discards text after an unescaped `%`, then scans the remaining token stream. The scan includes every macro body. The scan also includes the right side of the primitive `\let`, so a local wrapper does not hide a forbidden token.

Core and feature files must not contain the following detectable syntax. Each row names one class, and lists every member rejected by the checker, including the expl3 forms:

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

A package name is resolved by the checker to the file `<name>.sty`, and an input name without extension to the file `<name>.tex`. Then that file name is compared with the file names of the targets of the skins layer, because TeX finds an installed file by its name alone. These targets are read by the checker from the target record of the package and from the records of its requirements. A package entry or a feature may load the plain skins of its package, so a skin import is rejected in adapter files only.

These scans are bypassed in three cases only. Tests and examples lie outside the production-file inventory. The skin interface may name record fields, and the key scheme may declare portable key names such as `breakable`, but neither may contain other rejected syntax. Finally, the adapter registry of the core may use the class calls only to load the declared adapters.

Code that builds a control-sequence name at runtime requires an explicit allowlist entry. The entry must name a declared core or feature interface. A name is built from text by three kinds of commands:

- the primitives `\csname` and `\ifcsname`, and the kernel commands `\@namedef`, `\@nameuse`, `\@ifundefined`, `\UseName` and `\ExpandArgs`;
- each command of the package `etoolbox` that takes a command name as text, such as `\csdef`, `\csappto`, `\csnumdef`, `\ifcsdef` and `\listcsadd`;
- each expl3 function with an argument of type `c` or `v`, such as `\use:c`, and `\cs:w`.

Outside an allowlisted interface, each of these commands fails the check in core and feature files. For each table row and bypass case, a test must plant matching source and confirm the expected result.

This gate is run by the command `support/static-boundary check --package <name>` in the check of each package. Each requirement of the package is named by the option `--requires` of the command. The layers are read by the gate from the target record of the package, and each production file not assigned by this record is rejected. The allowances of a target are held by its mapping `static-gate`. The key names of a core target are admitted by the key `declares-key-names` of that mapping, the class tests of a core target by its key `adapter-registry`, and the interfaces that build control-sequence names by its list `name-builders`.

Amended on 2026-12-10: the table of adapter files, and the commands that build a name from text.

Amended on 2026-12-24: the target record of each package, in place of the table of target units and of the gate record `tests/static-boundary/gate.yaml`.

### Palette gate

The colours of the package `scholia-classic` have one source, the records of the folder `scholia-classic/palette/`. These records are compiled by the palette compiler Chromata into LaTeX layers, as listed in the manifest `scholia-classic/chromata.yml`. The layers are committed, so a document can load them without Chromata. The colours are divided among the records by their readers:

| Record | Content | Names in LaTeX |
| --- | --- | --- |
| `hues.palette.yml` | every colour value, named after its hue | `scholia-classic-hue-<hue>`, private to the look |
| `scholia.palette.yml` | the hue of each role of the package `scholia` and of its module `scholia-math` | `scholia-<role>` |
| `paideia.palette.yml` | the hue of each role of the package `paideia` | `paideia-<role>` |
| `resources.palette.yml` | the hue of each resource type of the module `paideia-defaults` | `paideia-resource-<type>` |
| `marks.palette.yml` | the hue of each colour read by a skin under a name of its own | `scholia-classic-<name>` |

A record holds the names of one prefix, because Chromata writes one layer per record with one prefix. The tints of a skin must be mixed by the skin itself. A layer that held a tint would copy it when the look loads, so the tint would ignore a colour redefined by the document.

This gate is run by the command `scholia-classic/scripts/palette check`, and the layers must be refreshed by the command `scholia-classic/scripts/palette write` after an edit of a record. Three states are rejected by the gate. The last two concern the colours darkened by the share recommended by the manual for the key `color/darken`:

- a layer that differs from its record;
- an icon of a role whose contrast on its badge is below 3, the minimum of WCAG 2.1 for a graphic that carries information (criterion 1.4.11);
- a text in the colour of a role, in that of a resource type or in a grey of the skins, whose contrast on its ground is below 4.5, the minimum of WCAG 2.1 for a text (criterion 1.4.3).

By default, the texts and the icons of a role are drawn by the look in the original colour of the role, and some of these colours are below both minimums. The percentage of black to mix with them, 0 by default, is given by the key `color/darken` of the setup command `\scholiaclassicsetup`. The mixture is computed by the command `\__scholia_classic_darken:n` of the file `scholia-classic-colors.tex`. That command is applied by the skins to the titles with their icons, the caption of an example, the label of a typed page, the points of a question, the icon of a badge, and the grey texts, which are the chapter of a typed page and the stages of a sequence other than the current one. One text departs from the original colour by default: the title of a mark in the skin `classic-run-in` always holds at least 40% black, so that title is changed by the key only above 40. The title of the competency grid is left unchanged by that key, because its colour is given by the document alone and shared by the header row.

Chromata mixes a colour with white only, so no record can hold a mixture with black. Therefore, the gate reads the recommended share in the manual of the package `scholia-classic`, the fill of the badges in the file `scholia-classic-colors.tex`, and the colour and the ground of each title and of each grey text in the skins. The mixtures are computed by the gate for each role of the packages `scholia` and `paideia`, and for each resource type. Then each pair is measured by the command `chromata-check`. The measure excludes the colour given by a document or a key.

The gate fails when Chromata is absent, as the other gates do for their tools.

Amended on 2026-12-30: the title of a mark in the skin `classic-run-in`.

### Behavior and visual gate

The examples must compile through the public entry points. Article and Beamer fixtures must pass with the look `scholia-classic`, and with the plain skins alone. The current rendering of each role and form must be reproduced by that look, so a slice that moves a role must show no visual change. A change that alters the rendering on purpose must be a separate reviewed change.

Visual baseline files live below `<package>/tests/visual-baselines/<family>/<adapter>/`. Their capture, comparison and upgrade workflow is defined in the [visual-baseline protocol](visual-baselines.md). These fields are recorded by each family in the file `baseline.yaml`:

| Field | Recorded value |
| --- | --- |
| `fixture` | source fixture path |
| `toolchain` | exact external build and comparison environment |
| `dpi` | 144 dots per inch |
| `images` | selected pages, image paths, hashes and visual target identifiers |

Before a feature moves, maintainers must build its declared fixtures and commit the selected page images. After the move, those fixtures must be built with the same toolchain releases and external TeX inputs. The one exception, stated in the [visual-baseline protocol](visual-baselines.md), is the external inputs of a rewritten fixture. Both images are decoded by the comparator, which counts the pixels with unequal channel values. The boundary gate admits zero unequal pixels. A failed comparison is reported with its unequal-pixel count and a diff image under `build/visual-baselines/`, and a passed comparison with the hashes of both images.

Every target unit is classified as visual or assigned to a nonvisual gate by the coverage registry. A visual target must occur in at least one image record. Each image names the targets exercised by its selected page.

Every committed page must be inspected by reviewers for its pedagogical role and visual layout. A non-zero comparison fails the boundary slice. When authors intentionally alter a rendered page, they must submit a separate reviewed change. That change must update the images and the file `baseline.yaml`.

Amended on 2026-12-30: the report of a comparison, which gives the hashes of both images only when the comparison passes.

### Delivery gate

Each package is a standalone l3build module with its own value of the variable `ctanpkg` and its own build file in its folder. Each target of the build file at the repository root is run in the four packages. Before its checks, each package installs its required packages into its check tree, and its fixtures, cases and baselines compile against that tree alone. The skins for the forms of the package `paideia` are checked in the package `scholia-classic`, with `paideia` installed as a test dependency, so `paideia` never depends on `scholia-classic`. A release must run the command `l3build ctan` in each package. The version of each package is held by its build file, and that version is written with the tag date into every module of the package by the command `l3build tag`. Each command `\RequirePackage` for a module of another package is followed by a date test. The minimum date of that package is written into the test by the command `l3build tag`, from the table `requirements` of the build file. With an older required package, the test stops the document with an error that names that package and its minimum date. The modules of the package `scholia` install as one CTAN package, into one folder. The strings of each package are found in its own installed folder, and the icons of the package `semeia` in the installed folder of `semeia`. The dependencies of each module are loaded by bare package name, so that package hooks such as `package/scholia-core/after` match. The manual of each package is typeset from the folder `docs/manual/` of that package with the preamble `support/manual.tex`, and the PDF of the manual is shipped in the archive of the package. The examples of the manuals of the packages `scholia` and `paideia` are printed in the manual of the package `scholia-classic`, drawn by its skins. The image of the worksheet that opens the manual of `paideia` is compared with its reference page by the check of `scholia-classic`. The complete examples of the manuals are also compiled by the build file at the root against the four installed packages, as written and with the look `scholia-classic`, and the manifest of each package is regenerated by the command `l3build manifest`.

^delivery-gate

Amended on 2026-12-24: the module of each package, its version and its date tests, its manual, and the task that moves three packages to repositories of their own.

## Consequences

The source moves in five slices:

1. the primitives of the package `semeia`, because the skins of the package `scholia-classic` draw icons, badges and arrows with them;
2. the core, the block grammar, the plain skins, the module `scholia-math` and the block skins of the package `scholia-classic`, with the callout roles as the first instances, because they exercise roles, icons and box geometry together;
3. the sequence module with its plain list skin, and the sequence skins of the package `scholia-classic`;
4. the features of the package `paideia` and its module `paideia-defaults`, with their plain skins and the skins of the package `scholia-classic` for their forms;
5. the transfer of the headline modes and the deck look to the repository of SlateFlow, and their deletion from this repository.

In each slice, each replaced interface that has no reason to persist must be deleted. In return for the up-front design of the grammar, a new role costs one declaration. A new theme can restyle every block through one to three skins.
