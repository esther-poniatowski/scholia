# Public surface inventory

This inventory maps every public interface to a target contract or temporary compatibility route. Names containing `@` remain internal. The [source inventory](source-inventory.md) classifies the effects of Scholia on standard LaTeX commands.

Source moves preserve every documented interface. A separate reviewed change must notify users and state the removal release before retiring an interface.

## Retained feature contracts

The target contract states what each family means and does. The neutral theme owns its rendered form. An adapter owns calls to a document-class interface.

| Family | Target contract | Coverage |
| --- | --- | --- |
| code | formats source code and selects a language | missing |
| emphasis and blanks | marks emphasis and worksheet blanks; exercises supply the solution state | missing |
| callouts | assigns semantic roles to full and compact callouts | partial |
| cards | declares card roles and their contents | cards fixture |
| typed pages | stores page roles, metadata and references | typed-page fixture |
| labels | applies shared content roles to inline labels | missing |
| exercises | controls exercise structure, steps and solutions | partial |
| grading | stores criteria and computes point totals | missing |
| numbering | advances semantic item counters | missing |
| summaries | structures summaries and reads shared content roles | partial |
| course sequence | stores the current course index and its ordered items | missing |
| outline | stores outline nodes and relations | missing |
| interaction | hides and reveals content; the adapter interprets Beamer overlay ranges for `\Hide` | article and Beamer fixtures |
| headline | stores the objective and selects a headline mode | headline fixture |
| mathematics | places one mathematical symbol over another | missing |

The following registry gives the exact names in each retained family:

```yaml
code:
  commands: [\code]
  environments: [scholialisting, pythonlisting]
  listing_styles: [scholiaCode, python, inlinecode]
emphasis_and_blanks:
  commands: [\highlight, \dotsBlank, \fillBlank, \blankLine, \solutionBlank, \solutionDotsBlank]
callouts:
  environments: [warningbox, definitionbox, tipbox, methodbox, notationbox, objectivebox, theorembox, remarkbox, errorbox, instructionbox, questionbox]
  marks: [\warningmark, \definitionmark, \tipmark, \methodmark, \notationmark, \objectivemark, \theoremmark, \remarkmark, \errormark, \instructionmark, \questionmark]
  special: [summarybox, \summarymark, methodconcise, proofbox, \proofmark, exampleillustration, \methodHint, \approachHint]
cards:
  commands: [\NewScholiaCardType]
  environments: [cardbox, ideacard]
typed_pages:
  commands: [\Author, \Year, \newTypedPage, \typedPageLabel, \typedPageRef]
  environments: [typedpagefull, summarypage, keypointpage]
labels:
  commands: [\notionlabel, \exerciselabel, \solutionlabel, \methodlabel, \assessmentlabel, \autochecklabel, \keypointlabel, \researchlabel, \summarylabel, \diagnosticlabel]
exercises:
  commands: [\resetexsteps, \exstep, \qstatement]
  environments: [exguided, exsemiguided, exauto, exmodel, hint, furtherreading, extwocol, excorrection]
grading:
  commands: [\gradeitem, \gradetotal, \graderow, \graderowtotal, \gradeinline, \gradeinlinestar, \gradeq, \gradesubq, \gradedetailedrow, \gradedetailedrowlist, \gradecompetency, \resetgradepoints, \addgradepoints, \showgradetotal, \gradeitemtracked]
  environments: [gradebox, gradetable, gradesummary, graderubric]
numbering:
  commands: [\squaremark, \squaresubmark, \circmark, \circsubmark]
  environments: [squareditem, squaredsubitem, circleditem, circledsubitem]
  compatibility_commands: [\s, \subs, \q, \subq]
  compatibility_environments: [step, substep, question, subquestion]
  compatibility_counter: [stepnum]
summaries:
  commands: [\summarySection, \summaryCompetence, \summaryCompetenceStar, \summaryRef, \indexEntry]
  environments: [summaryTable, indexTypeTable]
course_sequence:
  commands: [\currentSession, \sessionItem]
  environments: [sessionList]
outline:
  commands: [\outlineSet, \outlineStep, \outlineArrow, \outlineRender, \outlineFrame]
interaction:
  commands: [\hide, \hideNoUnderline, \Hide]
headline:
  commands: [\currentobjective, \setobjective, \scholiaBeamerSetup]
mathematics:
  commands: [\StackRel]
```

The callout factory also publishes six TikZ style aliases:

```yaml
callout_tikz_styles: [defnode, theoremnode, warningnode, tipnode, exnode, smallexnode]
```

The aliases remain available while the neutral theme takes ownership of their geometry.

## Compatibility surfaces

These interfaces expose visual inputs directly. The compatibility period continues while feature consumers move to semantic renderer contracts.

```yaml
graphics_facades: [\scholiaicon, \scholiaArrow]
box_facades: [\inlineframebox, \annotationBox]
structural_markers: [\chapterBlock, \sectionBlock, \notionLine]
beamer_utilities: [\titlebackground, \bottomtext, \fadedoval]
summary_theme_values: [\summaryHeaderBgColor, \summaryHeaderTextColor, \summarySectionBgColor, \summarySectionFrameColor, \summaryDefaultRuleColor, \summaryRowColor]
summary_theme_commands: [\summarySetRowColor, \summaryResetRowColor, \summaryCheckEmpty, \summaryCheckDone]
headline_theme_values: [\ObjectiveIconPath]
```

