# Source inventory

This inventory assigns each file of the former source tree to its replacement, or to deletion, and records the former source and the task of each target unit. The target record `tests/targets.yaml` of each package assigns each production file of the package to one target unit. The former source tree left the repository in the task `deletions`. Commit `3d2eaf9` is the last one that holds this tree. Each former file and each line range without a commit refers to that commit. The [source boundary](source-boundary.md) fixes the owners, the packages, the modules and the layers. The [public-surface inventory](public-surface-inventory.md) assigns each exported name.

## Former TeX source

Each row names the former file, its contents and the destination of each part. A target in code font is a target unit of the next section. Three other destinations occur: an owner outside the repository, an owner in another package, and deletion.

In the coverage column, a fixture *exercises* a file when it calls an interface of the file. A fixture only *loads* a file when the file is compiled without any call.

| Former file | Content | Targets | Task | Coverage | Action |
| --- | --- | --- | --- | --- | --- |
| `scholia.sty` | entry point; load-time options (`:45-68`); base-path probe and `\input@path` edit (`:94-117`); class detection (`:125`); package imports (`:138-210`); saved Beamer `enumerate` (`:192-200`); string-file choice (`:217-223`); module loading by path (`:226-277`) | `scholia-entry`; `core-registry` (adapter registry); `core-strings`; `paideia-entry` (loading of teaching modules); deleted: options, path probe, `enumitem` and saved `enumerate` | `core`; `slice-blocks`; `slice-paideia`; `deletions` | exercised by every fixture except `test-semeia.tex`, and by the installed-use smoke test | reduce to an entry that loads `scholia-core`, `scholia-blocks` and `scholia-plain` by module name; move each import to the unit that uses it; delete the options as the [flag map](source-boundary.md#^flag-map) states |
| `base/scholia-article.sty` | page geometry (`:14-17`); section formats and numbering (`:24-53`) | section formats, page geometry and section numbering: consumer preamble | `deletions` | loaded by the four article fixtures | delete from `scholia` |
| `base/scholia-boxes.sty` | inline frame style and `\inlineframebox` (`:35-64`); `\annotationBox` (`:76-80`) | inline frame: `skin-tag`; `\annotationBox`: deleted | `slice-blocks`; `deletions` | exercised through `\summaryRef` by `test-typedpages.tex` and `test-noicons.tex` | move the drawing into the tag skin of `scholia-classic` |
| `base/scholia-code.sty` | code colours (`:14-21`, `:99`); listing styles and environments (`:29-101`); `\code` (`:113`) | consumer preamble | `deletions` | loaded by every fixture; no interface exercised | delete; this deletion also removes the `listings` dependency |
| `base/scholia-colors.sty` | resource-type colours (`:21-31`); block-role colours (`:34-44`); highlight, summary, idea and hide colours (`:47-60`) | role and resource-type colours: `classic-palette`; highlight and hide colours: deleted | `slice-blocks`; `slice-paideia`; `deletions` | exercised by every rendered role | move the values into `scholia-classic`; derive the public names from the entries of each registry |
| `base/scholia-factories.sty` | blank tests (`:32-42`); label factory (`:58-64`); `box icon` key and its resolver (`:95-109`); callout factory (`:111-126`); unused hint factory (`:141-147`) | blank tests: deleted, each caller rewritten to the kernel's `\IfBlankTF` or `\ifdefempty` of `etoolbox` in the slice that moves it; factories: `blocks-grammar`; `box icon`: `core-keys`; hint factory: deleted | `core`; `slice-blocks` | callout factory exercised by `test-noicons.tex`; label factory not exercised | replace both factories with the declaration command |
| `base/scholia-graphics.sty` | loading of `semeia-icons` and `semeia-shapes` (`:16-17`); icon constants (`:25-30`); `\scholiaicon` and its keys, which draw through `\semeiaicon` in the colour in force or in the colour of the icon table (`:49-153`); `\scholiaArrow`, which draws `\semeiaarrow` (`:164`) | icon constants: `classic-entry`; `\scholiaicon`, its keys and `\scholiaArrow`: deleted, and the rewrite carries their uses to `\semeiaicon` and `\semeiaarrow` | `slice-blocks`; `rewrites`; `deletions` | `\scholiaicon` exercised in icon-free mode by both `noicons` fixtures; with icons, through callouts and cards; `\scholiaArrow` exercised by `test-labels.tex` | move the icon constants to `scholia-classic`; delete the file after the rewrite |
| `base/scholia-layout.sty` | `\chapterBlock`, `\sectionBlock`, `\notionLine` (`:28-56`) | deleted | `deletions` | loaded only | delete; no known use |
| `base/scholia-style.sty` | sans family, line stretch, paragraph spacing, itemize labels, link colours (`:14-57`) | consumer preamble | `deletions` | loaded by every fixture | delete from `scholia`; `scholia` stops loading `enumitem`, `setspace` and `hyperref` for it |
| `base/scholia-text.sty` | `\highlight` and its global `soul` settings (`:28-32`); blanks (`:46-58`); solution blanks reading `\ifsolutions` (`:61-62`) | `\highlight`: `soul`, through `\hl`; the blanks and the solution blanks: the disclosure command `\answer` of `paideia-disclosure`, whose placeholders `paideia-plain` and `skin-disclosure` draw; `\dotsBlank`: rewritten as `\answer[placeholder=dots, count=<n>, policy=blank]{}` | `slice-paideia`; `deletions` | loaded only | move the solution blanks into the disclosure command; after this move, no base file depends on the exercise module |
| `beamer/scholia-utilities.sty` | `\bottomtext` (`:22`); `\fadedoval`, which draws `\semeiahalo` (`:45`) | `\bottomtext`: consumer preamble; `\fadedoval`: deleted, and the rewrite carries its uses to `\semeiahalo` | `rewrites`; `deletions` | loaded by the Beamer fixtures without a call | rewrite the uses of `\fadedoval`; remove `\bottomtext` from `scholia` |
| `callouts/scholia-callouts-framework.sty` | title composition (`:14-32`); unused node title (`:46-62`); TikZ node styles (`:74-92`); title-bar and title-only styles (`:116-179`); `centered` key (`:204-206`); mark helper (`:217-225`) | title composition and mark helper: `blocks-grammar`; styles: `skin-titlebar` and `skin-mark`; `centered`: deleted, rewritten to a portable title-alignment key of `core-keys`; node title and TikZ styles: deleted | `slice-blocks`; `deletions` | marks not exercised since the fixtures of the interactive module were removed; boxes exercised by `test-noicons.tex` | move geometry into skins; the skin places the title slots |
| `callouts/scholia-callouts-types.sty` | role icons (`:23-35`); eleven role declarations (`:51-61`); summary, proof and example variants (`:73-158`, `:188-206`); `methodconcise` (`:106-108`); unused concise factory (`:164-180`); hints (`:222-253`); TikZ aliases (`:266-298`) | the neutral roles, with `summary`, `example`, `objective`, `instruction` and `error`: `blocks-roles`; the roles `definition`, `theorem`, `notation` and `proof`: `math-roles`; icon names: the entries of each role unit; icon files: `semeia-icons`; variant geometry: `skin-outlined` for the summary box and mark, `skin-attached` and `skin-mark` for the proof box and mark, `skin-caption` for the example; `methodconcise` layout: `skin-titlebar`, as the variant without a title row; hints: `paideia-exercises` and `skin-run-in`; concise factory and TikZ aliases: deleted | `slice-blocks`; `slice-paideia`; `deletions` | `methodbox`, `definitionbox`, `tipbox`, `methodmark`, `definitionmark` exercised; the other roles not exercised | declare each role once on the grammar; keep per-role geometry as data of the skins |
| `cards/scholia-cards-framework.sty` | card keys and defaults (`:52-93`); `cardbox` drawing, with the icon badge of `semeia-shapes` (`:105-153`); `\NewScholiaCardType` (`:171-177`) | drawing: `skin-card`; semantic keys: `core-keys`; `cardbox`, `\NewScholiaCardType` and visual keys: deleted | `slice-blocks`; `deletions` | exercised by `test-noicons.tex` | make the card a skin; `card` stops being a feature |
| `cards/scholia-cards-types.sty` | `ideacard` preset (`:27`) | role `idea` and its icon name: `blocks-roles`; icon file: `semeia-icons` | `slice-blocks` | not exercised | declare the role `idea`, to which `scholia-classic` assigns the card skin |
| `typedpages/scholia-typedpages-framework.sty` | `\Author`, `\Year` (`:32-33`); current-page state (`:35-41`); type registry (`:60-69`); relative page counter (`:79-91`); banner, with the icon badge of `semeia-shapes` (`:107-190`); typed-page style (`:193-223`); `\newTypedPage`, label, reference (`:233-260`); full-page frame (`:288-376`) | registry: `paideia-resources`; state, counter and commands: `paideia-pages`; banner and frame: `skin-pages` and `paideia-plain`; page style: `paideia-article` | `slice-paideia` | exercised by `test-typedpages.tex` and `test-noicons.tex`; frame not exercised | move the page style with its current rendering; delete `\typedPageRef` |
| `typedpages/scholia-typedpages-types.sty` | type icons (`:24-34`); type entries (`:52-62`); `summarypage`, `keypointpage` (`:85-109`) | entries: `paideia-defaults`, with `notion` renamed `knowledge` and `autocheck` renamed `selfcheck`; icon names: the entries of `paideia-defaults`; icon files: `semeia-icons`; page environments: `paideia-pages` | `slice-paideia` | entries exercised by `test-typedpages.tex`; page environments not exercised | declare the eleven resource types in the default module of `paideia` |
| `labels/scholia-labels.sty` | ten label declarations (`:35-44`) | `paideia-resources` (`\paideiaresource`, the tag form of every resource type) | `slice-paideia` | not exercised | replace the ten commands with one command that reads the resource-type registry |
| `exercises/scholia-exercises.sty` | solutions state (`:19-29`); exercise counter, title, stars, colour, icons (`:49-89`); four styles and environments (`:92-233`); steps (`:244-252`); `hint`, `furtherreading` (`:254-260`); two-column layout (`:271-299`); correction (`:309-363`); `\qstatement` (`:373-384`) | solutions state: `paideia-disclosure`; the roles `exercise`, `solution` and `hint`, the column layout: `paideia-exercises`; frame and heading of the exercise, difficulty stars: `skin-exercises`; hint fonts: `skin-run-in`; column gap and rule: `skin-columns`; `\qstatement` and the letter marker of the steps: `paideia-numbering`; the name `\exstep`: consumer preamble; colours: `classic-palette`; icon names: the entries of `paideia-exercises`; icon files: `semeia-icons` | `slice-paideia`; `deletions` | `exauto` exercised by `test-exercises.tex`; `exguided` by `test-noicons.tex` | replace four environments with the role `exercise`, keyed by `kind` and `level`; replace `extwocol` with the column layout `incolumns`, which sets any content in columns; declare `multicol` and `multicolrule` |
| `grading/scholia-grading.sty` | colour, icon, title prefix (`:14-22`); box style and `gradebox` (`:34-66`); items, tables, inline points (`:68-150`); `gradesummary` (`:160-191`); rubric and its rows (`:209-265`); tracked points (`:273-295`) | the role `grade`, the inline points mark and the persisting commands: `paideia-grading`; scale and rubric tables: `skin-tables`; grade-box frame and points: `skin-grading`; duplicates and unused commands: deleted | `slice-paideia`; `deletions` | loaded only | delete the three duplicate definitions and the tracked points; move the tables into the skin |
| `numbering/scholia-numbering.sty` | squared items and marks (`:34-150`); circled items and marks (`:160-248`); aliases and `stepnum` (`:258-280`) | mechanism and the items `question` and `subquestion`: `paideia-numbering`; markers: `skin-numbering` and `paideia-plain`; base names: deleted; the item `step`, the aliases and `stepnum`: consumer preamble | `slice-paideia`; `deletions` | loaded only; the fourth page of `test-exercises-classic.tex` reproduces its circled and squared items | merge both systems into one mechanism with a `marker` key and reset relations |
| `summary/scholia-summary.sty` | theme values (`:16-39`); bridge to the type registry (`:47-57`); check marks (`:64-65`); summary table and rows (`:71-123`); `\summaryRef` (`:137-140`); index table and entries, with the icon badge of `semeia-shapes` (`:159-224`) | competency grid: `paideia-competencies`; resource index and `\summaryRef`: `paideia-resources`; theme values, tables and index banner: `skin-tables`; row colours, the unchecked row and the header row of the index: deleted | `slice-paideia` | `indexTypeTable`, `\indexEntry`, `\summaryRef` exercised by `test-typedpages.tex` and `test-noicons.tex` | read the resource-type registry directly; move table colours into the skin |
| `progression/scholia-outline.sty` | outline keys (`:72-96`); steps and arrows (`:103-153`); TikZ styles and drawing (`:160-281`); `\outlineFrame` (`:286-292`) | data model: `sequence-model`; diagram drawing: `skin-sequence-diagram`; frame: deleted, rewritten to a frame that holds `\scholiasequence` | `slice-sequence`; `deletions` | loaded by the Beamer fixtures only | make the model class-independent; move positions and paths into the group `engine/tikz`; declare `arrows.meta` in `scholia-classic` |
| `progression/scholia-progression.sty` | session styles, on the circled number of `semeia-shapes` (`:16-27`); `\sessionItem`, `sessionList` (`:33-89`); loading of the outline (`:93`) | course sequence: the sequence `course`, declared by each deck on `scholia-sequence`; list drawing: `skin-sequence-list` | `slice-sequence`; `slice-paideia` | loaded by the Beamer fixtures only | declare the course sequence on the sequence module |
| `interactive/scholia-interactive.sty` | reveal through optional content groups (`:57-263`); overlay reveal `\Hide` (`:284-294`); unimplemented global commands (`:304-321`) | deleted, with the overlay behavior of `\Hide`, which no maintained document uses | `deletions` | not exercised: the disclosure fixtures `test-disclosure-classic.tex` and `test-disclosure-plain.tex` replace its fixtures | delete the module; the disclosure command takes a `policy` key |
| `i18n/strings-en.tex` | 61 strings in eight groups; 29 have no reader | `scholia-strings`; `paideia-strings`; deleted, as the [string table](#^strings) assigns | `slice-blocks`; `slice-paideia`; `deletions` | read by every English fixture | split the table by package; select it through `core-strings` |
| `i18n/strings-fr.tex` | the same keys in French | as for `i18n/strings-en.tex` | `slice-blocks`; `slice-paideia`; `deletions` | read by both interactive fixtures | as for `i18n/strings-en.tex`; keep both tables at the same key set |

## Target units

Each row names one target unit, the former source of its contents and the task that built it. The target record of the package of a unit holds the present state of the unit: its module, its layer, its contents and its paths.

Every module file is loaded by its bare name, such as `scholia-core`, as the [delivery gate](source-boundary.md#^delivery-gate) requires. The former loading by path, such as `\RequirePackage{base/scholia-colors}` (`scholia.sty:226`), registered the name `base/scholia-colors` instead.

| Target identifier | Former source | Task |
| --- | --- | --- |
| `semeia-base` | `semeia/src/semeia-base.tex` | `slice-semeia` |
| `semeia-icons` | `semeia/src/semeia-icons.sty`; `semeia/src/icons/`; `semeia/svg/` | `slice-semeia` |
| `semeia-shapes` | `semeia/src/semeia-shapes.sty`, with which every former copy in Scholia now draws; `\diakosmosTaperArrow` of `diakosmos-tikz`, outside this repository, until Diakosmos draws the `pic` | `slice-semeia` |
| `scholia-entry` | `scholia.sty` | `deletions` |
| `core-registry` | `scholia.sty:125` | `core` |
| `core-keys` | key families of six files; `base/scholia-factories.sty:95-109`; `callouts/scholia-callouts-framework.sty:204-206` | `core` |
| `core-strings` | `scholia.sty:75-79`, `:217-223` | `core` |
| `core-skin-interface` | none | `core` |
| `blocks-grammar` | `base/scholia-factories.sty:58-126`; `callouts/scholia-callouts-framework.sty:14-32`, `:217-225`; `cards/scholia-cards-framework.sty:171-177` | `slice-blocks` |
| `blocks-roles` | `callouts/scholia-callouts-types.sty:51-61`, `:73-101`, `:188-206`; `cards/scholia-cards-types.sty:27` | `slice-blocks` |
| `math-roles` | `callouts/scholia-callouts-types.sty:51-61`, `:114-158` | `slice-blocks` |
| `scholia-plain` | none | `slice-blocks` |
| `scholia-strings` | the group `callout` of `i18n/strings-*.tex` | `slice-blocks` |
| `sequence-model` | `progression/scholia-outline.sty:72-153`; `progression/scholia-progression.sty:33-89` | `slice-sequence` |
| `sequence-plain` | none | `slice-sequence` |
| `classic-entry` | `scholia.sty:165-171`; `base/scholia-graphics.sty:25-30` | `slice-blocks` |
| `classic-palette` | `base/scholia-colors.sty:21-44`, `:52-55`; `base/scholia-graphics.sty:94`; `exercises/scholia-exercises.sty:69`, `:373`; `grading/scholia-grading.sty:14` | `slice-blocks` |
| `skin-titlebar` | `callouts/scholia-callouts-framework.sty:116-134` | `slice-blocks` |
| `skin-attached` | `callouts/scholia-callouts-types.sty:114-135` | `slice-blocks` |
| `skin-card` | `cards/scholia-cards-framework.sty:105-153` | `slice-blocks` |
| `skin-mark` | `callouts/scholia-callouts-framework.sty:151-179`; `callouts/scholia-callouts-types.sty:138-158` | `slice-blocks` |
| `skin-outlined` | `callouts/scholia-callouts-types.sty:73-101` | `slice-blocks` |
| `skin-caption` | `callouts/scholia-callouts-types.sty:188-206` | `slice-blocks` |
| `skin-tag` | `base/scholia-boxes.sty:35-64` | `slice-blocks` |
| `skin-run-in` | `callouts/scholia-callouts-types.sty:222-253`; `exercises/scholia-exercises.sty:254-256` | `slice-paideia` |
| `skin-sequence-list` | `progression/scholia-progression.sty:16-65` | `slice-sequence` |
| `skin-sequence-diagram` | `progression/scholia-outline.sty:160-281` | `slice-sequence` |
| `skin-pages` | `typedpages/scholia-typedpages-framework.sty:107-190`, `:311-372`; `base/scholia-graphics.sty:76-95` | `slice-paideia` |
| `skin-tables` | `grading/scholia-grading.sty:68-78`, `:209-236`; `summary/scholia-summary.sty:16-39`, `:64-224` | `slice-paideia` |
| `skin-grading` | `grading/scholia-grading.sty:14-22`, `:34-66`, `:144-150` | `slice-paideia` |
| `skin-numbering` | `numbering/scholia-numbering.sty:42-48`, `:164-172`; `exercises/scholia-exercises.sty:373-384` | `slice-paideia` |
| `skin-disclosure` | `base/scholia-text.sty:46-58` | `slice-paideia` |
| `skin-exercises` | `exercises/scholia-exercises.sty:52-67`, `:76-135`, `:254-260`, `:309-342` | `slice-paideia` |
| `skin-columns` | `exercises/scholia-exercises.sty:271-299` | `slice-paideia` |
| `paideia-entry` | `scholia.sty:251-277` | `slice-paideia` |
| `paideia-resources` | `labels/scholia-labels.sty`; `summary/scholia-summary.sty:47-57`, `:137-140`, `:159-224` | `slice-paideia` |
| `paideia-defaults` | `typedpages/scholia-typedpages-types.sty:52-62` | `slice-paideia` |
| `paideia-strings` | exercise, grading, typed-page and summary groups, and the `approach` and `hint` strings, of `i18n/strings-*.tex` | `slice-paideia` |
| `paideia-pages` | `typedpages/scholia-typedpages-framework.sty:32-91`, `:233-260`, `:288-310`; `typedpages/scholia-typedpages-types.sty:85-109` | `slice-paideia` |
| `paideia-exercises` | `exercises/scholia-exercises.sty:49-363`; `callouts/scholia-callouts-types.sty:222-253` | `slice-paideia` |
| `paideia-numbering` | `numbering/scholia-numbering.sty:34-280`; `exercises/scholia-exercises.sty:244-252`, `:375-384` | `slice-paideia` |
| `paideia-grading` | `grading/scholia-grading.sty:55-295` | `slice-paideia` |
| `paideia-competencies` | `summary/scholia-summary.sty:64-65`, `:71-123` | `slice-paideia` |
| `paideia-disclosure` | `base/scholia-text.sty:46-62`; `exercises/scholia-exercises.sty:19-29` | `slice-paideia` |
| `paideia-plain` | none | `slice-paideia` |
| `paideia-tables` | none | `slice-paideia` |
| `paideia-article` | `typedpages/scholia-typedpages-framework.sty:193-223`, `:240`, `:301-307` | `slice-paideia` |
| `paideia-exam` | none | `slice-paideia` |

## Owners outside the repository

These functionalities left the repository. The [source boundary](source-boundary.md#^owners) names each owner.

| Functionality | Former source | Owner |
| --- | --- | --- |
| sans family, line stretch, paragraph spacing, itemize labels, link colours | `base/scholia-style.sty:14-57` | consumer preamble |
| look of section titles: fonts, sizes and spacing | `base/scholia-article.sty:24-40`, `:51-53` | consumer preamble |
| page geometry; section numbering and its label format | `base/scholia-article.sty:14-17`, `:43-48` | consumer preamble |
| `\code`, listing styles and code colours | `base/scholia-code.sty` | consumer preamble |
| `\StackRel` | `math/scholia-math.sty:14-28` at commit `8128c09` | consumer preamble |
| item names `step`, `\q`, `\subq`, `\s`, `\exstep` and the counter `stepnum` | `numbering/scholia-numbering.sty:258-268`, `:279-280`; `exercises/scholia-exercises.sty:247-252` | consumer preamble, declared on the item mechanism of `paideia` |
| `\bottomtext` | `beamer/scholia-utilities.sty:22` | consumer preamble |
| text highlighting | `base/scholia-text.sty:28-32` | `soul`, through `\hl` |
| `\tikzmarknode` | `math/scholia-math.sty:36-39` at commit `8128c09` | the TikZ library `tikzmark` |
| headline modes: banner, progress bar, underlined frame title, their keys and the mode applied at load | `beamer/scholia-headline.sty:39-241` at commit `321166c`, except the two primitives of `semeia` | the outer theme of SlateFlow, as frame layouts |
| deck look: Beamer theme, fonts, colours and templates | `base/scholia-beamer.sty:19-40` at commit `8128c09` | the theme `SlateFlowPlain` of SlateFlow |
| title background | `beamer/scholia-utilities.sty:25-31` at commit `8128c09` | the Beamer template `background canvas` |

The card style of SlateFlow never enters this repository: the repository of SlateFlow holds it, without a bridge to `scholia`. The bridge that registers the card as a skin belongs to the consumer, as the [dependency criterion](source-boundary.md#^dependency-direction) states.

## Icon assets

A registered icon name is the interface. `semeia-icons` ships every file that has a registered name, and an entry of `scholia` or `paideia` names its icon. The default name of an icon is its file stem, so `\scholiaicon{triangle-alert.pdf}` migrates to `\semeiaicon{triangle-alert}`. The task `deletions` deleted each file without a registered name.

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

The 42 other PDF files had no reader and are deleted:

```text
activity award axis-3d binoculars blocks book-open-text boxes bring-to-front
chart-spline circle-chevron-right circle-dot circle-dot-dashed circle-pile
circle-star crosshair diameter flag-triangle-right flame flashlight haze
highlighter key key-round locate-fixed medal milestone minimalist-paper-2
minimalist-paper-3 minimalist-paper-4 mouse-pointer-click move-3d rotate-3d
scale-3d scan-eye settings shapes sparkle spotlight square-mouse-pointer
trending-up trophy zap
```

The SVG files are drawing sources, and `build.lua` excludes them from distribution. Each SVG file takes the name of its icon, without the prefix `semeia-icon-` of the PDF file. The 28 sources of retained icons sit in `semeia/svg/`, outside the folder of the PDF files, because `tdsdirs` installs a folder with all its subfolders. The 39 sources of `icons/svg/` left with the former source tree. Seven retained PDF files, all named `minimalist-*`, have no SVG source.

## Strings

Each package owns its string table. The following table assigns each group of strings in `i18n/strings-en.tex` to its target, and `i18n/strings-fr.tex` holds the same keys. A string that no former code read persists only where a target unit reads it.

| Group and keys | Former reader | Target |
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

The role `idea` had no string, and the task `slice-blocks` added it to `scholia-strings`. The sequence frame title, the literal `Outline` (`progression/scholia-outline.sty:90`), leaves with `\outlineFrame`, whose rewrite writes the title into each frame.

## Load-time options

The [flag map](source-boundary.md#^flag-map) states the replacement of each former option. The following units read the replacements:

| Replacement | Reading unit |
| --- | --- |
| language detection and the key `strings/language` | `core-strings` |
| the document-level default of the disclosure `policy` key, and a predefined `\ForceSolutions` | `paideia-disclosure` |
| the key `policy` of the disclosure command | `paideia-disclosure` |
| loading of the adapters declared for the loaded class | `core-registry` |

^load-time-options
