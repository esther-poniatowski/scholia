# Changelog of scholia

All notable changes to the package `scholia` are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/), and this package adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [0.3.0] - 2026-12-28

### Added

- The manual of `scholia`, in `docs/manual/`, which prints each example as its source, then its output without a look. It defines the terms that the manuals of `paideia` and `scholia-classic` use, and it replaces the manual of the four packages
- The module `scholia-core`, written in expl3, which loads without the other modules of Scholia:
  - `\scholiaDeclareRegistry{<registry>}{required={...}, optional={...}}` declares a registry and the properties of its entries, and `\scholiaDeclareEntry{<registry>}{<entry>}{<property>=<value>, ...}` declares or replaces an entry. A missing required property, an unknown property or an unknown registry raises an error
  - `\scholiaEntryProperty`, `\scholiaIfEntryTF` and `\scholiaMapEntries` read the entries, the last one in declaration order
  - `\scholiaDeclareAdapter{<class>}{<module>}` declares an adapter module of a package, which the core loads at the end of that package for the loaded class. The class `*` declares the fallback for a class without a module
  - `\scholiaDeclareSetup{<command>}{<package>}` declares the setup command of a package, and `\scholiaDeclareComponent{<package>}{<component>}{<key>=<default>, ...}` declares a component with its keys. Every component also accepts the eight portable keys of the core, such as `skin`, `color` and `breakable`. The core declares `\scholiasetup`
  - A setup command takes `<component>/<key>=<value>` and `<component>/engine/<engine>={...}`. `\scholiaSetKeys{<package>}{<component>}{<keys>}` applies the keys of one instance, and `\scholiaKeyValue{<key>}` and `\scholiaEngineGroup{<engine>}` read them. `\scholiaSetupValue{<package>}{<component>}{<key>}` reads a default. Any other key raises an error that names the faulty part, and at the end of the document one warning lists the engines that received a group but have no skin. `\scholiaNoteEngineGroup{<engine>}` adds to this warning the engine of a group that a package stores outside a component
  - `\scholiaDeclareStrings{<package>}{<code>}{<string>=<text>, ...}` declares the strings of a package in one language, and `\scholiaDeclareStringFiles{<package>}{<prefix>}` names the prefix of its table files. At `\begin{document}`, the core takes the language from the key `strings/language` of `\scholiasetup`, or else from `\languagename`. Aliases map the language name to a table, and `\scholiaDeclareLanguage` adds aliases. `\scholiaString{<package>}{<string>}` reads a string, and the key `strings/<string>` of a setup command overrides it. A missing language or string falls back to English with one information message
  - `\scholiaDeclareForm{<form>}{kind=<kind>, fields={...}, plain=<skin>}` declares a form, `\scholiaDeclareSkin{<skin>}{<engine>}` registers a skin and activates its engine, and `\scholiaDeclareSkinForm{<skin>}{<form>}{...}` gives the code of a skin for one form. `\scholiaDeclareTheme{<theme>}{form/<form>=<skin>, role/<role>=<skin>}` assigns skins to forms and roles, and the key `skins/theme` of `\scholiasetup` orders several themes. Without it, several themes raise an error at `\begin{document}`. `\scholiaExtendTheme{<theme>}{...}` adds assignments to a declared theme, with the same keys
  - `\scholiaSkinBegin{<form>}{<fields>}` and `\scholiaSkinEnd{<form>}` draw an environment form, and `\scholiaSkinUse{<form>}{<fields>}` draws a command form or a display form, which stands in a paragraph of its own. The skin of an instance is its key `skin`, else the skin that the first theme assigns to its role or its form, else the plain skin of the form. A skin reads the record of the instance with `\scholiaField{<field>}`. `\scholiaSkinOpen{<form>}{<fields>}` draws the opening of an environment form that no `\scholiaSkinEnd` closes, and keeps the record of the enclosing instance. A command form declared with `box=false` runs the code of its skin on the line in progress, without a box, so that the skin places its output on the line
  - A declared key whose default is `true` or `false` takes only these values, and alone it means `true`
- The module `scholia-blocks`, the block grammar, with the eleven neutral roles `error`, `example`, `idea`, `instruction`, `method`, `objective`, `question`, `remark`, `summary`, `tip` and `warning`:
  - each role has four forms: a block `\begin{<role>box}[<keys>]`, a mark `\<role>mark[<keys>]`, which stands in a paragraph of its own, an inline tag `\<role>tag[<keys>]`, and an inline badge `\<role>badge[<keys>]`, the sign of the role. Each form takes the portable keys, such as `title`, and the keys `provisional` and `number`
  - `\scholiaDeclareRole{<package>}{<role>}{icon=..., label=..., counter=...}` declares a role. A role with a counter numbers its instances, and the key `number` gives the number of one instance without stepping the counter. That instance still resets the counters placed within the counter
  - the keys `block name`, `mark name`, `tag name` and `badge name` of a role rename its forms, as in `\scholiasetup{tip/block name=astuce}`. The names are defined at the end of the preamble, and a taken name raises an error that names its renaming key
  - the key `keys` of a role declares further keys of its component, and the key `prepare` names a command that runs at each instance, after the keys and the counter. The command gives fields of the record, such as the icon or the extras, with `\scholiaBlockFields{<fields>}`
