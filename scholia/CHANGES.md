# Changelog of scholia

All notable changes to the package `scholia` are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/), and this package adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [0.4.0] - 2027-01-01

### Changed

- The states `past` and `upcoming` of a stage in a drawing of a sequence, in place of the state `other`: a stage numbered before the current stage is `past`, and a stage numbered after it is `upcoming`. When a skin tests the state `other`, it must test both new states
- The error `reader-stage` of the reader `\scholiaStageState`, raised for a name that is not a stage of the drawn sequence

## [0.3.0] - 2026-12-28

### Added

- The manual of `scholia`, in `docs/manual/`, where each example is printed as its source, then its output without a look. The terms used by the manuals of `paideia` and `scholia-classic` are defined in this manual, which replaces the manual of the four packages
- The module `scholia-core`, written in expl3, which loads without the other modules of Scholia:
  - A registry is declared with the properties of its entries by the command `\scholiaDeclareRegistry{<registry>}{required={...}, optional={...}}`, and an entry is declared or replaced by the command `\scholiaDeclareEntry{<registry>}{<entry>}{<property>=<value>, ...}`. A missing required property, an unknown property or an unknown registry raises an error
  - The entries are read by the commands `\scholiaEntryProperty`, `\scholiaIfEntryTF` and `\scholiaMapEntries`, the last one in declaration order
  - An adapter module of a package is declared by the command `\scholiaDeclareAdapter{<class>}{<module>}`, and is loaded by the core at the end of that package for the loaded class. The fallback for a class without a module is declared under the class name `*`
  - The setup command of a package is declared by the command `\scholiaDeclareSetup{<command>}{<package>}`, and a component is declared with its keys by the command `\scholiaDeclareComponent{<package>}{<component>}{<key>=<default>, ...}`. The eight portable keys of the core, such as `skin`, `color` and `breakable`, are also accepted by every component. The setup command of the package `scholia`, `\scholiasetup`, is declared by the core
  - The keys of a setup command are given as `<component>/<key>=<value>` and `<component>/engine/<engine>={...}`. The keys of one instance are applied by the command `\scholiaSetKeys{<package>}{<component>}{<keys>}`, and read by the commands `\scholiaKeyValue{<key>}` and `\scholiaEngineGroup{<engine>}`. A default is read by the command `\scholiaSetupValue{<package>}{<component>}{<key>}`. Any other key raises an error that names the faulty part, and the engines that received a group but have no skin are listed in one warning at the end of the document. The engine of a group stored by a package outside a component is added to this warning by the command `\scholiaNoteEngineGroup{<engine>}`
  - The strings of a package in one language are declared by the command `\scholiaDeclareStrings{<package>}{<code>}{<string>=<text>, ...}`, and the prefix of the table files of the package is named by the command `\scholiaDeclareStringFiles{<package>}{<prefix>}`. The language is taken by the core at `\begin{document}` from the key `strings/language` of the command `\scholiasetup`, or else from the macro `\languagename`. The language name is mapped to a table by aliases, which can be added with the command `\scholiaDeclareLanguage`. A string is read by the command `\scholiaString{<package>}{<string>}`, and can be overridden by the key `strings/<string>` of a setup command. A missing language or string falls back to English with one information message
  - A form is declared by the command `\scholiaDeclareForm{<form>}{kind=<kind>, fields={...}, plain=<skin>}`. A skin is registered, and its engine activated, by the command `\scholiaDeclareSkin{<skin>}{<engine>}`, and its code for one form is given by the command `\scholiaDeclareSkinForm{<skin>}{<form>}{...}`. Skins are assigned to forms and roles by a theme, declared by the command `\scholiaDeclareTheme{<theme>}{form/<form>=<skin>, role/<role>=<skin>}`, and several themes are ordered by the key `skins/theme` of the command `\scholiasetup`. Without that key, several themes raise an error at `\begin{document}`. Assignments are added to a declared theme, with the same keys, by the command `\scholiaExtendTheme{<theme>}{...}`
  - An environment form is drawn by the commands `\scholiaSkinBegin{<form>}{<fields>}` and `\scholiaSkinEnd{<form>}`. A command form, or a display form, which stands in a paragraph of its own, is drawn by the command `\scholiaSkinUse{<form>}{<fields>}`. The skin of an instance is its key `skin`, else the skin assigned by the first theme to its role or its form, else the plain skin of the form. The record of the instance is read by a skin with the command `\scholiaField{<field>}`. The opening of an environment form closed by no command `\scholiaSkinEnd` is drawn by the command `\scholiaSkinOpen{<form>}{<fields>}`, which keeps the record of the enclosing instance. For a command form declared with `box=false`, the code of the skin is run on the line in progress, without a box, so that the output is placed on the line by the skin
  - A declared key whose default is `true` or `false` takes only these values, and alone it means `true`
