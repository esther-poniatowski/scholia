# Source inventory

This inventory assigns each production file of the repository to its target units, or to deletion. The repository holds 30 TeX files, 77 icons in PDF format and 67 icon sources in SVG format. The [source boundary](source-boundary.md) fixes the owners, the packages, the modules and the layers. The [public-surface inventory](public-surface-inventory.md) assigns each exported name.

The manual, the regression fixtures, the scripts and `build.lua` are not production files. Task `package-split` replaces `build.lua` with one build file per package.

## TeX source

Each row names the current file, its current contents and the destination of each part. A target in code font is a target unit of the next section. Three other destinations occur: an owner outside the repository, an owner in another package, and deletion.

In the coverage column, a fixture *exercises* a file when it calls an interface of the file. A fixture only *loads* a file when the file is compiled without any call.

| Current file | Current content | Targets | Task | Current coverage | Action |
| --- | --- | --- | --- | --- | --- |
| `scholia.sty` | entry point; load-time options (`:45-68`); base-path probe and `\input@path` edit (`:94-117`); class detection (`:125`); package imports (`:138-210`); saved Beamer `enumerate` (`:192-200`); string-file choice (`:217-223`); module loading by path (`:226-277`) | `scholia-entry`; `core-registry` (adapter registry); `core-strings`; `paideia-entry` (loading of teaching modules); deleted: options, path probe, `enumitem` and saved `enumerate` | `core`; `slice-blocks`; `slice-paideia`; `deletions` | exercised by every fixture except `test-semeia.tex`, and by the installed-use smoke test | reduce to an entry that loads `scholia-core`, `scholia-blocks` and `scholia-plain` by module name; move each import to the unit that uses it; delete the options as the [flag map](source-boundary.md#^flag-map) states |
| `base/scholia-article.sty` | page geometry (`:14-17`); section formats and numbering (`:24-53`) | section formats, page geometry and section numbering: consumer preamble | `deletions` | loaded by the four article fixtures | delete from `scholia` |
| `base/scholia-beamer.sty` | Beamer theme, fonts, colours and templates (`:19-40`); loading of the headline and helper modules (`:48-49`) | theme, fonts, colours and templates: the plain colour theme and the plain font theme of SlateFlow, in its repository; module loading: deleted | `slateflow-transfer` | loaded by the four Beamer fixtures | move the deck look to the repository of SlateFlow, then delete the file |
| `base/scholia-boxes.sty` | inline frame style and `\inlineframebox` (`:35-64`); `\annotationBox` (`:76-80`) | inline frame: `skin-tag`; `\annotationBox`: deleted | `slice-blocks`; `deletions` | exercised through `\summaryRef` by `test-typedpages.tex` and `test-noicons.tex` | move the drawing into the tag skin of `scholia-classic` |
| `base/scholia-code.sty` | code colours (`:14-21`, `:99`); listing styles and environments (`:29-101`); `\code` (`:113`) | consumer preamble | `deletions` | loaded by every fixture; no interface exercised | delete; this deletion also removes the `listings` dependency |
| `base/scholia-colors.sty` | resource-type colours (`:21-31`); block-role colours (`:34-44`); highlight, summary, idea and hide colours (`:47-60`) | role and resource-type colours: `classic-palette`; highlight and hide colours: deleted | `slice-blocks`; `slice-paideia`; `deletions` | exercised by every rendered role | move the values into `scholia-classic`; derive the public names from the entries of each registry |
| `base/scholia-factories.sty` | blank tests (`:32-42`); label factory (`:58-64`); `box icon` key and its resolver (`:95-109`); callout factory (`:111-126`); unused hint factory (`:141-147`) | blank tests: deleted, each caller rewritten to the kernel's `\IfBlankTF` or `\ifdefempty` of `etoolbox` in the slice that moves it; factories: `blocks-grammar`; `box icon`: `core-keys`; hint factory: deleted | `core`; `slice-blocks` | callout factory exercised by `test-interactive.tex`, `test-interactive-beamer.tex` and `test-noicons.tex`; label factory not exercised | replace both factories with the declaration command |
| `base/scholia-graphics.sty` | loading of `semeia-icons` and `semeia-shapes` (`:16-17`); icon constants (`:25-30`); `\scholiaicon` and its keys, which draw through `\semeiaicon` in the colour in force or in the colour of the icon table (`:49-153`); `\scholiaArrow`, which draws `\semeiaarrow` (`:164`) | icon constants: `classic-entry`; `\scholiaicon`, its keys and `\scholiaArrow`: deleted, and the rewrite carries their uses to `\semeiaicon` and `\semeiaarrow` | `slice-blocks`; `rewrites`; `deletions` | `\scholiaicon` exercised in icon-free mode by both `noicons` fixtures; with icons, through callouts and cards; `\scholiaArrow` exercised by `test-labels.tex` | move the icon constants to `scholia-classic`; delete the file after the rewrite |
| `base/scholia-layout.sty` | `\chapterBlock`, `\sectionBlock`, `\notionLine` (`:28-56`) | deleted | `deletions` | loaded only | delete; no known use |
| `base/scholia-style.sty` | sans family, line stretch, paragraph spacing, itemize labels, link colours (`:14-57`) | consumer preamble | `deletions` | loaded by every fixture | delete from `scholia`; `scholia` stops loading `enumitem`, `setspace` and `hyperref` for it |
| `base/scholia-text.sty` | `\highlight` and its global `soul` settings (`:28-32`); blanks (`:46-58`); solution blanks reading `\ifsolutions` (`:61-62`) | `\highlight`: `soul`, through `\hl`; `\dotsBlank`, the disclosure command and its placeholders: `paideia-disclosure`, `paideia-plain` and `skin-disclosure` | `slice-paideia`; `deletions` | loaded only | move the solution blanks into the disclosure command; after this move, no base file depends on the exercise module |
| `beamer/scholia-headline.sty` | objective (`:39-43`); headline keys (`:53-81`); banner, progress bar and underlined title, which draw the icon badge (`:138-143`) and the circled number (`:187-190`) of `semeia-shapes` (`:94-215`); headline modes (`:217-233`); mode applied at load (`:241`) | `\setobjective`: deleted, and the rewrite script carries its uses to the banner command of SlateFlow; banner, progress bar, underlined title, keys and modes: the outer theme of SlateFlow, in its repository | `rewrites`; `slateflow-transfer` | exercised by `test-beamer-headline.tex`, `test-beamer-lists.tex` and `test-noicons-beamer.tex`; no visual baseline | move the modes to SlateFlow as an outer theme in which each mode sets the templates of `headline`, `frametitle` and `footline`; carry `\setobjective` to the banner command of SlateFlow; `scholia` keeps no frame chrome |
| `beamer/scholia-utilities.sty` | `\titlebackground` (`:25-31`); `\bottomtext` (`:42`); `\fadedoval`, which draws `\semeiahalo` (`:65`) | `\titlebackground`: the repository of SlateFlow; `\bottomtext`: consumer preamble; `\fadedoval`: deleted, and the rewrite carries its uses to `\semeiahalo` | `rewrites`; `slateflow-transfer`; `deletions` | loaded by the Beamer fixtures without a call | move the title background to SlateFlow; rewrite the uses of `\fadedoval`; remove `\bottomtext` from `scholia` |
| `callouts/scholia-callouts-framework.sty` | title composition (`:14-32`); unused node title (`:46-62`); TikZ node styles (`:74-92`); title-bar and title-only styles (`:116-179`); `centered` key (`:204-206`); mark helper (`:217-225`) | title composition and mark helper: `blocks-grammar`; styles: `skin-titlebar` and `skin-mark`; `centered`: deleted, rewritten to a portable title-alignment key of `core-keys`; node title and TikZ styles: deleted | `slice-blocks`; `deletions` | marks exercised by `test-interactive-beamer.tex`; boxes by `test-interactive.tex` and `test-noicons.tex` | move geometry into skins; the skin places the title slots |
| `callouts/scholia-callouts-types.sty` | role icons (`:23-35`); eleven role declarations (`:51-61`); summary, proof and example variants (`:73-158`, `:188-206`); `methodconcise` (`:106-108`); unused concise factory (`:164-180`); hints (`:222-253`); TikZ aliases (`:266-298`) | the neutral roles, with `summary`, `example`, `objective`, `instruction` and `error`: `blocks-roles`; the roles `definition`, `theorem`, `notation` and `proof`: `math-roles`; icon names: the entries of each role unit; icon files: `semeia-icons`; variant geometry: `skin-outlined` for the summary box and mark, `skin-attached` and `skin-mark` for the proof box and mark, `skin-caption` for the example; `methodconcise` layout: `skin-titlebar`, as the variant without a title row; hints: `paideia-exercises` and `skin-run-in`; concise factory and TikZ aliases: deleted | `slice-blocks`; `slice-paideia`; `deletions` | `methodbox`, `definitionbox`, `tipbox`, `methodmark`, `definitionmark` exercised; the other roles not exercised | declare each role once on the grammar; keep per-role geometry as data of the skins |
| `cards/scholia-cards-framework.sty` | card keys and defaults (`:52-93`); `cardbox` drawing, with the icon badge of `semeia-shapes` (`:105-153`); `\NewScholiaCardType` (`:171-177`) | drawing: `skin-card`; semantic keys: `core-keys`; `cardbox`, `\NewScholiaCardType` and visual keys: deleted | `slice-blocks`; `deletions` | exercised by `test-noicons.tex` | make the card a skin; `card` stops being a feature |
| `cards/scholia-cards-types.sty` | `ideacard` preset (`:27`) | role `idea` and its icon name: `blocks-roles`; icon file: `semeia-icons` | `slice-blocks` | not exercised | declare the role `idea`, to which `scholia-classic` assigns the card skin |
| `typedpages/scholia-typedpages-framework.sty` | `\Author`, `\Year` (`:32-33`); current-page state (`:35-41`); type registry (`:60-69`); relative page counter (`:79-91`); banner, with the icon badge of `semeia-shapes` (`:107-190`); typed-page style (`:193-223`); `\newTypedPage`, label, reference (`:233-260`); full-page frame (`:288-376`) | registry: `paideia-resources`; state, counter and commands: `paideia-pages`; banner and frame: `skin-pages` and `paideia-plain`; page style: `paideia-article` | `slice-paideia` | exercised by `test-typedpages.tex` and `test-noicons.tex`; frame not exercised | move the page style with its current rendering; delete `\typedPageRef` |
| `typedpages/scholia-typedpages-types.sty` | type icons (`:24-34`); type entries (`:52-62`); `summarypage`, `keypointpage` (`:85-109`) | entries: `paideia-defaults`, with `notion` renamed `knowledge` and `autocheck` renamed `selfcheck`; icon names: the entries of `paideia-defaults`; icon files: `semeia-icons`; page environments: `paideia-pages` | `slice-paideia` | entries exercised by `test-typedpages.tex`; page environments not exercised | declare the eleven resource types in the default module of `paideia` |
| `labels/scholia-labels.sty` | ten label declarations (`:35-44`) | `paideia-resources` (`\paideiaresource`, the tag form of every resource type) | `slice-paideia` | not exercised | replace the ten commands with one command that reads the resource-type registry |
| `exercises/scholia-exercises.sty` | solutions state (`:19-29`); exercise counter, title, stars, colour, icons (`:49-89`); four styles and environments (`:92-233`); steps (`:244-252`); `hint`, `furtherreading` (`:254-260`); two-column layout (`:271-299`); correction (`:309-363`); `\qstatement` (`:373-384`) | solutions state: `paideia-disclosure`; the roles `exercise` and `solution`, `hint`, the exercise group: `paideia-exercises`; column rule and separation, hint fonts, difficulty stars: `skin-exercises`; `\qstatement` and the letter marker of the steps: `paideia-numbering`; the name `\exstep`: consumer preamble; colours: `classic-palette`; icon names: the entries of `paideia-exercises`; icon files: `semeia-icons`; frame geometry: `skin-attached` | `slice-paideia`; `deletions` | `exauto` exercised by `test-interactive.tex`; `exguided` by `test-noicons.tex` | replace four environments with the role `exercise`, keyed by `kind` and `level`; replace `extwocol` with an environment that groups exercises in columns; declare `multicol` and `multicolrule` |
| `grading/scholia-grading.sty` | colour, icon, title prefix (`:14-22`); box style and `gradebox` (`:34-66`); items, tables, inline points (`:68-150`); `gradesummary` (`:160-191`); rubric and its rows (`:209-265`); tracked points (`:273-295`) | the role `grade`, the inline points mark and the persisting commands: `paideia-grading`; rubric table: `skin-tables`; grade-box frame: `skin-titlebar`; duplicates and unused commands: deleted | `slice-paideia`; `deletions` | loaded only | delete the three duplicate definitions; move arithmetic into the feature and tables into the skin |
| `numbering/scholia-numbering.sty` | squared items and marks (`:34-150`); circled items and marks (`:160-248`); aliases and `stepnum` (`:258-280`) | mechanism and the items `question` and `subquestion`: `paideia-numbering`; markers: `skin-numbering` and `paideia-plain`; base names: deleted; the item `step`, the aliases and `stepnum`: consumer preamble | `slice-paideia`; `deletions` | loaded only | merge both systems into one mechanism with a `marker` key and reset relations |
| `summary/scholia-summary.sty` | theme values (`:16-39`); bridge to the type registry (`:47-57`); check marks (`:64-65`); summary table and rows (`:71-123`); `\summaryRef` (`:137-140`); index table and entries, with the icon badge of `semeia-shapes` (`:159-224`) | competency grid: `paideia-defaults`; resource index and `\summaryRef`: `paideia-resources`; theme values, tables and index banner: `skin-tables` | `slice-paideia` | `indexTypeTable`, `\indexEntry`, `\summaryRef` exercised by `test-typedpages.tex` and `test-noicons.tex` | read the resource-type registry directly; move table colours into the skin |
| `progression/scholia-outline.sty` | outline keys (`:72-96`); steps and arrows (`:103-153`); TikZ styles and drawing (`:160-281`); `\outlineFrame` (`:286-292`) | data model: `sequence-model`; diagram drawing: `skin-sequence-diagram`; frame: deleted, rewritten to a frame that holds `\scholiasequence` | `slice-sequence`; `deletions` | loaded by the Beamer fixtures only | make the model class-independent; move positions and paths into the group `engine/tikz`; declare `arrows.meta` in `scholia-classic` |
| `progression/scholia-progression.sty` | session styles, on the circled number of `semeia-shapes` (`:16-27`); `\sessionItem`, `sessionList` (`:33-89`); loading of the outline (`:93`) | course sequence: `paideia-courses`; list drawing: `skin-sequence-list` | `slice-sequence`; `slice-paideia` | loaded by the Beamer fixtures only | declare the course sequence on the sequence module |
| `interactive/scholia-interactive.sty` | reveal through optional content groups (`:57-263`); overlay reveal `\Hide` (`:284-294`); unimplemented global commands (`:304-321`) | deleted, with the overlay behavior of `\Hide`, which no maintained document uses | `deletions` | exercised by `test-interactive.tex` and `test-interactive-beamer.tex` | delete the module; the disclosure command takes a `policy` key |
| `i18n/strings-en.tex` | 61 strings in eight groups; 29 have no reader | `scholia-strings`; `paideia-strings`; deleted, as the [string table](#^strings) assigns | `slice-blocks`; `slice-paideia`; `deletions` | read by every English fixture | split the table by package; select it through `core-strings` |
| `i18n/strings-fr.tex` | the same keys in French | as for `i18n/strings-en.tex` | `slice-blocks`; `slice-paideia`; `deletions` | read by both interactive fixtures | as for `i18n/strings-en.tex`; keep both tables at the same key set |

## Target units

Each row describes one unit with one package, module and layer. A target path is relative to the repository root, whose first folder names the package. A target path also supplies the `sourcefiles` and `tdsdirs` entries of the delivery gate. The [visual-baseline protocol](visual-baselines.md) reads the identifiers of this table, and its coverage registry assigns one gate to each identifier.

Every module file is loaded by its bare name, such as `scholia-core`, as the [delivery gate](source-boundary.md#^delivery-gate) requires. The current loading by path, such as `\RequirePackage{base/scholia-colors}` (`scholia.sty:226`), would register the name `base/scholia-colors` instead.

| Target identifier | Package and module | Layer | Owns | Current source | Target path | Fixture | Task |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `semeia-base` | `semeia`, shared by its modules | skins | `\semeiasetup` and the defaults of both modules | `semeia/semeia-base.tex` | `semeia/semeia-base.tex` | the assertions of `test-semeia.tex`; the error check of an unknown key | `slice-semeia` |
| `semeia-icons` | `semeia`, `semeia-icons` | skins | the icon set; the icon-name registry; `\semeiaDeclareIcon`; `\semeiaicon` and its key `height`; the error for file names | `semeia/semeia-icons.sty`; `semeia/icons/`; `semeia/svg/` | `semeia/semeia-icons.sty`; `semeia/icons/*.pdf` | `test-semeia.tex`; the icon audit of `build.lua`; the installed-use smoke test; the error check of a file name | `slice-semeia` |
| `semeia-shapes` | `semeia`, `semeia-shapes` | skins | the inline arrow `\semeiaarrow`; the halo `\semeiahalo`; the icon badge; the circled number; the tapered arrow as a TikZ `pic` | `semeia/semeia-shapes.sty`, with which every former copy in Scholia now draws; `\diakosmosTaperArrow` of `diakosmos-tikz`, outside this repository, until Diakosmos draws the `pic` | `semeia/semeia-shapes.sty` | `test-semeia.tex`; labels, sequence and typed-page baselines | `slice-semeia` |
| `scholia-entry` | `scholia` | core | loading of `scholia-core`, `scholia-blocks` and `scholia-plain` | `scholia.sty` | `scholia/scholia.sty` | all fixtures; installed-use smoke test | `deletions` |
| `core-registry` | `scholia`, `scholia-core` | core | registry mechanism, with the optional counter name of a role entry; adapter registry and `\scholiaDeclareAdapter`, with the fallback class `*` | `scholia.sty:125` | `scholia/core/scholia-core.sty` | `test-core.tex`; the core checks of `build.lua`, for each error and for the adapters of `beamer` and of the fallback classes; the installed-use smoke test | `core` |
| `core-keys` | `scholia`, `scholia-core` | core | `\scholiasetup`; portable keys; `engine/<engine>` groups; unknown-key error | key families of six files; `base/scholia-factories.sty:95-109`; `callouts/scholia-callouts-framework.sty:204-206` | `scholia/core/scholia-core-keys.tex` | `tests/test-core.tex` and the core checks of `build.lua` | `core` |
| `core-strings` | `scholia`, `scholia-core` | core | string lookup at `\begin{document}`; language detection from `\languagename`; alias list; per-string override keys | `scholia.sty:75-79`, `:217-223` | `scholia/core/scholia-core-strings.tex` | the string cases and the alias check of `build.lua` | `core` |
| `core-skin-interface` | `scholia`, `scholia-core` | core | form declaration; skin registration with name, engine and forms; themes and their assignment of skins to forms and roles; the extension of a declared theme; the key `skins/theme`; resolution order of the skin of an instance; resolved record and its accessor | none | `scholia/core/scholia-core-skins.tex` | the skin cases of `build.lua`, with the test skins of `tests/support/skinprobe.sty` | `core` |
| `blocks-grammar` | `scholia`, `scholia-blocks` | features | roles; the declared keys `provisional` and `number`; the `number` slot filled from the counter of a role; the forms block, mark, tag and badge; the declaration command with default and explicit names; title slots | `base/scholia-factories.sty:58-126`; `callouts/scholia-callouts-framework.sty:14-32`, `:217-225`; `cards/scholia-cards-framework.sty:171-177` | `scholia/blocks/scholia-blocks.sty` | the block cases of `build.lua`; the display case of the skin cases; the installed-use smoke test | `slice-blocks` |
| `blocks-roles` | `scholia`, `scholia-blocks` | features | the neutral role entries `error`, `example`, `idea`, `instruction`, `method`, `objective`, `question`, `remark`, `summary`, `tip` and `warning`, each with colour name, icon name and label string | `callouts/scholia-callouts-types.sty:51-61`, `:73-101`, `:188-206`; `cards/scholia-cards-types.sty:27` | `scholia/blocks/scholia-blocks-roles.tex` | `test-blocks-plain.tex` and its visual baseline; the block cases of `build.lua`; the installed-use smoke test; `test-callouts.tex` and `test-cards.tex` and their visual baselines | `slice-blocks` |
| `math-roles` | `scholia`, `scholia-math` | features | the role entries `definition`, `theorem`, `proof` and `notation` | `callouts/scholia-callouts-types.sty:51-61`, `:114-158` | `scholia/math/scholia-math.sty` | `test-callouts.tex` and its visual baseline; the installed-use smoke test of the classic look | `slice-blocks` |
| `scholia-plain` | `scholia`, `scholia-plain` | skins | plain skins of the block, mark, tag and badge forms, without a box engine, TikZ or icons, which print the label of the role | none | `scholia/skins/scholia-plain.sty` | `test-blocks-plain.tex` and its visual baseline; the block cases of `build.lua`, which read the printed text | `slice-blocks` |
| `scholia-strings` | `scholia`, shared by its modules | features | string table of `scholia`: labels of the neutral and mathematical roles, example label, the mark of provisional content | the group `callout` of `i18n/strings-*.tex` | `scholia/i18n/scholia-strings-*.tex` | the string parity check of `build.lua`; the French block case | `slice-blocks` |
| `sequence-model` | `scholia`, `scholia-sequence` | features | declared stages and links; current stage; stage states; the forms sequence list and sequence diagram | `progression/scholia-outline.sty:72-153`; `progression/scholia-progression.sty:33-89` | `scholia/sequence/scholia-sequence.sty` | the sequence cases of `build.lua`, with a test skin that prints the state of each stage; `test-sequence-plain.tex`; the installed-use smoke test | `slice-sequence` |
| `sequence-plain` | `scholia`, `scholia-sequence` | skins | a list, the plain skin of both sequence forms | none | `scholia/sequence/scholia-sequence-plain.tex` | `test-sequence-plain.tex` and its visual baseline; the installed-use smoke test | `slice-sequence` |
| `classic-entry` | `scholia-classic` | skins | loading of the skins; registration of the skins of `scholia-sequence` and `paideia` through package hooks; the theme `classic`, with the skins assigned to forms and roles; imports of `tcolorbox`, TikZ and `semeia`; the badge skin; icon constants; the setup command of the look | `scholia.sty:165-171`; `base/scholia-graphics.sty:25-30` | `scholia-classic/scholia-classic.sty` | `test-blocks-classic.tex`; `test-callouts.tex` and `test-cards.tex`, whose roles take the skins that the theme assigns; `test-resources-classic.tex`, `test-typedpagefull.tex` and `test-pages-classic.tex`, whose forms of `paideia` take the skins of the hook of `paideia`; their visual baselines | `slice-blocks` |
| `classic-palette` | `scholia-classic` | skins | colour values of the roles of `scholia`, `scholia-math` and `paideia`, of the resource types of `paideia-defaults`, and of the star icon | `base/scholia-colors.sty:21-44`, `:52-55`; `base/scholia-graphics.sty:94`; `exercises/scholia-exercises.sty:69`, `:373`; `grading/scholia-grading.sty:14` | `scholia-classic/scholia-classic-colors.tex` | `test-blocks-classic.tex`, `test-callouts.tex`, `test-cards.tex`, `test-resources-classic.tex`, `test-typedpagefull.tex` and `test-pages-classic.tex` and their visual baselines | `slice-blocks` |
| `skin-titlebar` | `scholia-classic` | skins | block skin with a title bar, and its variant without a title row | `callouts/scholia-callouts-framework.sty:116-134`; `grading/scholia-grading.sty:34-66` | `scholia-classic/skins/scholia-classic-titlebar.tex` | `test-blocks-classic.tex` and `test-callouts.tex` and their visual baselines | `slice-blocks` |
| `skin-attached` | `scholia-classic` | skins | block skin with an attached title | `callouts/scholia-callouts-types.sty:114-135`; `exercises/scholia-exercises.sty:92-135`, `:309-331` | `scholia-classic/skins/scholia-classic-attached.tex` | `test-blocks-classic.tex` and `test-callouts.tex` and their visual baselines; to add: exercise fixture | `slice-blocks` |
| `skin-card` | `scholia-classic` | skins | block skin with a floating label and an icon badge | `cards/scholia-cards-framework.sty:105-153` | `scholia-classic/skins/scholia-classic-card.tex` | `test-blocks-classic.tex`; `test-cards.tex`; blocks-classic and cards visual baselines | `slice-blocks` |
| `skin-mark` | `scholia-classic` | skins | the mark forms of the skins `classic-titlebar` and `classic-attached`, each a bar that holds the heading | `callouts/scholia-callouts-framework.sty:151-179`; `callouts/scholia-callouts-types.sty:138-158` | `scholia-classic/skins/scholia-classic-mark.tex` | `test-blocks-classic.tex` and `test-callouts.tex` and their visual baselines | `slice-blocks` |
| `skin-outlined` | `scholia-classic` | skins | block and mark skin outlined in a darker tint of the colour of the role, with a black heading; the theme `classic` assigns it to the role `summary` | `callouts/scholia-callouts-types.sty:73-101` | `scholia-classic/skins/scholia-classic-outlined.tex` | `test-callouts.tex` and its visual baseline | `slice-blocks` |
| `skin-caption` | `scholia-classic` | skins | block skin that attaches the label of the role as a caption to a thin dotted frame, in place of the icon; the theme `classic` assigns it to the role `example` | `callouts/scholia-callouts-types.sty:188-206` | `scholia-classic/skins/scholia-classic-caption.tex` | `test-callouts.tex` and its visual baseline | `slice-blocks` |
| `skin-tag` | `scholia-classic` | skins | inline tag skin, for the form tag of the roles and the form `resource tag` of `paideia` | `base/scholia-boxes.sty:35-64` | `scholia-classic/skins/scholia-classic-tag.tex` | `test-blocks-classic.tex` and `test-resources-classic.tex`; their visual baselines | `slice-blocks` |
| `skin-run-in` | `scholia-classic` | skins | the mark skin `classic-run-in`, a labelled tag followed by text in the role colour, assigned to the role `approach` | `callouts/scholia-callouts-types.sty:222-253` | `scholia-classic/skins/scholia-classic-run-in.tex` | to add: exercise fixture | `slice-paideia` |
| `skin-sequence-list` | `scholia-classic` | skins | list layout of a sequence, with circled numbers | `progression/scholia-progression.sty:16-65` | `scholia-classic/skins/scholia-classic-sequence-list.tex` | the classic sequence cases of `build.lua`, in both load orders; the installed-use smoke test of the classic look; `test-sequence-classic.tex` and `test-sequence-beamer.tex` and their visual baselines | `slice-sequence` |
| `skin-sequence-diagram` | `scholia-classic` | skins | diagram layout, which reads positions and paths from the group `engine/tikz` | `progression/scholia-outline.sty:160-281` | `scholia-classic/skins/scholia-classic-sequence-diagram.tex` | the classic sequence cases of `build.lua`, with a path that names a stage node; the installed-use smoke test of the classic look; `test-sequence-classic.tex` and `test-sequence-beamer.tex` and their visual baselines | `slice-sequence` |
| `skin-pages` | `scholia-classic` | skins | the skin `classic-page`: typed-page banner and full-page frame; the gold of the star icon, in `classic-palette` | `typedpages/scholia-typedpages-framework.sty:107-190`, `:311-372`; `base/scholia-graphics.sty:76-95` | `scholia-classic/skins/scholia-classic-page.tex` | `test-typedpagefull.tex` and `test-pages-classic.tex`, with their visual baselines; the classic page cases of `build.lua`, for either load order | `slice-paideia` |
| `skin-tables` | `scholia-classic` | skins | table form, for the grading tables, the competency grid and the resource index; resource-index banner | `grading/scholia-grading.sty:68-78`, `:209-236`; `summary/scholia-summary.sty:16-39`, `:64-224` | `scholia-classic/skins/scholia-classic-tables.tex` | to add: grading and summary fixtures | `slice-paideia` |
| `skin-numbering` | `scholia-classic` | skins | squared, circled and lettered markers; shaded statement | `numbering/scholia-numbering.sty:42-48`, `:164-172`; `exercises/scholia-exercises.sty:373-384` | `scholia-classic/skins/scholia-classic-numbering.tex` | to add: numbering fixture | `slice-paideia` |
| `skin-disclosure` | `scholia-classic` | skins | placeholders: dotted line, dots, blank line | `base/scholia-text.sty:46-58` | `scholia-classic/skins/scholia-classic-disclosure.tex` | to add: disclosure fixture | `slice-paideia` |
| `skin-exercises` | `scholia-classic` | skins | column rule and separation of the exercise group; fonts of hints; difficulty stars | `exercises/scholia-exercises.sty:58-67`, `:254-283` | `scholia-classic/skins/scholia-classic-exercises.tex` | to add: exercise fixture | `slice-paideia` |
| `paideia-entry` | `paideia` | core | loading of `scholia`, the teaching features and `paideia-defaults`; the load key that omits `paideia-defaults`; `\paideiasetup`; declaration of the table form, shared by grading, the competency grid and the resource index; declaration of the adapters of `paideia` | `scholia.sty:251-277` | `paideia/paideia.sty` | `test-resources-plain.tex`, `test-resources-classic.tex`, `test-pages-plain.tex` and `test-pages-classic.tex`; the resource cases of `build.lua`, for the load key; the page cases of `build.lua`, whose page style shows that the core loads the article adapter | `slice-paideia` |
| `paideia-resources` | `paideia` | features | resource-type registry; `\paideiaDeclareResourceType`; the form `resource tag`, and `\paideiaresource`, which draws it for every resource type and replaces the labels and `\summaryRef`; the resource index | `labels/scholia-labels.sty`; `summary/scholia-summary.sty:47-57`, `:137-140`, `:159-224` | `paideia/paideia-resources.sty` | `test-resources-plain.tex`, `test-resources-classic.tex` and the resource cases of `build.lua`; `test-typedpages.tex` | `slice-paideia` |
| `paideia-defaults` | `paideia`, `paideia-defaults` | features | the eleven resource-type entries, with `knowledge` in place of `notion` and `selfcheck` in place of `autocheck`; the competency grid on the table form | `typedpages/scholia-typedpages-types.sty:52-62`; `summary/scholia-summary.sty:71-123` | `paideia/paideia-defaults.sty` | `test-resources-plain.tex`, `test-resources-classic.tex`, `test-typedpagefull.tex`, `test-pages-plain.tex`, `test-pages-classic.tex` and `test-typedpages.tex`; to add: summary fixture | `slice-paideia` |
| `paideia-strings` | `paideia` | features | teaching strings in English and French | exercise, grading, typed-page and summary groups, and the `approach` string, of `i18n/strings-*.tex` | `paideia/i18n/paideia-strings-*.tex` | the string parity check of `build.lua` | `slice-paideia` |
| `paideia-pages` | `paideia` | features | the environment `typedpage` and its keys `type`, `reference`, `chapter`, `frame`, `rules` and `headings`, with the portable key `title`; the metadata keys `author` and `year`; the page state and the relative page number, which the adapters read; the hook `paideia/typedpage`; the forms typed-page frame and banner | `typedpages/scholia-typedpages-framework.sty:32-91`, `:233-260`, `:288-310`; `typedpages/scholia-typedpages-types.sty:85-109` | `paideia/paideia-pages.sty` | the page cases of `build.lua`, for the keys, the metadata, the French strings and the errors; `test-typedpagefull.tex`, `test-pages-plain.tex` and `test-pages-classic.tex` | `slice-paideia` |
| `paideia-exercises` | `paideia` | features | the roles `exercise` (explicit name `exercise`, keys `kind` and `level`) and `solution` (explicit name `solution`), declared in the block-role registry; the role `approach` with its counter, replacing `\approachHint`; the environment `hint`; the exercise group | `exercises/scholia-exercises.sty:49-363`; `callouts/scholia-callouts-types.sty:222-253` | `paideia/paideia-exercises.sty` | to add: exercise fixture with every kind, with and without a level | `slice-paideia` |
| `paideia-numbering` | `paideia` | features | the item mechanism with a `marker` key and reset relations; `\paideiaDeclareItem`; the items `question` and `subquestion`, with a renaming key; the item-marker form; the key `statement` of the item `question` | `numbering/scholia-numbering.sty:34-280`; `exercises/scholia-exercises.sty:244-252`, `:375-384` | `paideia/paideia-numbering.sty` | to add: numbering fixture | `slice-paideia` |
| `paideia-grading` | `paideia` | features | the role `grade`, declared in the block-role registry; the inline points mark; grading commands; point arithmetic | `grading/scholia-grading.sty:55-295` | `paideia/paideia-grading.sty` | to add: grading fixture | `slice-paideia` |
| `paideia-disclosure` | `paideia` | features | the disclosure command and its `policy` and placeholder keys; the document-level `policy` default and the reading of `\ForceSolutions`; `\dotsBlank`; the disclosure-placeholder form | `base/scholia-text.sty:46-62`; `exercises/scholia-exercises.sty:19-29` | `paideia/paideia-disclosure.sty` | to add: disclosure fixture for both adapters | `slice-paideia` |
| `paideia-courses` | `paideia`, `paideia-courses` | features | course sequence declared on the sequence module, loaded on request | `progression/scholia-progression.sty:33-89` | `paideia/paideia-courses.sty` | to add: sequence fixture for both adapters | `slice-paideia` |
| `paideia-plain` | `paideia` | skins | plain skins of the resource tag, the typed-page frame and banner, the table, the item marker and the disclosure placeholder, without a box engine, TikZ or icons | none | `paideia/skins/paideia-plain.tex` | `test-resources-plain.tex` and `test-pages-plain.tex` and their visual baselines; to add: teaching fixture without a look | `slice-paideia` |
| `paideia-article` | `paideia` | adapters | page style of typed pages, set in the hook `paideia/typedpage` | `typedpages/scholia-typedpages-framework.sty:193-223`, `:240`, `:301-307` | `paideia/adapters/paideia-article.sty` | `test-typedpagefull.tex`, `test-pages-plain.tex` and `test-pages-classic.tex` and their visual baselines; the page cases of `build.lua` | `slice-paideia` |

## Owners outside the repository

These functionalities leave the repository. The [source boundary](source-boundary.md#^owners) names each owner.

| Functionality | Current source | Owner |
| --- | --- | --- |
| sans family, line stretch, paragraph spacing, itemize labels, link colours | `base/scholia-style.sty:14-57` | consumer preamble |
| look of section titles: fonts, sizes and spacing | `base/scholia-article.sty:24-40`, `:51-53` | consumer preamble |
| page geometry; section numbering and its label format | `base/scholia-article.sty:14-17`, `:43-48` | consumer preamble |
| `\code`, listing styles and code colours | `base/scholia-code.sty` | consumer preamble |
| `\StackRel` | `math/scholia-math.sty:14-28` of the last release | consumer preamble |
| item names `step`, `\q`, `\subq`, `\s`, `\exstep` and the counter `stepnum` | `numbering/scholia-numbering.sty:258-268`, `:279-280`; `exercises/scholia-exercises.sty:247-252` | consumer preamble, declared on the item mechanism of `paideia` |
| `\bottomtext` | `beamer/scholia-utilities.sty:42` | consumer preamble |
| text highlighting | `base/scholia-text.sty:28-32` | `soul`, through `\hl` |
| `\tikzmarknode` | `math/scholia-math.sty:36-39` of the last release | the TikZ library `tikzmark` |
| headline modes: banner, progress bar, underlined frame title, their keys and the mode applied at load | `beamer/scholia-headline.sty:53-241`, except `\setobjective` and the two primitives of `semeia` | the outer theme of SlateFlow, in its repository |
| deck look: Beamer theme, fonts, colours and templates | `base/scholia-beamer.sty:19-40` | the plain colour theme and the plain font theme of SlateFlow |
| title background | `beamer/scholia-utilities.sty:25-31` | SlateFlow |

The card style of SlateFlow never enters this repository: the repository of SlateFlow holds it, without a bridge to `scholia`. The bridge that registers the card as a skin belongs to the consumer, as the [dependency criterion](source-boundary.md#^dependency-direction) states.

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
| `minimalist-bi-arrow-horizontal` | maintained documents |
| `minimalist-down-arrow` | maintained documents |
| `minimalist-down-arrow-outline` | maintained documents |
| `minimalist-observation` | maintained documents |
| `minimalist-paper-1` | maintained documents |
| `minimalist-right-curve-arrow` | maintained documents |
| `clipboard-check` | resource type `summary`; grading title |
| `compass` | resource type `method` |
| `file-stack` | resource type `diagnostic` |
| `flag` | resource type `assessment` |
| `library-big` | resource type `knowledge`, formerly `notion` |
| `list-checks` | resource type `selfcheck`, formerly `autocheck` |
| `map-pin-check` | exercise kind `semiguided` |
| `map-pin-pen` | exercise kind `autonomous`; solution block |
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

The SVG files are drawing sources, and `build.lua` excludes them from distribution. Each SVG file follows its PDF file. The 28 sources of retained icons sit in `semeia/svg/`, outside the folder of the PDF files, because `tdsdirs` installs a folder with all its subfolders. The 39 sources in `icons/svg/` are deleted. Seven retained PDF files, all named `minimalist-*`, have no SVG source.

## Strings

Each package owns its string table. The following table assigns each group of strings in `i18n/strings-en.tex` to its target, and `i18n/strings-fr.tex` holds the same keys. A string that no code reads today persists only where a target unit reads it.

| Group and keys | Reader today | Target |
| --- | --- | --- |
| `callout`: `attention`, `definition`, `notations`, `proposition`, `proof`, `remark`, `question`, `summary`, `objective`, `fail`, `instructions` | none; the plain skins of the target print them | label strings of the roles of `scholia` and `scholia-math` in `scholia-strings`; the role entry reads them |
| `callout`: `method`, `example` | `\methodHint`; `exampleillustration` | label strings of the roles `method` and `example` in `scholia-strings`; `paideia` reads `method` from there |
| `callout`: `approach` | `\approachHint` | `paideia-strings` |
| `callout`: `hint` | none; only a comment names it (`base/scholia-factories.sty:138`) | deleted |
| `exo`: `label`, `hint` | exercise titles; `hint` | `paideia-strings` |
| `exo`: `further` | `furtherreading` | deleted with `furtherreading` |
| `exo`: `correction` | none | label string of the role `solution` in `paideia-strings` |
| `exo`: `guided`, `semiguided`, `autonomous`, `modeling` | none | deleted; the exercise title omits its kind |
| `bareme`: `label`, `points`, `total`, `question`, `criteria` | `gradebox`, `\gradetotal`, `graderubric` | `paideia-strings`; `label` becomes the label string of the role `grade` |
| `bareme`: `criterion`, `description`, `totalgrade`, `pointsuffix` | `gradetable`, `gradesummary` and the tracked points, all deleted | deleted |
| `bareme`: `competency`, `exercise`, `pointsingular`, `resources` | none | deleted |
| `typedpage`: type names, `refprefix`, `page` | typed pages | `paideia-strings`, with the key `notion` renamed `knowledge`, the key `autocheck` renamed `selfcheck`, and the labels "Student Diagnostic" and "Diagnostic individuel" for the type `diagnostic` |
| `typedpage`: `of` | none | deleted |
| `sommaire`: `competency`, `resources`, `reference`, `title` | summary tables | `paideia-strings` |
| `progression`: `session`; `num`: `step`, `question`; `meta`: `chapter`, `author`, `year`, `class` | none | deleted |

^strings

The role `idea` has no string today, and task `slice-blocks` adds it to `scholia-strings`. The sequence frame title, the literal `Outline` (`progression/scholia-outline.sty:90`), leaves with `\outlineFrame`, whose rewrite writes the title into each frame.

## Load-time options

The [flag map](source-boundary.md#^flag-map) states the replacement of each former option. The following units read the replacements:

| Replacement | Reading unit |
| --- | --- |
| language detection and the key `strings/language` | `core-strings` |
| the document-level default of the disclosure `policy` key, and a predefined `\ForceSolutions` | `paideia-disclosure` |
| the key `policy` of the disclosure command | `paideia-disclosure` |
| loading of the adapters declared for the loaded class | `core-registry` |

^load-time-options