The graphics and box commands become facades of the neutral theme. The structural markers require a separate choice between a pedagogical contract and removal. The Beamer helper commands remain behind the Beamer adapter until a separate review settles their public status. The summary and headline values remain available until a theme configuration interface replaces them.

The generic icon filename accepted by `\scholiaicon` keeps every installed icon potentially reachable. Therefore, Scholia must settle this facade before removing any icon.

Several unprefixed names expose implementation state without a documented contract:

```yaml
exercise_state: [\ifsolutions, \solutionstrue, \solutionsfalse, \ForceSolutions, exonum, exoitem, \exocolsep, \currentexonum, \currentexotitle, \currentexodiff]
grading_state: [baremePoints]
numbering_state: [\thestepnum, stepnum]
summary_state: [\ifsummaryColoredRows, \summaryColoredRowstrue, \summaryColoredRowsfalse, \currentIndexType]
progression_state: [\sessionindex, \sessioncircle, \sessiontextcolor]
```

Task `boundary-state` must search consumers before the source split internalizes any name. An external consumer requires a separately reviewed compatibility period. `\ForceSolutions` currently selects the same feature state as the `solutions` package flag. Therefore, the split retains `\ForceSolutions`.

## Configuration and named theme surfaces

The public commands accept these named keys and styles:

```yaml
icon_keys:
  namespace: /scholia/icon
  names: [height, raise, fallback]
arrow_keys:
  namespace: /scholia/arrow
  names: [direction, length, width, shaft, head, opacity, border, border width]
card_keys:
  namespace: /scholia/card
  names: [title, icon, color, fill tint, border tint, badge tint, label fill, label border tint, badge size, badge xshift, label xshift, top padding, icon height, box options]
faded_oval_keys:
  namespace: /scholia/fadedoval
  names: [color, horizontal radius, vertical radius, text width, inner tint, outer tint, baseline skip]
headline_keys:
  namespace: /scholia/beamer
  names: [headline mode, objective icon, progress color, progress background color, progress thickness, frametitle underline color, show frame number]
outline_keys:
  namespace: /scholia/outline
  names: [box width, box height, box font, scale, frame title, arrow style, vspace top]
tikz_styles: [icon, defnode, theoremnode, warningnode, tipnode, exnode, smallexnode, callout tikznode, example tikznode, session-circle-base, session-circle-current, session-circle-other, scholia outline box, scholia outline active, scholia outline neutral, scholia outline dimmed, scholia outline arrow]
tcolorbox_keys: [box icon, centered]
tcolorbox_styles: [inlineframe, callout layout, callout titleonly, exo_base, exo_guide, exo_semiguide, exo_autonome, exo_modelisation, exo_correction, bareme_box_style]
```

Callout boxes and marks also forward raw `tcolorbox` keys. The card interface forwards raw keys through `box options`. These extension points remain available during the source split. Task `boundary-compat` must select the stable theme contracts. The same task must assign every other name a compatibility-removal schedule.

The neutral theme also publishes these color names:

```yaml
semantic_colors: [scholia-notion, scholia-exercise, scholia-solution, scholia-method, scholia-assessment, scholia-autocheck, scholia-keypoint, scholia-research, scholia-summary, scholia-presentation, scholia-diagnostic, scholia-warning, scholia-definition, scholia-tip, scholia-notation, scholia-objective, scholia-theorem, scholia-remark, scholia-error, scholia-instruction, scholia-question, scholia-proof, scholia-highlight, scholia-summary-light, scholia-idea, scholia-hide-placeholder, scholia-hide-revealed]
feature_colors: [codebackground, codebg, keywordcolor, stringcolor, commentcolor, functioncolor, numbercolor, operatorcolor, identifiercolor, exotitle, questionenoncebg, bareme-color, scholia-hide-reveal, scholia-hide-underline]
```

The source split preserves every color name. The neutral theme takes ownership of the semantic colors. Each applicable renderer in the neutral theme takes ownership of its feature colors.

## Defective or uncertain surfaces

Scholia must choose the behavior of these interfaces before their source moves:

```yaml
replacement_helpers: [\ReplacementArrow, ReplacementPicture, \tikzmarknode]
global_reveal_commands: [\revealAll, \hideAll]
factories_with_visual_inputs: [\NewScholiaCardType]
mixed_key_interfaces: [\scholiaBeamerSetup, \outlineSet]
```

The replacement helpers are incomplete or nonfunctional. First, a focused fixture must expose their current behavior. Then, a reviewed change must repair them under a mathematical contract or retire them in a breaking release.

The global reveal commands currently report that they provide no behavior. Scholia must choose one route:

- implement the behavior, then cover it with a fixture;
- retire both commands in a breaking release.

The card factory accepts raw theme values. Its facade remains available during the split. The feature must declare the role, and the neutral theme must supply the visual values.

The two key interfaces mix semantic data with visual values. Their facades remain available during the split. Feature or adapter code must accept the semantic keys. The neutral theme must accept the visual keys.

## Load-time flags

The [source-boundary flag map](source-boundary.md#^flag-map) defines all load-time flags. These inventories do not restate their semantics.