- The module `scholia-blocks`, the block grammar, with the eleven neutral roles `error`, `example`, `idea`, `instruction`, `method`, `objective`, `question`, `remark`, `summary`, `tip` and `warning`:
  - each role has four forms: a block `\begin{<role>box}[<keys>]`, a mark `\<role>mark[<keys>]`, which stands in a paragraph of its own, an inline tag `\<role>tag[<keys>]`, and an inline badge `\<role>badge[<keys>]`, the sign of the role. The portable keys, such as `title`, and the keys `provisional` and `number` are accepted by each form
  - A role is declared by the command `\scholiaDeclareRole{<package>}{<role>}{icon=..., label=..., counter=...}`. The instances of a role with a counter are numbered, and the number of one instance can be set by the key `number`, which leaves the counter unchanged. The counters placed within the counter are still reset by that instance
  - the forms of a role are renamed with its keys `block name`, `mark name`, `tag name` and `badge name`, as in `\scholiasetup{tip/block name=astuce}`. The names are defined at the end of the preamble, and a taken name raises an error that names its renaming key
  - further keys of the component of a role are declared in its key `keys`, and a command that runs at each instance, after the keys and the counter, is named in its key `prepare`. Fields of the record, such as the icon or the extras, are given inside that command by the command `\scholiaBlockFields{<fields>}`
- The module `scholia-plain`, whose skins draw the block, mark, tag and badge forms without a box engine, TikZ, a colour or an icon. The label of the role and the provisional mark, from the English and French string tables of `scholia`, are printed with the number by each skin. The title and the extras are also printed by every form but the badge
- The module `scholia-math`, with the roles of mathematical exposition `definition`, `notation`, `proof` and `theorem`. Their labels enter the English and French string tables of `scholia`
- The module `scholia-sequence`, with named sequences of declared stages and links:
  - a sequence, its stages and its links are declared by the commands `\scholiaDeclareSequence`, `\scholiaDeclareStage` and `\scholiaDeclareLink`
  - a sequence is drawn as a list or as a diagram, with an optional current stage, by the command `\scholiasequence`
  - the stages, the links and the state of each stage are read by a skin with the commands `\scholiaMapStages`, `\scholiaStageProperty`, `\scholiaStageState`, `\scholiaMapLinks` and `\scholiaLinkProperty`
  - both forms are drawn by the plain skin as a numbered list, with the current stage in bold
- The command `\scholiaIfStringTF{<package>}{<string>}{<true>}{<false>}`, which tests whether a string has a text
- The command `\scholiaDeclareName{<package>}{<component>/<key>}{<kind>}{<construct>}{<code>}`, which declares a key that holds the name of an environment or of a command. The name is defined by the core at the end of the preamble, and a taken or empty name raises an error
- The starred form `\scholiaDeclareComponent*`, which declares a group of settings without the keys common to every construct

### Removed

- The interfaces of the single package `scholia` not defined by the four packages, with its load-time options, its page layout, its listing styles and the icons without a registered name. The replacement of each interface is given in the migration guide. The release `0.2.0` keeps its former behaviour
- The guides on usage and configuration, replaced by the manual
- Legacy minimalist-theme compatibility APIs introduced in `0.2.0`:
  - package option `minimalistcompat`
  - package `beamer/scholia-minimalist-compat.sty`
  - headline wrappers `\headlineshowsframetitle`, `\headlineshowsprogressbar`
  - summary alias keys such as `concepts`, `exercises`, and `diagnostics`
  - alias `\codeBox`
  - internal `\CommonPath` path-resolution branch in `scholia.sty`
- The icon folder of Scholia in the search path of `graphicx`. An icon formerly drawn with the command `\includegraphics{lightbulb.pdf}` must now be drawn with the command `\semeiaicon{lightbulb}`, or with the command `\includegraphics{semeia-icon-lightbulb.pdf}`
- The TikZ style `icon`, used by no module
- The mathematical helpers of `math/scholia-math.sty`, whose name is now taken by the module `scholia-math`. The definition of the command `\StackRel` must be copied from commit `8128c09` into the preamble of a document that uses that command, and the TikZ library `tikzmark` must be loaded by a document that uses the command `\tikzmarknode`. The experimental command `\ReplacementArrow` and environment `ReplacementPicture` have no replacement
- The icon `message-circle-question-mark-black`. This icon is replaced by the icon `message-circle-question-mark` with the key `color=black`
- The headline modes and the deck look of Beamer presentations, with the commands `\setobjective`, `\scholiaBeamerSetup` and `\titlebackground`. The modes are drawn as frame layouts by the package SlateFlow, and the deck look is held by its Beamer theme `SlateFlowPlain`. The banner of SlateFlow lies between the text margins, whereas the banner of the release `0.2.0` started at the left edge of the page. The replacement of each command and key is given in the migration guide

### Changed

