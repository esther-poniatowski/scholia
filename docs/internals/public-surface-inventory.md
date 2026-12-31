# Public surface inventory

Each exported interface of the former package is assigned in this inventory to its target form, to another owner, or to deletion. Each file and each line range without a commit refers to commit `3d2eaf9`, the last one in which the former source tree is present. Names containing `@` remain internal and are not listed. The defining files of these interfaces are assigned in the [source inventory](source-inventory.md).

## Reading rule

An interface is kept by the [persistence rule](source-boundary.md#^persistence-rule) of the source boundary only for three reasons. The codes below are used in the reason column of each table.

| Code | Meaning |
| --- | --- |
| `generated` | the name is produced by the declaration command from a registry entry that persists; an entry persists when at least one name produced from it meets the code `unmigratable`, `build` or `required` |
| `unmigratable` | the name is used in maintained documents, and those uses cannot be carried by a mechanical rewrite to another interface of the target design |
| `build` | the behavior is wired into a consumer's build |
| `required` | the behavior is required by another interface that persists |
| `rewrite` | the maintained uses are carried to the target form by a mechanical rewrite, and the old name is deleted |
| `moved` | the name or the behavior is assigned by the source boundary to another owner, named in the row |

The three reasons of the persistence rule are given by the codes `unmigratable`, `build` and `required`. When several codes apply, the first one in table order is given in the row. The number of uses in maintained documents is given in parentheses. This count is evidence for the code, and persistence is never decided by the count alone.

Each command that serves the documents of one consumer is assigned to the consumer's preamble by the [owners table](source-boundary.md#^owners). The same holds for a name that only selects a variant offered through a key.

Each name appears in one place. The tables of this inventory and its deletion registry are held by the data file [`rewrite-data.lua`](../../scholia/scripts/rewrite-data.lua) of the rewrite script and written here by the generator `scholia/scripts/rewrite-tables`, so a table must be edited in the data file. Every name that persists, changes form or moves to another owner is listed in the tables. Only the exact name of a target may be left open. Every name with no known use and every duplicate are listed in the [deletion registry](#^deleted-interfaces), with the replacement of each duplicate.

## Blocks of `scholia`

<!-- rewrite-tables: inventory/blocks-of-scholia -->
| Former name | Definition | Target | Reason |
| --- | --- | --- | --- |
| `warningbox`, `tipbox`, `methodbox`, `remarkbox`, `questionbox`, `objectivebox`, `errorbox`, `instructionbox` | `callouts/scholia-callouts-types.sty:51-61` | the same names, produced as `<role>box` by the declarations of the neutral roles of `scholia` | `generated` |
| `\warningmark`, `\tipmark`, `\methodmark`, `\remarkmark`, `\questionmark`, `\objectivemark`, `\errormark`, `\instructionmark` | `callouts/scholia-callouts-types.sty:51-61` | the same names, produced as `<role>mark` | `generated` |
| `definitionbox`, `notationbox`, `theorembox`, `\definitionmark`, `\notationmark`, `\theoremmark` | `callouts/scholia-callouts-types.sty:51-61` | the same names, produced by the declarations of `scholia-math` | `generated` |
| `summarybox`, `\summarymark` | `callouts/scholia-callouts-types.sty:73-101` | produced for the role `summary`; its dotted frame is reproduced by the skin assigned to the role by `scholia-classic` | `generated` |
| `proofbox`, `\proofmark` | `callouts/scholia-callouts-types.sty:114-158` | produced for the role `proof` of `scholia-math`; the attached-title skin is assigned to the role by `scholia-classic` | `generated` |
| `exampleillustration` | `callouts/scholia-callouts-types.sty:188-206` | `examplebox` of a role `example`, to which the caption skin is assigned by `scholia-classic` | `rewrite` (25) |
| `methodconcise` | `callouts/scholia-callouts-types.sty:106-108` | `methodbox` with the portable key `title row=false`, by which the title row is omitted | `rewrite` (45) |
| `ideacard` | `cards/scholia-cards-types.sty:27` | `ideabox` of a role `idea`, to which the card skin is assigned by `scholia-classic` | `rewrite` (11) |
<!-- /rewrite-tables -->

## Teaching features of `paideia`

### Resource types and labels

<!-- rewrite-tables: inventory/resource-types-and-labels -->
| Former name | Definition | Target | Reason |
| --- | --- | --- | --- |
| `\notionlabel`, `\exerciselabel`, `\solutionlabel`, `\methodlabel`, `\assessmentlabel`, `\autochecklabel`, `\keypointlabel`, `\researchlabel`, `\summarylabel`, `\diagnosticlabel`, with their starred forms | `labels/scholia-labels.sty:35-44` | `\paideiaresource{<type>}`, the tag form of the resource type of the same name, such as `\paideiaresource{knowledge}` for `\notionlabel` and `\paideiaresource{selfcheck}` for `\autochecklabel`; a starred form becomes the key `arrow` | `rewrite` (43, in five of the ten names) |
| the type key `notion`, as an argument of `\newTypedPage`, `indexTypeTable` and `\summaryRef` | `typedpages/scholia-typedpages-types.sty:52-62` | the type `knowledge` of `paideia-defaults` | `rewrite` |
| the type key `autocheck`, as an argument of `\newTypedPage`, `indexTypeTable` and `\summaryRef` | `typedpages/scholia-typedpages-types.sty:52-62` | the type `selfcheck` of `paideia-defaults` | `rewrite` |
| `\summaryRef` | `summary/scholia-summary.sty:137-140` | `\paideiaresource{<type>}` with the keys `number` and `title` | `rewrite` (23) |
<!-- /rewrite-tables -->

### Typed pages

<!-- rewrite-tables: inventory/typed-pages -->
| Former name | Definition | Target | Reason |
| --- | --- | --- | --- |
| `\newTypedPage` | `typedpages/scholia-typedpages-framework.sty:233-245` | `paideia`: the environment `typedpage` with the keys `type`, `reference`, `chapter` and `title`; each page is closed by the rewrite before the next page or the end of the document | `rewrite` (179) |
| `summarypage`, `keypointpage` | `typedpages/scholia-typedpages-types.sty:85-109` | `paideia`: the environment `typedpage` with the keys `type` and `frame`; for `summarypage`, the header and the footer are omitted by the key `headings=false`; for `keypointpage`, they are kept without rules by the key `rules=false` | `rewrite` (39, 30) |
| `\Author`, `\Year` | `typedpages/scholia-typedpages-framework.sty:32-33` | `paideia`: the keys `typedpage/author` and `typedpage/year` of `\paideiasetup`, printed in the footer | `rewrite` (261, 258) |
<!-- /rewrite-tables -->

### Exercises

<!-- rewrite-tables: inventory/exercises -->
| Former name | Definition | Target | Reason |
| --- | --- | --- | --- |
| `exauto` | `exercises/scholia-exercises.sty:198-211` | `exercisebox`, the block of the `paideia` role `exercise`; the default kind is `autonomous`, and the second optional argument becomes the key `level` | `rewrite` (442) |
| `exguided`, `exsemiguided`, `exmodel` | `exercises/scholia-exercises.sty:150-233` | `exercisebox` with `kind=guided`, `kind=semiguided` or `kind=modeling` | `rewrite` (10, 2, 8) |
| `excorrection` | `exercises/scholia-exercises.sty:344-363` | `solutionbox`, the block of the `paideia` role `solution`, labelled and numbered as the exercise; the title argument becomes the key `title`, and the optional number the key `number` | `rewrite` (74) |
| `extwocol` | `exercises/scholia-exercises.sty:285-299` | `paideia`: the column layout `incolumns`, for any content, with the keys `columns`, 2 by default, and `rule`; the argument `[separator]` becomes the key `rule` | `rewrite` (66) |
| `\methodHint`, `\approachHint` | `callouts/scholia-callouts-types.sty:222-253` | the mark form with the skin `classic-run-in` of `scholia-classic`, by which a labelled tag is drawn, followed by text in the role colour; `\methodHint{<text>}` becomes `\methodmark[skin=classic-run-in, title={<text>}]`; `\approachHint{<text>}` and its starred form become `\approachmark[title={<text>}]` of the `paideia` role `approach`, drawn by the same skin and numbered by the counter `paideia-approach`, which restarts at each exercise, each solution and each question item | `rewrite` (131, 10) |
| `\qstatement` | `exercises/scholia-exercises.sty:375-384` | `paideia`: the key `statement` of the item `question` | `rewrite` (225) |
| `hint` | `exercises/scholia-exercises.sty:254-256` | `hintbox`, the block of the `paideia` role `hint`; the bold label is run into the italic body by the skin `classic-run-in`, assigned to the role by `scholia-classic` | `rewrite` (4) |
<!-- /rewrite-tables -->

### Numbered items

<!-- rewrite-tables: inventory/numbered-items -->
| Former name | Definition | Target | Reason |
| --- | --- | --- | --- |
| `question` and `\question`; `subquestion` | `numbering/scholia-numbering.sty:273-276` | `paideia`: the item `question` and its sub-item, declared with the circled marker and a renaming key | `required` (1492, 248) |
| `scholia@circlednum`, `scholia@circledsubnum` | `numbering/scholia-numbering.sty:160-161` | the counters `paideia-question` and `paideia-subquestion` of `paideia`, in the first argument of `\setcounter`, `\addtocounter`, `\stepcounter`, `\refstepcounter`, `\value` and the commands that print a counter | `rewrite` |
| `step` and `\step` | `numbering/scholia-numbering.sty:258-259` | the consumer preamble, declared on the item mechanism of `paideia` with the squared marker | `moved` (176) |
| `\q`, `\subq`, `\s` | `numbering/scholia-numbering.sty:262`, `:279-280` | the consumer preamble, declared on the same mechanism | `moved` (151, 19, 3) |
| `\exstep` | `exercises/scholia-exercises.sty:247-252` | the consumer preamble, declared on the same mechanism with a letter marker | `moved` (9) |
| `stepnum` | `numbering/scholia-numbering.sty:267-268` | the consumer preamble, with `step` | `moved` (20) |
<!-- /rewrite-tables -->

The item `question` is read by the approach counter and by the key `statement`, so this item belongs to the package `paideia`. The items by which a counter is reset are named in the declaration of the item to which the counter belongs, so no name declared by a consumer is read by the package `paideia`.

The base environments `squareditem` and `circleditem` and their marks have no known use. Both systems are replaced by one item mechanism of the package `paideia` with a `marker` key, and each item is declared with the command `\paideiaDeclareItem`.

### Grading

<!-- rewrite-tables: inventory/grading -->
| Former name | Definition | Target | Reason |
| --- | --- | --- | --- |
| `gradebox` | `grading/scholia-grading.sty:55-65` | the same name, produced as `<role>box` for the `paideia` role `grade` | `generated` |
| `\gradeq` | `grading/scholia-grading.sty:144-146` | `paideia`: `\gradepoints{<points>}`, the command form `points` of the role `grade`; the points are placed on the line by the skin | `rewrite` (203) |
| `\gradeitem`, `\gradetotal` | `grading/scholia-grading.sty:68-78` | `paideia`: the same names; a table `scale` of one row is drawn by each command inside the grade box | `moved` |
| `graderubric`, `\gradedetailedrow`, `\gradedetailedrowlist` | `grading/scholia-grading.sty:209-236`, `:238-256` | `paideia`: the environment `rubric`, a table `rubric` whose rows are `\criterion{<label>}{<criteria>}{<points>}`; the positional widths are dropped | `rewrite` (1) |
<!-- /rewrite-tables -->

### Disclosure

<!-- rewrite-tables: inventory/disclosure -->
| Former name | Definition | Target | Reason |
| --- | --- | --- | --- |
| `\solutionBlank`, `\solutionDotsBlank` | `base/scholia-text.sty:61-62` | `\answer`, the disclosure command of `paideia`: `\answer[width=<width>]{<answer>}` and `\answer[placeholder=dots, count=<n>]{<answer>}` | `rewrite` (477, 256) |
| `\dotsBlank` | `base/scholia-text.sty:46-55` | `paideia`: `\answer[placeholder=dots, count=<n>, policy=blank]{}`, so that the dots remain when the document default is `shown` | `rewrite` (32) |
| `\ForceSolutions` | `exercises/scholia-exercises.sty:27-29` | unchanged; when the macro is defined before the end of the preamble, the policy is set to `shown` over the document-level default `disclosure/policy`, and is overridden by the key `policy` of an answer | `build` |
| `\solutionstrue` | `exercises/scholia-exercises.sty:19-24` | `\paideiasetup{disclosure/policy=shown}` | `rewrite` (6) |
<!-- /rewrite-tables -->

### Competency grids and resource index

<!-- rewrite-tables: inventory/competency-grids-and-resource-index -->
| Former name | Definition | Target | Reason |
| --- | --- | --- | --- |
| `summaryTable`, `\summarySection`, `\summaryCompetenceStar` | `summary/scholia-summary.sty:71-123` | `paideia-competencies`: the environment `competencies` on the table form; `\summarySection` becomes the group row `\competencygroup{<title>}`, and `\summaryCompetenceStar*` the row `\competency{<statement>}{<resources>}`, and an empty square is drawn in every row; the unstarred form is dropped, since it is called in no document | `rewrite` (20, 56, 237) |
| `indexTypeTable`, `\indexEntry` | `summary/scholia-summary.sty:166-224` | `paideia-resources`: the environment `resourceindex{<type>}` on the table form; `\indexEntry` becomes the row `\resource{<number>}{<title>}`; the header row of the starred form is dropped, since it is drawn in no document | `rewrite` (63, 184) |
<!-- /rewrite-tables -->

## Sequences of `scholia`

<!-- rewrite-tables: inventory/sequences-of-scholia -->
| Former name | Definition | Target | Reason |
| --- | --- | --- | --- |
| `sessionList`, `\sessionItem` | `progression/scholia-progression.sty:44-89` | `scholia-sequence`: the sequence `course`, declared by the deck with `\scholiaDeclareSequence{course}{form=list}`; `\sessionItem{<n>}{<title>}` becomes `\scholiaDeclareStage{course}{<n>}{title={<title>}}`, and `sessionList` with the current session `<n>` becomes `\scholiasequence[current=<n>]{course}`, without a current session for `0` or for a number of no declared session, and with an `\ifnum` test for a parameter; without a current session, every session is drawn in black by the classic list, and was drawn in grey by the former list; the spacing argument becomes the key `sequence/stage skip` of `\scholiaclassicsetup` | `rewrite` (37, 22) |
| `\outlineStep`, `\outlineArrow` | `progression/scholia-outline.sty:117-153` | `scholia-sequence`: `\scholiaDeclareStage` and `\scholiaDeclareLink`, each naming a sequence declared by `\scholiaDeclareSequence`; the position of a stage and the path of a link move into the group `engine/tikz`, from which each link is drawn as an arrow by the diagram skin of `scholia-classic` | `rewrite` (28, 23) |
| `\outlineRender` | `progression/scholia-outline.sty:272-281` | `scholia-sequence`: `\scholiasequence`, the class-independent command by which a declared sequence is drawn from its name; no stage is current for the index `0` or for a number of no declared step, and an `\ifnum` test is written for a parameter; without a current stage, each stage is drawn in its tint by the classic diagram, whereas every step was dimmed by the former outline for a number beyond its steps | `rewrite` (5) |
| `\outlineFrame` | `progression/scholia-outline.sty:286-292` | a Beamer frame that holds `\scholiasequence`; the current frame title is written into the frame by the rewrite | `rewrite` (13) |
| `\outlineSet` | `progression/scholia-outline.sty:96` | `\scholiaclassicsetup`, the setup command of `scholia-classic`, with the `sequence` subtree | `rewrite` (3) |
<!-- /rewrite-tables -->

## Core interfaces of `scholia`

The new interfaces of the core, defined in the source boundary, are the setup command `\scholiasetup`, the declaration command, the portable keys, the `engine/<engine>` groups and the adapter registry.

## Marks of `semeia`

These names move to the package `semeia`, which can be loaded without Scholia. The registered icon names are listed in the [source inventory](source-inventory.md#^icon-assets).

<!-- rewrite-tables: inventory/marks-of-semeia -->
| Former name | Definition | Target | Reason |
| --- | --- | --- | --- |
| `\scholiaicon` | `base/scholia-graphics.sty:126-143` | `\semeiaicon`, with a registered name; a file name is refused with an error that names `\semeiaDeclareIcon`, so each file name of the registered set is replaced with its registered name by the rewrite | `rewrite` (32) |
| `/scholia/icon`: `height` | `base/scholia-graphics.sty:61-67` | the key `height` of `\semeiaicon`, whose default is set by `\semeiasetup` | `rewrite` (8) |
| `/scholia/icon`: `color` | `base/scholia-graphics.sty:58`, defaults at `:76-95` | the key `color` of `\semeiaicon`, set to the colour drawn by the former file, black included; an icon of a block is drawn in the colour of its role | `rewrite` |
| `\scholiaArrow` | `base/scholia-graphics.sty:176` | `\semeiaarrow`, the inline arrow, with the values `left` and `right` of the key `direction` exchanged, because a right arrow was drawn by the former command for `left`, and a left arrow for `right`; the tapered arrow is a separate TikZ `pic` | `rewrite` (4) |
| `/scholia/arrow`: `direction`, `length`, `width`, `shaft`, `head`, `opacity`, `border`, `border width` | `semeia/src/semeia-shapes.sty:47-58`, the keys of `\semeiaarrow`, passed on by `\scholiaArrow` | keys of `\semeiaarrow` | `rewrite` |
| `\fadedoval` | `beamer/scholia-utilities.sty:45` | `\semeiahalo` | `rewrite` (13) |
| `/scholia/fadedoval`: `color`, `horizontal radius`, `vertical radius`, `text width`, `inner tint`, `outer tint`, `baseline skip` | `semeia/src/semeia-shapes.sty:211-220`, the keys of `\semeiahalo`, passed on by `\fadedoval` | keys of `\semeiahalo` | `rewrite` |
<!-- /rewrite-tables -->

## Interfaces that leave `scholia`

<!-- rewrite-tables: inventory/interfaces-that-leave-scholia -->
| Former name | Definition | Target | Reason |
| --- | --- | --- | --- |
| `\setobjective` | `beamer/scholia-headline.sty:40` at commit `321166c` | `\SlateFlowBannerStatement` of SlateFlow. A document that loads a package or a preamble file listed in an option of the script is skipped by the rewrite. In the migration of the first consumer, the listed file is its preamble file, in which `\setobjective` is defined on that command. | `rewrite` (59) |
| `\scholiaBeamerSetup` | `beamer/scholia-headline.sty:81` at commit `321166c` | `\SetKeys[slateflow]{layout=<layout>}`, by which a layout of the outer theme of SlateFlow is selected, and `\setbeamercolor` | `rewrite` (9) |
| `\titlebackground` | `beamer/scholia-utilities.sty:25-31` at commit `8128c09` | the Beamer template `background canvas` | `moved` (4) |
| `\bottomtext` | `beamer/scholia-utilities.sty:22` | the consumer preamble | `moved` (1) |
| `\code`; listing styles `scholiaCode`, `python`, `inlinecode` | `base/scholia-code.sty:29-113` | the consumer preamble | `moved` (550) |
| `\StackRel` | `math/scholia-math.sty:14-28` at commit `8128c09` | the consumer preamble | `moved` (8) |
| `\tikzmarknode` | `math/scholia-math.sty:36-39` at commit `8128c09` | the same command, defined by the TikZ library `tikzmark` | `moved` (7) |
| `\highlight` | `base/scholia-text.sty:28-32` | `\hl` of the package `soul` | `moved` (4) |
<!-- /rewrite-tables -->

## Keys and styles

<!-- rewrite-tables: inventory/keys-and-styles -->
| Former interface | Definition | Target | Reason |
| --- | --- | --- | --- |
| `/scholia/card`: `title` | `cards/scholia-cards-framework.sty:55` | the title slot `title` of `ideabox` | `rewrite` (11) |
| `tcolorbox` key `box icon` | `base/scholia-factories.sty:95-99` | the portable key `icon`, with a registered name | `rewrite` (3) |
| raw `tcolorbox` keys on boxes and marks | `base/scholia-factories.sty:115-122`; `callouts/scholia-callouts-framework.sty:217-225` | the group `engine/tcolorbox={…}`; a colour key that restates one base colour becomes `color` | `rewrite` |
| `tcolorbox` style `centered` | `callouts/scholia-callouts-framework.sty:204-206` | the portable key `title align=center`, read by every block skin | `rewrite` (53) |
| `/scholia/outline`: `box width`, `box height`, `box font`, `scale` | `progression/scholia-outline.sty:72-93` | the keys `stage width`, `stage height`, `stage font` and `scale` of the sequence-diagram skin, in the `sequence` subtree of the setup command of `scholia-classic` | `rewrite` (3, 3, 1, 1) |
| `/scholia/outline`: `frame title` | `progression/scholia-outline.sty:78`, `:90` | the frame title, written into the frame by the rewrite of `\outlineFrame` | `rewrite` (1) |
| `/scholia/beamer`: `headline mode` with the values `objective`, `frametitle` and `progressbar`; `frametitle underline color`; `progress color` | `beamer/scholia-headline.sty:56-66` at commit `321166c` | the option `layout` of SlateFlow with the values `banner`, `title-banner` and `progress-bar`; the Beamer colours `slateflow title rule` and `slateflow progress bar` | `rewrite` |
<!-- /rewrite-tables -->

The value `objective` of the key `headline mode` has no explicit use, because it is the default mode. The value becomes the layout `banner`, whose statement is set by the command `\SlateFlowBannerStatement`.

## Colour names

No Scholia colour is named by a maintained document, so no maintained document is broken by a renamed colour. Each role is coloured through the colour name held in its entry, and the value of that name is defined by the look `scholia-classic`. If the name is redefined by a document, the redefinition must follow the loading of the look.

<!-- rewrite-tables: inventory/colour-names -->
| Former name | Definition | Target | Reason |
| --- | --- | --- | --- |
| `scholia-warning`, `scholia-definition`, `scholia-tip`, `scholia-method`, `scholia-notation`, `scholia-theorem`, `scholia-remark`, `scholia-question`, `scholia-proof`, `scholia-objective`, `scholia-error`, `scholia-instruction` | `base/scholia-colors.sty:24`, `:34-44` | the colour names `scholia-<role>` of the role entries of `scholia` and `scholia-math` | `required` |
| `scholia-summary-light` | `base/scholia-colors.sty:52` | `scholia-summary`: the former value is taken by the colour of the role `summary`, and the light frame is drawn by the skin `classic-outlined` in the tints of that colour | `required` |
| `scholia-idea` | `base/scholia-colors.sty:55` | the colour name of the role `idea` | `required` |
| `scholia-notion`, `scholia-exercise`, `scholia-solution`, `scholia-assessment`, `scholia-autocheck`, `scholia-keypoint`, `scholia-research`, `scholia-summary`, `scholia-presentation`, `scholia-diagnostic` | `base/scholia-colors.sty:21-31` | `paideia-resource-<type>` for the resource types of `paideia-defaults`, such as `paideia-resource-method`, with `paideia-resource-knowledge` in place of `scholia-notion` and `paideia-resource-selfcheck` in place of `scholia-autocheck` | `required` |
| `codebackground`, `codebg`, `keywordcolor`, `stringcolor`, `commentcolor`, `functioncolor`, `numbercolor`, `operatorcolor`, `identifiercolor` | `base/scholia-code.sty:14-21`, `:99` | the consumer preamble, with the listing styles | `moved` |
<!-- /rewrite-tables -->

Both the role `method` and the resource type `method` were coloured by the former colour `scholia-method` (`base/scholia-colors.sty:24`). The role keeps the name, and the resource type takes the name `paideia-resource-method`, because the entries of each registry belong to that registry, and its names follow its own pattern. For the same reason, the role `exercise` takes the name `paideia-exercise`, and the resource type `exercise` takes the name `paideia-resource-exercise`.

## Load-time options

Each former load-time option is assigned to a key or to deletion in the [flag map](source-boundary.md#^flag-map). The reading unit of each replacement is named in the [source inventory](source-inventory.md#^load-time-options).

## Deleted interfaces

Every deleted name is listed in the registry, grouped by reason. Each duplicate is mapped to its replacement. The names are removed by the task `deletions`.

<!-- rewrite-tables: inventory/deleted-interfaces -->
```yaml
no_known_use:
  blocks: [cardbox, \NewScholiaCardType]
  typed_pages: [typedpagefull, \typedPageLabel, \typedPageRef]
  exercises: [furtherreading, \resetexsteps]
  numbering: [squareditem, squaredsubitem, circleditem, circledsubitem, \squaremark, \squaresubmark, \circmark, \circsubmark, substep, \subs, \thestepnum]
  grading: [gradetable, \graderow, \graderowtotal, \gradeinline, gradesummary, \resetgradepoints, \addgradepoints, \showgradetotal, \gradeitemtracked]
  disclosure: [\fillBlank, \blankLine, \hide, \hideNoUnderline, \Hide, \revealAll, \hideAll, \ifsolutions, \solutionsfalse]
  summaries: [\summaryCompetence]
  slides: [\currentobjective, \ObjectiveIconPath]
  code: [scholialisting, pythonlisting]
  layout: [\chapterBlock, \sectionBlock, \notionLine, \inlineframebox, \annotationBox]
  math: [\ReplacementArrow, ReplacementPicture]
  icon_keys: [raise, fallback]
  card_keys: [icon, color, box options, fill tint, border tint, badge tint, label fill, label border tint, badge size, badge xshift, label xshift, top padding, icon height]
  outline_keys: [arrow style, vspace top]
  beamer_keys: [objective icon, progress background color, progress thickness, show frame number]
  summary_values: [\summaryHeaderBgColor, \summaryHeaderTextColor, \summarySectionBgColor, \summarySectionFrameColor, \summaryDefaultRuleColor, \summaryRowColor]
  summary_commands: [\summarySetRowColor, \summaryResetRowColor, \summaryCheckEmpty, \summaryCheckDone]
  tcolorbox_styles: [inlineframe, callout layout, callout titleonly, exo_base, exo_guide, exo_semiguide, exo_autonome, exo_modelisation, exo_correction, bareme_box_style]
  tikz_styles: [icon, callout tikznode, example tikznode, defnode, theoremnode, warningnode, tipnode, exnode, smallexnode, session-circle-base, session-circle-current, session-circle-other, scholia outline box, scholia outline active, scholia outline neutral, scholia outline dimmed, scholia outline arrow]
  colours: [exotitle, questionenoncebg, bareme-color, scholia-highlight, scholia-hide-placeholder, scholia-hide-revealed, scholia-hide-reveal, scholia-hide-underline]
  state: [exonum, \theexonum, \currentexonum, \currentexotitle, \currentexodiff, exoitem, \exocolsep, baremePoints, \ifsummaryColoredRows, \summaryColoredRowstrue, \summaryColoredRowsfalse, \currentIndexType, \currentSession, \sessionindex, \sessioncircle, \sessiontextcolor]
duplicate_of:
  \gradesubq: \gradeq
  \gradeinlinestar: \gradeinline
  \gradecompetency: \gradedetailedrow
```
<!-- /rewrite-tables -->

^deleted-interfaces

The 86 calls of the command `\gradesubq` migrate, like those of the command `\gradeq`, to the command `\gradepoints`. The command `\gradeinline`, given as the replacement of its duplicate `\gradeinlinestar`, has no known use, so it is deleted as well. The commands `\gradedetailedrow`, `\gradedetailedrowlist` and `\gradecompetency` are carried to the command `\criterion` by the rewrite of the environment `graderubric`. The two names in the group `math` are also nonfunctional (`math/scholia-math.sty:33` at commit `8128c09`). The command `\Hide` is used by no maintained document, so its overlay behavior is deleted with it and with the option `interactive` of the [flag map](source-boundary.md#^flag-map).