- The module `scholia-plain`, whose skins draw the block, mark, tag and badge forms without a box engine, TikZ, a colour or an icon. Each prints the label of the role and the provisional mark, from the English and French string tables of `scholia`, and the number. Every form but the badge also prints the title and the extras
- The module `scholia-math`, with the roles of mathematical exposition `definition`, `notation`, `proof` and `theorem`. Their labels enter the English and French string tables of `scholia`
- The module `scholia-sequence`, with named sequences of declared stages and links:
  - `\scholiaDeclareSequence`, `\scholiaDeclareStage` and `\scholiaDeclareLink` declare a sequence, its stages and its links
  - `\scholiasequence` draws a sequence as a list or as a diagram, with an optional current stage
  - the readers `\scholiaMapStages`, `\scholiaStageProperty`, `\scholiaStageState`, `\scholiaMapLinks` and `\scholiaLinkProperty` give a skin the stages, the links and the state of each stage
  - the plain skin draws both forms as a numbered list and sets the current stage in bold
- The command `\scholiaIfStringTF{<package>}{<string>}{<true>}{<false>}`, which tests whether a string has a text
- The command `\scholiaDeclareName{<package>}{<component>/<key>}{<kind>}{<construct>}{<code>}`, which declares a key that holds the name of an environment or of a command. The core defines the name at the end of the preamble, and raises an error for a taken name or an empty one
- The starred form `\scholiaDeclareComponent*`, which declares a group of settings without the keys common to every construct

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
- The core defines the names of the blocks under the hook label `scholia-core`, formerly `scholia-blocks`
- The package requires the LaTeX release of November 2023
- The package states its version, 0.3.0
- The package installs into `tex/latex/scholia/`; formerly the four packages installed into one tree under `tex/latex/scholia/`. Its CTAN archive holds the files that TeX reads, the manual, the README, the change log and the license
- The registered icons belong to the package `semeia`, in the files `semeia-icon-<name>.pdf`, such as `semeia-icon-goal.pdf` for the icon `goal`. A document that draws an icon with `\includegraphics` names that file, and `\includegraphics{goal}` no longer draws the icon in a document without its own figure `goal`. `\scholiaicon` accepts the file name or the icon name and draws the icon through `\semeiaicon`. `\scholiaArrow` draws `\semeiaarrow`, `\fadedoval` draws `\semeiahalo`, and the cards, typed pages, summaries and course lists draw their badges and circled numbers with `semeia-shapes`. Every page renders as before
- The icon files set no colour. `\scholiaicon` draws each icon in the colour in force, and its new key `color` overrides it. An icon in the title of a callout takes the colour of its role, and a card draws the icon of its badge in the colour of the card. The star and the outlined down arrow belong to no role and keep the colour that their files carried. Some icons change colour:
  - the icons of the callouts objective, error and instruction, of the exercise boxes and of the grading-scale boxes, formerly black, take the colour of their title
  - the cog of the proof callout takes the gray of its title, lighter than its former gray
  - the icon of a card takes the colour of the card, where it formerly took the colour of the callout role that shares the icon
  - the icon `minimalist-light-bulb` takes the colour of its role `idea` instead of its black outline and yellow fill
- The icons `minimalist-down-arrow-black` and `minimalist-down-arrow-white` are renamed `minimalist-down-arrow` and `minimalist-down-arrow-outline`, after their drawings, a filled arrow and an outlined one

### Fixed

- The stars of an exercise, and each other form drawn inside a form, take the skin of the theme when the skin of the instance does not draw them. Formerly, the document stopped with an error
- The manual loads the T1 font encoding. The manual now prints the bold italic of exercise titles and the backslash of command names without substituting a font. The title page sets the package name in small capitals, as the source intended
- The title of `excorrection` separates the exercise number from the title with an en dash, as the titles of the other exercise environments do. The title printed an em dash before
- `\scholiaArrow` with `direction=left` draws an arrow that points left, and with `direction=right` an arrow that points right. Both directions were swapped: TikZ rotates counterclockwise, and the code turned the downward arrow by 90° for `left`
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
