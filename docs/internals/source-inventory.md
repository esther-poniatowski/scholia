# Source inventory

This inventory assigns each production file of the repository to its target units, or to deletion. The repository holds 30 TeX files, 77 icons in PDF format and 67 icon sources in SVG format. The [source boundary](source-boundary.md) fixes the owners, the packages, the modules and the layers. The [public-surface inventory](public-surface-inventory.md) assigns each exported name.

The manual, the regression fixtures, the scripts and `build.lua` are not production files. Task `package-split` replaces `build.lua` with one build file per package.

## TeX source

Each row names the current file, its current contents and the destination of each part. A target in code font is a target unit of the next section. Three other destinations occur: an owner outside the repository, an owner in another package, and deletion.

In the coverage column, a fixture *exercises* a file when it calls an interface of the file. A fixture only *loads* a file when the file is compiled without any call.

| Current file | Current content | Targets | Task | Current coverage | Action |
| --- | --- | --- | --- | --- | --- |
| `scholia.sty` | entry point; load-time options (`:45-68`); base-path probe and `\input@path` edit (`:94-115`); class detection (`:123`); package imports (`:136-208`); saved Beamer `enumerate` (`:190-198`); string-file choice (`:215-221`); module loading by path (`:224-275`) | `scholia-entry`; `core-registry` (adapter registry); `core-strings`; `paideia-entry` (loading of teaching modules); deleted: options, path probe, `enumitem` and saved `enumerate` | `core`; `slice-blocks`; `slice-paideia`; `deletions` | exercised by all eight fixtures and the installed-use smoke test | reduce to an entry that loads `scholia-core`, `scholia-blocks` and `scholia-fallback` by module name; move each import to the unit that uses it; delete the options as the [flag map](source-boundary.md#^flag-map) states |
| `base/scholia-article.sty` | page geometry (`:14-17`); section formats and numbering (`:24-53`); page-style start (`:67-68`) | section formats, page geometry and section numbering: consumer preamble; page-style start: `paideia-article` | `slice-paideia`; `deletions` | loaded by the four article fixtures | delete from `scholia`; task `repair-typedpage-style` installs the page style only inside typed pages |
| `base/scholia-beamer.sty` | Beamer theme, fonts, colours and templates (`:19-40`); loading of the headline and helper modules (`:48-49`) | theme, fonts, colours and templates: the plain colour theme and the plain font theme of SlateFlow, in its repository; module loading: deleted | `slateflow-transfer` | loaded by the four Beamer fixtures | move the deck look to the repository of SlateFlow, then delete the file |
| `base/scholia-boxes.sty` | inline frame style and `\inlineframebox` (`:35-64`); `\annotationBox` (`:76-80`) | inline frame: `skin-tag`; `\annotationBox`: deleted | `slice-blocks`; `deletions` | exercised through `\summaryRef` by `test-typedpages.tex` and `test-noicons.tex` | move the drawing into the tag skin of `scholia-classic` |
| `base/scholia-code.sty` | code colours (`:14-21`, `:99`); listing styles and environments (`:29-101`); `\code` (`:113`) | consumer preamble | `deletions` | loaded by every fixture; no interface exercised | delete; this deletion also removes the `listings` dependency |
| `base/scholia-colors.sty` | resource-type colours (`:21-31`); block-role colours (`:34-44`); highlight, summary, idea and hide colours (`:47-60`) | role and resource-type colours: `classic-palette`; highlight and hide colours: deleted | `slice-blocks`; `slice-paideia`; `deletions` | exercised by every rendered role; cards visual baseline | move the values into `scholia-classic`; derive the public names from the entries of each registry |
| `base/scholia-factories.sty` | blank tests (`:32-42`); label factory (`:58-64`); `box icon` key and its resolver (`:95-109`); callout factory (`:111-126`); unused hint factory (`:141-147`) | blank tests: `core-registry`; factories: `blocks-grammar`; `box icon`: `core-keys`; hint factory: deleted | `core`; `slice-blocks` | callout factory exercised by `test-interactive.tex`, `test-interactive-beamer.tex` and `test-noicons.tex`; label factory not exercised | replace both factories with the declaration command |
| `base/scholia-graphics.sty` | icon search path (`:22-29`); icon constants (`:37-42`); `\scholiaicon` and its keys (`:64-119`); TikZ `icon` style (`:128-137`); `\scholiaArrow` and its keys (`:172-239`) | `\scholiaicon` and its key `height`: `semeia-icons`; keys `raise` and `fallback`: deleted; icon constants: `classic-entry`; search path and TikZ style: deleted; `\scholiaArrow` and its keys: `semeia-shapes` | `slice-semeia`; `slice-blocks`; `deletions` | `\scholiaicon` exercised in icon-free mode by both `noicons` fixtures; with icons, through callouts and cards; arrow not exercised | resolve icons by registered name; rely on the installed tree instead of the search-path edit |
| `base/scholia-layout.sty` | `\chapterBlock`, `\sectionBlock`, `\notionLine` (`:28-56`) | deleted | `deletions` | loaded only | delete; no known use |
| `base/scholia-style.sty` | sans family, line stretch, paragraph spacing, itemize labels, link colours (`:14-57`) | consumer preamble | `deletions` | loaded by every fixture | delete from `scholia`; `scholia` stops loading `enumitem`, `setspace` and `hyperref` for it |
| `base/scholia-text.sty` | `\highlight` and its global `soul` settings (`:28-32`); blanks (`:46-58`); solution blanks reading `\ifsolutions` (`:61-62`) | `\highlight`: `soul`, through `\hl`; `\dotsBlank`, the disclosure command and its placeholders: `paideia-disclosure`, `paideia-fallback` and `skin-disclosure` | `slice-paideia`; `deletions` | loaded only | move the solution blanks into the disclosure command; after this move, no base file depends on the exercise module |
| `beamer/scholia-headline.sty` | objective (`:37-41`); headline keys (`:51-79`); banner, progress bar and underlined title (`:92-219`); headline modes (`:221-237`); mode applied at load (`:245`) | `\setobjective`: `paideia-beamer`; banner, progress bar, underlined title, keys and modes: the outer theme of SlateFlow, in its repository; icon badge (`:136-144`) and circled number (`:188-194`): `semeia-shapes` | `slice-semeia`; `slice-paideia`; `slateflow-transfer` | exercised by `test-beamer-headline.tex`, `test-beamer-lists.tex` and `test-noicons-beamer.tex`; no visual baseline | move the modes to SlateFlow as an outer theme in which each mode sets the templates of `headline`, `frametitle` and `footline`; move `\setobjective` to `paideia`; `scholia` keeps no frame chrome |
| `beamer/scholia-utilities.sty` | `\titlebackground` (`:25-31`); `\bottomtext` (`:42`); `\fadedoval` and its keys (`:62-105`) | `\titlebackground`: the repository of SlateFlow; `\bottomtext`: consumer preamble; `\fadedoval` and its keys: `semeia-shapes` | `slice-semeia`; `slateflow-transfer`; `deletions` | loaded by the Beamer fixtures; not exercised | move the title background to SlateFlow; move `\fadedoval` to `semeia`; remove `\bottomtext` from `scholia` |
| `callouts/scholia-callouts-framework.sty` | title composition (`:14-32`); unused node title (`:46-62`); TikZ node styles (`:74-92`); title-bar and title-only styles (`:116-179`); `centered` key (`:204-206`); mark helper (`:217-225`) | title composition and mark helper: `blocks-grammar`; styles: `skin-titlebar` and `skin-mark`; `centered`: deleted, rewritten to a portable title-alignment key of `core-keys`; node title and TikZ styles: deleted | `slice-blocks`; `deletions` | marks exercised by `test-interactive-beamer.tex`; boxes by `test-interactive.tex` and `test-noicons.tex` | move geometry into skins; the skin places the title slots |
| `callouts/scholia-callouts-types.sty` | role icons (`:23-35`); eleven role declarations (`:51-61`); summary, proof and example variants (`:73-153`, `:183-201`); `methodconcise` (`:101-103`); unused concise factory (`:159-175`); hints (`:217-248`); TikZ aliases (`:261-293`) | the neutral roles, with `summary` and `example`: `blocks-roles`; the roles `definition`, `theorem`, `notation` and `proof`: `math-roles`; the roles `objective`, `instruction` and `error`: `paideia-roles`; icon names: the entries of each role unit; icon files: `semeia-icons`; variant geometry: `skin-titlebar`, `skin-attached` and `skin-mark`; `methodconcise` layout: `skin-titlebar`, as the variant without a title row; hints: `paideia-exercises` and `skin-run-in`; concise factory and TikZ aliases: deleted | `slice-blocks`; `slice-paideia`; `deletions` | `methodbox`, `definitionbox`, `tipbox`, `methodmark`, `definitionmark` exercised; the other roles not exercised | declare each role once on the grammar; keep per-role geometry as data of the skins |
| `cards/scholia-cards-framework.sty` | card keys and defaults (`:50-91`); `cardbox` drawing (`:103-152`); `\NewScholiaCardType` (`:170-176`) | drawing: `skin-card`; semantic keys: `core-keys`; `cardbox`, `\NewScholiaCardType` and visual keys: deleted | `slice-blocks`; `deletions` | exercised by `test-cards.tex` and `test-noicons.tex`; cards visual baseline | make the card a skin; `card` stops being a feature |
| `cards/scholia-cards-types.sty` | `ideacard` preset (`:27`) | role `idea` and its icon name: `blocks-roles`; icon file: `semeia-icons` | `slice-blocks` | exercised by `test-cards.tex`; cards visual baseline | declare the role `idea`, to which `scholia-classic` assigns the card skin |
| `typedpages/scholia-typedpages-framework.sty` | `\Author`, `\Year` (`:30-31`); current-page state (`:33-39`); type registry (`:58-67`); relative page counter (`:77-89`); banner (`:101-163`); page style at load (`:171-185`); `\newTypedPage`, label, reference (`:198-224`); full-page frame (`:252-345`) | registry: `paideia-resources`; state, counter and commands: `paideia-pages`; banner and frame: `skin-pages` and `paideia-fallback`; page style: `paideia-article` | `slice-paideia` | exercised by `test-typedpages.tex` and `test-noicons.tex`; frame not exercised | move the page style with its current rendering; task `repair-typedpage-style` installs it only inside typed pages; delete `\typedPageRef` |
| `typedpages/scholia-typedpages-types.sty` | type icons (`:24-34`); type entries (`:52-62`); `summarypage`, `keypointpage` (`:85-109`) | entries: `paideia-defaults`, with `notion` renamed `knowledge`; icon names: the entries of `paideia-defaults`; icon files: `semeia-icons`; page environments: `paideia-pages` | `slice-paideia` | entries exercised by `test-typedpages.tex`; page environments not exercised | declare the eleven resource types in the default module of `paideia` |
| `labels/scholia-labels.sty` | ten label declarations (`:35-44`) | `paideia-resources` (`\paideiaresource`, the tag form of every resource type) | `slice-paideia` | not exercised | replace the ten commands with one command that reads the resource-type registry |
| `exercises/scholia-exercises.sty` | solutions state (`:19-29`); exercise counter, title, stars, colour, icons (`:49-89`); four styles and environments (`:92-233`); steps (`:244-252`); `hint`, `furtherreading` (`:254-260`); two-column layout (`:271-299`); correction (`:309-363`); `\qstatement` (`:373-384`) | solutions state: `paideia-disclosure`; the roles `exercise` and `correction`, `hint`, the exercise group: `paideia-exercises`; column rule and separation, hint fonts, difficulty stars: `skin-exercises`; `\qstatement` and the letter marker of the steps: `paideia-numbering`; the name `\exstep`: consumer preamble; colours: `classic-palette`; icon names: the entries of `paideia-exercises`; icon files: `semeia-icons`; frame geometry: `skin-attached` | `slice-paideia`; `deletions` | `exauto` exercised by `test-interactive.tex`; `exguided` by `test-noicons.tex` | replace four environments with the role `exercise`, keyed by `kind` and `level`; replace `extwocol` with an environment that groups exercises in columns; declare `multicol` and `multicolrule` |
| `grading/scholia-grading.sty` | colour, icon, title prefix (`:14-22`); box style and `gradebox` (`:34-66`); items, tables, inline points (`:68-150`); `gradesummary` (`:160-186`); rubric and its rows (`:204-260`); tracked points (`:268-290`) | the role `grade`, the inline points mark and the persisting commands: `paideia-grading`; rubric table: `skin-tables`; grade-box frame: `skin-titlebar`; duplicates and unused commands: deleted | `slice-paideia`; `deletions` | loaded only | delete the three duplicate definitions; move arithmetic into the feature and tables into the skin |
| `numbering/scholia-numbering.sty` | squared items and marks (`:34-150`); circled items and marks (`:160-248`); aliases and `stepnum` (`:258-280`) | mechanism and the items `question` and `subquestion`: `paideia-numbering`; markers: `skin-numbering` and `paideia-fallback`; base names: deleted; the item `step`, the aliases and `stepnum`: consumer preamble | `slice-paideia`; `deletions` | loaded only | merge both systems into one mechanism with a `marker` key and reset relations |
| `math/scholia-math.sty` | `\StackRel` (`:14-28`); replacement helpers marked nonfunctional (`:33-58`) | `\StackRel`: consumer preamble; `\tikzmarknode`: the `tikzmark` library; `\ReplacementArrow`, `ReplacementPicture`: deleted | `deletions` | loaded only | delete the file; the `tikzmark` library provides `\tikzmarknode`; the target module `scholia-math` reuses the name for the roles of mathematical exposition |
| `summary/scholia-summary.sty` | theme values (`:14-37`); bridge to the type registry (`:45-55`); check marks (`:62-63`); summary table and rows (`:69-121`); `\summaryRef` (`:135-138`); index table and entries (`:157-225`) | competency grid: `paideia-defaults`; resource index and `\summaryRef`: `paideia-resources`; theme values, tables and index banner: `skin-tables` | `slice-paideia` | `indexTypeTable`, `\indexEntry`, `\summaryRef` exercised by `test-typedpages.tex` and `test-noicons.tex` | read the resource-type registry directly; move table colours into the skin |
| `progression/scholia-outline.sty` | outline keys (`:72-96`); steps and arrows (`:103-153`); TikZ styles and drawing (`:160-281`); `\outlineFrame` (`:286-292`) | data model: `sequence-model`; diagram drawing: `skin-sequence-diagram`; frame: deleted, rewritten to a frame that holds `\scholiasequence` | `slice-sequence`; `deletions` | loaded by the Beamer fixtures only | make the model class-independent; move positions and paths into the group `engine/tikz`; declare `arrows.meta` in `scholia-classic` |
| `progression/scholia-progression.sty` | session styles (`:14-32`); `\sessionItem`, `sessionList` (`:38-94`); loading of the outline (`:98`) | course sequence: `paideia-courses`; list drawing: `skin-sequence-list`; circled number: `semeia-shapes` | `slice-semeia`; `slice-sequence`; `slice-paideia` | loaded by the Beamer fixtures only | declare the course sequence on the sequence module |
| `interactive/scholia-interactive.sty` | reveal through optional content groups (`:57-263`); overlay reveal `\Hide` (`:284-294`); unimplemented global commands (`:304-321`) | deleted, with the overlay behavior of `\Hide`, which no maintained document uses | `deletions` | exercised by `test-interactive.tex` and `test-interactive-beamer.tex` | delete the module; the disclosure command takes a `policy` key |
| `i18n/strings-en.tex` | 61 strings in eight groups; 29 have no reader | `scholia-strings`; `paideia-strings`; deleted, as the [string table](#^strings) assigns | `slice-blocks`; `slice-paideia`; `deletions` | read by every English fixture | split the table by package; select it through `core-strings` |
| `i18n/strings-fr.tex` | the same keys in French | as for `i18n/strings-en.tex` | `slice-blocks`; `slice-paideia`; `deletions` | read by both interactive fixtures | as for `i18n/strings-en.tex`; keep both tables at the same key set |

## Target units

Each row describes one unit with one package, module and layer. A target path is relative to the repository root, whose first folder names the package. A target path also supplies the `sourcefiles` and `tdsdirs` entries of the delivery gate. The [visual-baseline protocol](visual-baselines.md) reads the identifiers of this table, and its coverage registry assigns one gate to each identifier.

Every module file is loaded by its bare name, such as `scholia-core`, as the [delivery gate](source-boundary.md#^delivery-gate) requires. The current loading by path, such as `\RequirePackage{base/scholia-colors}` (`scholia.sty:224`), would register the name `base/scholia-colors` instead.

| Target identifier | Package and module | Layer | Owns | Current source | Target path | Fixture | Task |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `semeia-base` | `semeia`, shared by its modules | skins | `\semeiasetup` and the defaults of both modules | `base/scholia-graphics.sty:73-77`; `beamer/scholia-utilities.sty:62-71` | `semeia/semeia-base.tex` | to add: setup tests | `slice-semeia` |
| `semeia-icons` | `semeia`, `semeia-icons` | skins | the icon set; the icon-name registry; `\semeiaDeclareIcon`; `\semeiaicon` and its key `height`; the error for file names | `base/scholia-graphics.sty:64-119`; `icons/pdf/`; `icons/svg/` | `semeia/semeia-icons.sty`; `semeia/icons/*.pdf` | to add: icon fixture; asset checker; installed-use smoke test | `slice-semeia` |
| `semeia-shapes` | `semeia`, `semeia-shapes` | skins | the inline arrow `\semeiaarrow`; the halo `\semeiahalo`; the icon badge; the circled number; the tapered arrow as a TikZ `pic` | `base/scholia-graphics.sty:172-239`; `beamer/scholia-utilities.sty:62-105`; `beamer/scholia-headline.sty:136-144`, `:188-194`; the copies of the badge and the circled number in `typedpages/scholia-typedpages-framework.sty:119-128`, `summary/scholia-summary.sty:182-190`, `cards/scholia-cards-framework.sty:124-133` and `progression/scholia-progression.sty:14-32`; `\diakosmosTaperArrow` of `diakosmos-tikz`, outside this repository | `semeia/semeia-shapes.sty` | to add: shapes fixture | `slice-semeia` |
| `scholia-entry` | `scholia` | core | loading of `scholia-core`, `scholia-blocks` and `scholia-fallback` | `scholia.sty` | `scholia/scholia.sty` | all fixtures; installed-use smoke test | `slice-blocks` |
| `core-registry` | `scholia`, `scholia-core` | core | registry mechanism, with the optional counter name of a role entry; blank tests; adapter registry and `\scholiaDeclareAdapter` | `scholia.sty:123`; `base/scholia-factories.sty:32-42` | `scholia/core/scholia-core.sty` | to add: core contract tests | `core` |
| `core-keys` | `scholia`, `scholia-core` | core | `\scholiasetup`; portable keys; `engine/<engine>` groups; unknown-key error | key families of six files; `base/scholia-factories.sty:95-109`; `callouts/scholia-callouts-framework.sty:204-206` | `scholia/core/scholia-core-keys.tex` | to add: key contract tests | `core` |
| `core-strings` | `scholia`, `scholia-core` | core | string lookup at `\begin{document}`; language detection from `\languagename`; alias list; per-string override keys | `scholia.sty:75-79`, `:215-221` | `scholia/core/scholia-core-strings.tex` | to add: locale tests | `core` |
| `core-skin-interface` | `scholia`, `scholia-core` | core | form declaration; skin registration with name, engine and forms; themes and their assignment of skins to forms and roles; the key `theme`; resolution order of the skin of an instance; resolved record and its accessor | none | `scholia/core/scholia-core-skins.tex` | to add: contract-gate test skin | `core` |
| `blocks-grammar` | `scholia`, `scholia-blocks` | features | roles; the portable keys `provisional` and `number`; the `number` slot filled from the counter of a role; the forms block, mark, tag and badge; the declaration command with default and explicit names; title slots | `base/scholia-factories.sty:58-126`; `callouts/scholia-callouts-framework.sty:14-32`, `:217-225`; `cards/scholia-cards-framework.sty:170-176` | `scholia/blocks/scholia-blocks.sty` | to add: callout fixture | `slice-blocks` |
| `blocks-roles` | `scholia`, `scholia-blocks` | features | the neutral role entries `example`, `idea`, `method`, `question`, `remark`, `summary`, `tip` and `warning`, each with colour name, icon name and label string | `callouts/scholia-callouts-types.sty:51-61`, `:73-96`, `:183-201`; `cards/scholia-cards-types.sty:27` | `scholia/blocks/scholia-blocks-roles.tex` | to add: callout fixture; `test-cards.tex` | `slice-blocks` |
| `math-roles` | `scholia`, `scholia-math` | features | the role entries `definition`, `theorem`, `proof` and `notation` | `callouts/scholia-callouts-types.sty:51-61`, `:109-153` | `scholia/math/scholia-math.sty` | to add: callout fixture | `slice-blocks` |
| `scholia-fallback` | `scholia`, `scholia-fallback` | skins | fallback skins of the block, mark, tag and badge forms, without a box engine, TikZ or icons, which print the label of the role | none | `scholia/skins/scholia-fallback.sty` | to add: callout fixture without a look | `slice-blocks` |
| `scholia-strings` | `scholia`, shared by its modules | features | string table of `scholia`: labels of the neutral and mathematical roles, example label | the group `callout` of `i18n/strings-*.tex` | `scholia/i18n/strings-*.tex` | to add: locale-key parity check | `slice-blocks` |
| `sequence-model` | `scholia`, `scholia-sequence` | features | declared steps and links; current step; step states; the forms sequence list and sequence diagram | `progression/scholia-outline.sty:72-153`; `progression/scholia-progression.sty:38-94` | `scholia/sequence/scholia-sequence.sty` | to add: sequence fixture for both adapters | `slice-sequence` |
| `sequence-fallback` | `scholia`, `scholia-sequence` | skins | a plain list, the fallback skin of both sequence forms | none | `scholia/sequence/scholia-sequence-fallback.tex` | to add: sequence fixture without a look | `slice-sequence` |
| `classic-entry` | `scholia-classic` | skins | loading of the skins; registration of the skins of `scholia-sequence` and `paideia` through package hooks; the skins assigned to roles; imports of `tcolorbox`, TikZ and `semeia`; the badge skin; icon constants; the setup command of the look | `scholia.sty:163-169`; `base/scholia-graphics.sty:37-42` | `scholia-classic/scholia-classic.sty` | to add: callout fixture | `slice-blocks` |
| `classic-palette` | `scholia-classic` | skins | colour values of the roles of `scholia`, `scholia-math` and `paideia`, and of the resource types of `paideia-defaults` | `base/scholia-colors.sty:21-44`, `:52-55`; `exercises/scholia-exercises.sty:69`, `:373`; `grading/scholia-grading.sty:14` | `scholia-classic/scholia-classic-colors.tex` | to add: callout fixture; `test-typedpages.tex` | `slice-blocks` |
| `skin-titlebar` | `scholia-classic` | skins | block skin with a title bar, and its variant without a title row | `callouts/scholia-callouts-framework.sty:116-134`; `callouts/scholia-callouts-types.sty:73-85`; `grading/scholia-grading.sty:34-66` | `scholia-classic/skins/scholia-classic-titlebar.tex` | to add: callout fixture | `slice-blocks` |
| `skin-attached` | `scholia-classic` | skins | block skin with an attached title | `callouts/scholia-callouts-types.sty:109-130`, `:183-201`; `exercises/scholia-exercises.sty:92-135`, `:309-331` | `scholia-classic/skins/scholia-classic-attached.tex` | to add: callout and exercise fixtures | `slice-blocks` |
| `skin-card` | `scholia-classic` | skins | block skin with a floating label and an icon badge | `cards/scholia-cards-framework.sty:103-152` | `scholia-classic/skins/scholia-classic-card.tex` | `test-cards.tex`; cards visual baseline | `slice-blocks` |
| `skin-mark` | `scholia-classic` | skins | title-only mark skin | `callouts/scholia-callouts-framework.sty:151-179`; `callouts/scholia-callouts-types.sty:88-96`, `:133-153` | `scholia-classic/skins/scholia-classic-mark.tex` | to add: callout fixture | `slice-blocks` |
| `skin-tag` | `scholia-classic` | skins | inline tag skin | `base/scholia-boxes.sty:35-64` | `scholia-classic/skins/scholia-classic-tag.tex` | to add: label fixture | `slice-blocks` |
| `skin-run-in` | `scholia-classic` | skins | the mark skin `run-in`, a labelled tag followed by text in the role colour, assigned to the role `approach` | `callouts/scholia-callouts-types.sty:217-248` | `scholia-classic/skins/scholia-classic-run-in.tex` | to add: exercise fixture | `slice-paideia` |
| `skin-sequence-list` | `scholia-classic` | skins | list layout of a sequence, with circled numbers | `progression/scholia-progression.sty:14-70` | `scholia-classic/skins/scholia-classic-sequence-list.tex` | to add: sequence fixture for both adapters | `slice-sequence` |
| `skin-sequence-diagram` | `scholia-classic` | skins | diagram layout, which reads positions and paths from the group `engine/tikz` | `progression/scholia-outline.sty:160-281` | `scholia-classic/skins/scholia-classic-sequence-diagram.tex` | to add: sequence fixture for both adapters | `slice-sequence` |
| `skin-pages` | `scholia-classic` | skins | typed-page banner and full-page frame | `typedpages/scholia-typedpages-framework.sty:101-163`, `:276-337` | `scholia-classic/skins/scholia-classic-pages.tex` | `test-typedpages.tex` | `slice-paideia` |
| `skin-tables` | `scholia-classic` | skins | table form, for the grading tables, the competency grid and the resource index; resource-index banner | `grading/scholia-grading.sty:68-78`, `:204-231`; `summary/scholia-summary.sty:14-37`, `:62-225` | `scholia-classic/skins/scholia-classic-tables.tex` | to add: grading and summary fixtures | `slice-paideia` |
| `skin-numbering` | `scholia-classic` | skins | squared, circled and lettered markers; shaded statement | `numbering/scholia-numbering.sty:42-48`, `:164-172`; `exercises/scholia-exercises.sty:373-384` | `scholia-classic/skins/scholia-classic-numbering.tex` | to add: numbering fixture | `slice-paideia` |
| `skin-disclosure` | `scholia-classic` | skins | placeholders: dotted line, dots, blank line | `base/scholia-text.sty:46-58` | `scholia-classic/skins/scholia-classic-disclosure.tex` | to add: disclosure fixture | `slice-paideia` |
| `skin-exercises` | `scholia-classic` | skins | column rule and separation of the exercise group; fonts of hints; difficulty stars | `exercises/scholia-exercises.sty:58-67`, `:254-283` | `scholia-classic/skins/scholia-classic-exercises.tex` | to add: exercise fixture | `slice-paideia` |
| `paideia-entry` | `paideia` | core | loading of `scholia`, the teaching features and `paideia-defaults`; the load key that omits `paideia-defaults`; `\paideiasetup`; declaration of the table form, shared by grading, the competency grid and the resource index; declaration of the adapters of `paideia` | `scholia.sty:249-275` | `paideia/paideia.sty` | to add: teaching fixture | `slice-paideia` |
| `paideia-resources` | `paideia` | features | resource-type registry; `\paideiaresource`, the tag form of every resource type, which replaces the labels and `\summaryRef`; the resource index | `labels/scholia-labels.sty`; `summary/scholia-summary.sty:45-55`, `:135-138`, `:157-225` | `paideia/paideia-resources.sty` | `test-typedpages.tex`; to add: label fixture | `slice-paideia` |
| `paideia-defaults` | `paideia`, `paideia-defaults` | features | the eleven resource-type entries, with `knowledge` in place of `notion`; the competency grid on the table form | `typedpages/scholia-typedpages-types.sty:52-62`; `summary/scholia-summary.sty:69-121` | `paideia/paideia-defaults.sty` | `test-typedpages.tex`; to add: summary fixture | `slice-paideia` |
| `paideia-roles` | `paideia` | features | the role entries `objective`, `instruction` and `error` | `callouts/scholia-callouts-types.sty:51-61` | `paideia/paideia-roles.tex` | to add: callout fixture | `slice-paideia` |
| `paideia-strings` | `paideia` | features | teaching strings in English and French | exercise, grading, typed-page and summary groups, the labels `objective`, `instructions` and `fail`, and the `approach` string, of `i18n/strings-*.tex` | `paideia/i18n/strings-*.tex` | to add: locale-key parity check | `slice-paideia` |
| `paideia-pages` | `paideia` | features | typed pages and their keys for the type, the reference, the chapter title and the topic; the metadata keys `author` and `year`; relative page counter; page environments; the forms typed-page frame and banner | `typedpages/scholia-typedpages-framework.sty:30-89`, `:198-224`, `:252-275`; `typedpages/scholia-typedpages-types.sty:85-109` | `paideia/paideia-pages.sty` | `test-typedpages.tex` | `slice-paideia` |
| `paideia-exercises` | `paideia` | features | the roles `exercise` (explicit name `exercise`, keys `kind` and `level`) and `correction` (explicit name `correction`), declared in the block-role registry; the role `approach` with its counter, replacing `\approachHint`; the environment `hint`; the exercise group | `exercises/scholia-exercises.sty:49-363`; `callouts/scholia-callouts-types.sty:217-248` | `paideia/paideia-exercises.sty` | to add: exercise fixture with every kind, with and without a level | `slice-paideia` |
| `paideia-numbering` | `paideia` | features | the item mechanism with a `marker` key and reset relations; `\paideiaDeclareItem`; the items `question` and `subquestion`, with a renaming key; the item-marker form; the key `statement` of the item `question` | `numbering/scholia-numbering.sty:34-280`; `exercises/scholia-exercises.sty:244-252`, `:375-384` | `paideia/paideia-numbering.sty` | to add: numbering fixture | `slice-paideia` |
| `paideia-grading` | `paideia` | features | the role `grade`, declared in the block-role registry; the inline points mark; grading commands; point arithmetic | `grading/scholia-grading.sty:55-290` | `paideia/paideia-grading.sty` | to add: grading fixture | `slice-paideia` |
| `paideia-disclosure` | `paideia` | features | the disclosure command and its `policy` and placeholder keys; the document-level `policy` default and the reading of `\ForceSolutions`; `\dotsBlank`; the disclosure-placeholder form | `base/scholia-text.sty:46-62`; `exercises/scholia-exercises.sty:19-29` | `paideia/paideia-disclosure.sty` | to add: disclosure fixture for both adapters | `slice-paideia` |
| `paideia-courses` | `paideia`, `paideia-courses` | features | course sequence declared on the sequence module, loaded on request | `progression/scholia-progression.sty:38-94` | `paideia/paideia-courses.sty` | to add: sequence fixture for both adapters | `slice-paideia` |
| `paideia-fallback` | `paideia` | skins | fallback skins of the typed-page frame and banner, the table, the item marker and the disclosure placeholder, without a box engine, TikZ or icons | none | `paideia/skins/paideia-fallback.tex` | to add: teaching fixture without a look | `slice-paideia` |
| `paideia-article` | `paideia` | adapters | page style of typed pages | `typedpages/scholia-typedpages-framework.sty:171-185`, `:259-271`, `:340-345`; `base/scholia-article.sty:67-68` | `paideia/adapters/paideia-article.sty` | `test-typedpages.tex` | `slice-paideia` |
| `paideia-beamer` | `paideia` | adapters | `\setobjective`, connected to the banner of the outer theme of SlateFlow through the package hook of that theme | `beamer/scholia-headline.sty:37-38` | `paideia/adapters/paideia-beamer.sty` | to add: Beamer fixture with a test outer theme, loaded before and after `paideia` | `slice-paideia` |

## Owners outside the repository

These functionalities leave the repository. The [source boundary](source-boundary.md#^owners) names each owner.

| Functionality | Current source | Owner |
| --- | --- | --- |
| sans family, line stretch, paragraph spacing, itemize labels, link colours | `base/scholia-style.sty:14-57` | consumer preamble |
| look of section titles: fonts, sizes and spacing | `base/scholia-article.sty:24-40`, `:51-53` | consumer preamble |
| page geometry; section numbering and its label format | `base/scholia-article.sty:14-17`, `:43-48` | consumer preamble |
| `\code`, listing styles and code colours | `base/scholia-code.sty` | consumer preamble |
| `\StackRel` | `math/scholia-math.sty:14-28` | consumer preamble |
| item names `step`, `\q`, `\subq`, `\s`, `\exstep` and the counter `stepnum` | `numbering/scholia-numbering.sty:258-268`, `:279-280`; `exercises/scholia-exercises.sty:247-252` | consumer preamble, declared on the item mechanism of `paideia` |
| `\bottomtext` | `beamer/scholia-utilities.sty:42` | consumer preamble |
| text highlighting | `base/scholia-text.sty:28-32` | `soul`, through `\hl` |
| `\tikzmarknode` | `math/scholia-math.sty:36-39` | the TikZ library `tikzmark` |
| headline modes: banner, progress bar, underlined frame title, their keys and the mode applied at load | `beamer/scholia-headline.sty:51-245`, except `\setobjective` and the two primitives of `semeia` | the outer theme of SlateFlow, in its repository |
| deck look: Beamer theme, fonts, colours and templates | `base/scholia-beamer.sty:19-40` | the plain colour theme and the plain font theme of SlateFlow |
| title background | `beamer/scholia-utilities.sty:25-31` | SlateFlow |

The card style of SlateFlow and its adapter module never enter this repository: the repository of SlateFlow holds them.

## Icon assets

A registered icon name is the interface. `semeia-icons` ships every file that has a registered name, and an entry of `scholia` or `paideia` names its icon. The default name of an icon is its file stem, so `\scholiaicon{triangle-alert.pdf}` migrates to `\semeiaicon{triangle-alert}`. A file without a registered name is deleted.

| File stem | Reader |
| --- | --- |
| `ban` | role `error` |
| `book-marked` | role `definition` |
| `cog` | role `proof` |
| `component` | role `notation` |
| `goal` | role `summary` |
| `lightbulb` | role `tip`; maintained documents |
| `loader` | role `objective` |
| `megaphone` | role `instruction`; resource type `presentation` |
| `message-circle-question-mark` | role `question` |
| `minimalist-light-bulb` | role `idea`; maintained documents |
| `pencil` | role `method` |
| `pin` | role `theorem` |
| `search` | role `remark`; maintained documents |
| `triangle-alert` | role `warning`; maintained documents |
| `message-circle-question-mark-black` | maintained documents |
| `minimalist-bi-arrow-horizontal` | maintained documents |
| `minimalist-down-arrow-black` | maintained documents |
| `minimalist-down-arrow-white` | maintained documents |
| `minimalist-observation` | maintained documents |
| `minimalist-paper-1` | maintained documents |
| `minimalist-right-curve-arrow` | maintained documents |
| `clipboard-check` | resource type `summary`; grading title |
| `compass` | resource type `method` |
| `file-stack` | resource type `diagnostic` |
| `flag` | resource type `assessment` |
| `library-big` | resource type `knowledge`, formerly `notion` |
| `list-checks` | resource type `autocheck` |
| `map-pin-check` | exercise kind `semiguided` |
| `map-pin-pen` | exercise kind `autonomous`; correction block |
| `map-pin-plus` | exercise kind `guided` |
| `pencil-line` | resource type `exercise` |
| `puzzle` | exercise kind `modeling` |
| `search-check` | resource type `solution` |
| `star` | resource type `keypoint`; maintained documents |
| `telescope` | resource type `research`; maintained documents |

^icon-assets

The remaining 42 PDF files have no reader and are deleted:

```text
activity award axis-3d binoculars blocks book-open-text boxes bring-to-front
chart-spline circle-chevron-right circle-dot circle-dot-dashed circle-pile
circle-star crosshair diameter flag-triangle-right flame flashlight haze
highlighter key key-round locate-fixed medal milestone minimalist-paper-2
minimalist-paper-3 minimalist-paper-4 mouse-pointer-click move-3d rotate-3d
scale-3d scan-eye settings shapes sparkle spotlight square-mouse-pointer
trending-up trophy zap
```

The 67 SVG files in `icons/svg/` are drawing sources, and `build.lua` excludes them from distribution. Each SVG file follows its PDF file: 28 move to `semeia/icons/svg/` beside the retained PDF files, and 39 are deleted. Seven retained PDF files, all named `minimalist-*`, have no SVG source.

## Strings

Each package owns its string table. The following table assigns each group of strings in `i18n/strings-en.tex` to its target, and `i18n/strings-fr.tex` holds the same keys. A string that no code reads today persists only where a target unit reads it.

| Group and keys | Reader today | Target |
| --- | --- | --- |
| `callout`: `attention`, `definition`, `notations`, `proposition`, `proof`, `remark`, `question`, `summary` | none; the fallback skins of the target print them | label strings of the roles of `scholia` and `scholia-math` in `scholia-strings`; the role entry reads them |
| `callout`: `objective`, `fail`, `instructions` | none; the fallback skins of the target print them | label strings of the roles `objective`, `error` and `instruction` in `paideia-strings` |
| `callout`: `method`, `example` | `\methodHint`; `exampleillustration` | label strings of the roles `method` and `example` in `scholia-strings`; `paideia` reads `method` from there |
| `callout`: `approach` | `\approachHint` | `paideia-strings` |
| `callout`: `hint` | none; only a comment names it (`base/scholia-factories.sty:138`) | deleted |
| `exo`: `label`, `hint` | exercise titles; `hint` | `paideia-strings` |
| `exo`: `further` | `furtherreading` | deleted with `furtherreading` |
| `exo`: `correction` | none | label string of the role `correction` in `paideia-strings` |
| `exo`: `guided`, `semiguided`, `autonomous`, `modeling` | none | deleted; the exercise title omits its kind |
| `bareme`: `label`, `points`, `total`, `question`, `criteria` | `gradebox`, `\gradetotal`, `graderubric` | `paideia-strings`; `label` becomes the label string of the role `grade` |
| `bareme`: `criterion`, `description`, `totalgrade`, `pointsuffix` | `gradetable`, `gradesummary` and the tracked points, all deleted | deleted |
| `bareme`: `competency`, `exercise`, `pointsingular`, `resources` | none | deleted |
| `typedpage`: type names, `refprefix`, `page` | typed pages | `paideia-strings`, with the key `notion` renamed `knowledge` |
| `typedpage`: `of` | none | deleted |
| `sommaire`: `competency`, `resources`, `reference`, `title` | summary tables | `paideia-strings` |
| `progression`: `session`; `num`: `step`, `question`; `meta`: `chapter`, `author`, `year`, `class` | none | deleted |

^strings

The role `idea` has no string today, and task `slice-blocks` adds it to `scholia-strings`. The sequence frame title, the literal `Outline` (`progression/scholia-outline.sty:90`), leaves with `\outlineFrame`, whose rewrite writes the title into each frame.

## Load-time options

The [flag map](source-boundary.md#^flag-map) states the replacement of each former option. The following units read the replacements:

| Replacement | Reading unit |
| --- | --- |
| language detection and the key `language` | `core-strings` |
| the document-level default of the disclosure `policy` key, and a predefined `\ForceSolutions` | `paideia-disclosure` |
| the key `policy` of the disclosure command | `paideia-disclosure` |
| loading of the adapters declared for the loaded class | `core-registry` |

^load-time-options