- The block grammar, the neutral roles and the plain skins are loaded by the line `\usepackage{scholia}`. The package takes no option. The fonts, the margins, the section titles and the links of the document are left unchanged. The other features are provided by four further lines: colours and icons for the blocks by the package `scholia-classic`, the mathematical roles by the module `scholia-math`, sessions and outlines by the module `scholia-sequence`, and the teaching material by the package `paideia`
- The module `scholia-math` and the package `scholia-classic` work without the packages `scholia` or `paideia`, because the plain skins are loaded by the block grammar
- A form not drawn by the default `skin` of the setup is left to the look, and one message is written to the log. The key `skin` of one instance still raises an error
- A declared role without an English label raises an error at `\begin{document}`, which gives the declaration to write
- The key `strings/language` raises an error in the body of a document, where it had no effect
- The key `skins/theme` and each key that holds a name, such as `tip/block name` or `rubric/name`, raise an error in the body of a document. The key of a name also raises an error on one instance. Formerly, these settings had no effect and raised no message
- The names of the blocks are defined by the core under the hook label `scholia-core`, formerly `scholia-blocks`
- The package requires the LaTeX release of November 2023 or later
- The version of the package is 0.3.0, as stated in its modules
- The package installs into `tex/latex/scholia/`; formerly the four packages installed into one tree under `tex/latex/scholia/`. Its CTAN archive holds the files read by TeX, the manual, the README, the change log and the license
- The registered icons belong to the package `semeia`, in the files `semeia-icon-<name>.pdf`, such as `semeia-icon-goal.pdf` for the icon `goal`. That file must be named by a document that draws an icon with the command `\includegraphics`, and the icon is no longer drawn by the command `\includegraphics{goal}` in a document without its own figure `goal`. The badges and the circled numbers are drawn by the module `semeia-shapes`
- The commands `\scholiaicon`, `\scholiaArrow` and `\fadedoval` are replaced by the commands `\semeiaicon`, `\semeiaarrow` and `\semeiahalo` of the package `semeia`. An icon is given to the command `\semeiaicon` by its name, where a file name was given to the command `\scholiaicon`
- The environment `excorrection` is replaced by the environment `solutionbox` of the package `paideia`
- No colour is set by the icon files. Each icon is drawn by the command `\semeiaicon` in the colour in force, which can be overridden by the key `color` of the command. An icon in the title of a callout takes the colour of its role, and the icon of the badge of a card is drawn in the colour of the card. The star and the outlined down arrow belong to no role and keep the colour formerly carried by their files. Some icons change colour:
  - the icons of the callouts objective, error and instruction, of the exercise boxes and of the grading-scale boxes, formerly black, take the colour of their title
  - the cog of the proof callout takes the gray of its title, lighter than its former gray
  - the icon of a card takes the colour of the card, where it formerly took the colour of the callout role that shares the icon
  - the icon `minimalist-light-bulb` takes the colour of its role `idea` instead of its black outline and yellow fill
- The icons `minimalist-down-arrow-black` and `minimalist-down-arrow-white` are renamed `minimalist-down-arrow` and `minimalist-down-arrow-outline`, after their drawings, a filled arrow and an outlined one

### Fixed

- The stars of an exercise, and each other form drawn inside a form, take the skin of the theme when they are not drawn by the skin of the instance. Formerly, the document stopped with an error
- The T1 font encoding is loaded by the manual. The bold italic of exercise titles and the backslash of command names are now printed there without a font substitution. The package name is set in small capitals on the title page, as intended by the source
- The direction of an arrow drawn by the command `\semeiaarrow` is the one named by its key `direction`. The values `left` and `right` were swapped in the former command `\scholiaArrow`: the downward arrow was turned by 90° for `left`, and a rotation is counterclockwise in TikZ
- The heading of a plain block breaks across lines. That heading was set as the label of a list item, a box that does not break, so a heading longer than the line or than a column ran into the margin with an overfull box. That label was also held back by LaTeX until the first paragraph of the body, so a mark that opened the block ran into the heading. The heading now forms the first words of the first paragraph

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

- The default frametitle template is now restored by headline mode switching when documents return to `objective` mode
- The keyed state of the environment `cardbox` and of the commands `\scholiaicon` and `\fadedoval` is now reset for each invocation, so its values no longer leak across calls
- Legacy fiche names are now resolved by summary tables through the typed-page registry, so one type configuration is shared by summary banners, references, and typed pages
- Icon asset loading is now consistently suppressed by the option `noicons` across callouts, exercises, grading tools, typed pages, summaries, and beamer banners
- The legacy `\setTitleBackground` workflow and the original five-argument `\fadedoval` form used by migrated decks are now supported by the option `minimalistcompat`
- Only distributed PDF icon paths are now advertised by the file `base/scholia-graphics.sty`; runtime icon references are PDF-only, so the unshipped PNG fallback is gone
- The manual and regression fixtures are now typeset by the file `build.lua` during the command `l3build ctan`, and the nested source tree is preserved in the generated TDS archive
- The TDS and CTAN file listings are now derived by the command `l3build manifest` from the declared package layout, so those sections stay populated from a clean checkout
- The standalone regression suite, recorder audits, and generated-TDS installed-use smoke compile are now executed by the command `l3build check` through `checkinit_hook`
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
