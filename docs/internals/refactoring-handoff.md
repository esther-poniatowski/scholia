# Source-work handoff

**Status:** Source work authorized on 2026-12-05. The [source boundary](source-boundary.md) was rewritten on that date and amended on 2026-12-06. The slice `semeia` closed on 2026-12-09, and no other production source has moved.

## Task state

The following items locate completed and pending work:

- **Design:** The [source boundary](source-boundary.md) defines the four packages, their modules and their interfaces. The [source inventory](source-inventory.md) and the [public-surface inventory](public-surface-inventory.md) assign each current file and each exported interface to its target, or mark it as deleted.
- **Evidence:** The [third architecture review](../_audits/scholia-architecture-3.md) holds the findings behind the record of 2026-12-05. An independent review of 2026-12-06 holds the findings behind the amendment; its report is not yet in the audit folder. The audit folder is not tracked.
- **Visual gate:** The [visual-baseline protocol](visual-baselines.md), its command and the cards pilot are committed in commit `8727fc9`. Every state drawn by the current source now has a baseline, and `l3build check` runs the visual check. The targets of the plain skins name their slice as a pending task, because no source draws them yet.
- **Static gate:** Commit `208ceb4` adds the static gate of the [source boundary](source-boundary.md#static-gate), its command `scripts/static-boundary` and its record `tests/static-boundary/gate.yaml`, and `l3build check` runs it first. The gate scans the three modules of `semeia` and reports each other current file as pending its move.
- **Source tree:** The folder `semeia/` holds the three modules of `semeia`, its icons and their SVG sources. The other production files remain in their existing directories.
- **Next work:** The [task list](../../TODO.md) orders the slices. The task `core` precedes every slice of `scholia`, `scholia-classic` and `paideia`, because these slices depend on the registries, the keys and the skin interface. The task `naming` precedes `slice-paideia`.

## Active constraints

These constraints keep each slice within the record:

- Move a functionality only to the owner that the source boundary assigns.
- Delete an interface only when the public-surface inventory marks it as deleted.
- Pass the contract, static, visual and delivery gates of the source boundary before closing a slice.
- Make `scholia-classic` reproduce the current rendering of each role. Submit a change that alters the rendering on purpose as a separate reviewed change.
- Repair a preserved visual defect only in a separate reviewed change.
- Release the packages in the same change set in which maintained documents migrate. No umbrella package bridges the two layouts.

## Open questions

One check on ctan.org remains before the first release: the names `semeia`, `scholia`, `scholia-classic` and `paideia` must be free. A web search on 2026-12-06 found no CTAN package named `semeia`, `scholia` or `paideia`, and it did not cover `scholia-classic`. The TeX Live 2026 database lacks the three searched names and the file names installed by the packages. That database misses some CTAN packages, such as `scholatex`, so only a query of ctan.org settles the names.

## Provenance

- **Repository records:** The current records and the commits named in the [scope audit](refactoring-scope-audit.md) establish the implementation state.
- **Architecture reviews:** The second and third architecture reviews, in the untracked audit folder, supplied the evidence for the record. The third review was written by an independent Claude subagent on 2026-12-05. A further independent review by a Claude subagent on 2026-12-06 supplied the evidence for the amendment.
- **Repository tools:** Git supplied the repository state and change history. Hermeneia checked the changed prose.

## Decision log

| Decision | Rationale |
| --- | --- |
| Ship four packages: `semeia`, `scholia`, `scholia-classic` and `paideia`. Amended on 2026-12-06: `scholia-classic` replaces `beamertheme-slateflow`. | Graphic primitives, semantic concepts, one look and teaching apparatus answer different questions, and a package of concepts holds no look. |
| Replace per-family renderer contracts with one block grammar of role and skin. | Observed block families differ by data and skins, not by structure. |
| Keep the skin interface independent of the box engine. | A theme may implement skins on an engine other than `tcolorbox`. |
| Ship the current look as the package `scholia-classic`, and give each package of concepts a plain skin without a box engine, TikZ or icons. | `scholia` owns concepts, not looks. A document that uses another look loads neither `tcolorbox`, TikZ nor `semeia`. |
| Resolve the skin of an instance from its key `skin`, then from the first theme in the key `theme` that assigns a skin to its role or form, then from the plain skin. A document that loads several themes must set `theme`. | A theme restyles every role through one skin per form, and still gives one role its own look, as the card of `idea`. An explicit order of themes replaces the load order, which the record never lets decide. |
| Give the headline modes and the plain deck look to SlateFlow, as an outer theme and plain colour and font themes that a presentation loads without the SlateFlow look. Amends "Give Beamer frame chrome to the theme". | Frame chrome fills the template slots of a theme. Presentations of two consumers use the modes, and loaded alone, the outer theme spares them the adoption of a whole look. |
| Move SlateFlow to a repository of its own, without a bridge to `scholia`. Replaces "Ship SlateFlow's objective icon inside the theme". | SlateFlow serves presentations of several consumers without Scholia, so the membership rules of this repository admit none of its files. The banner takes its icon from a Beamer template, so no icon copy remains. |
| Move each of the four packages to a repository of its own at task `package-split`, and keep them in this repository until then. | Each package is published for its own users, with its own releases and issues, as SlateFlow already is. During the slices, a change to a shared interface lands in one commit. |
| Give SlateFlow a command, under a neutral name, that sets the statement of the banner. The preamble of the consumer whose decks use `\setobjective` defines it on the banner command. The rewrite script carries each `\setobjective` to the banner command, except in a document that loads a package or a preamble file listed in an option of the script. The migration of that consumer lists its preamble file there. Replaces "Define `\setobjective` in the Beamer adapter of `paideia`". Amended on 2026-12-07: the preamble of the consumer replaces Diakosmos. | A statement in the banner serves presentations of every domain, so neither a teaching package nor `scholia` owns the command. The name `\setobjective` serves one consumer, so the preamble of that consumer defines it. Its decks hold 58 of the 59 uses and load no Diakosmos, a house style of scientific articles, posters and slides that defines no `\setobjective`. |
| Declare the neutral roles in `scholia`, the roles of mathematical exposition in its module `scholia-math`, and the teaching roles in `paideia`. | A neutral role reads as native in a document of another domain. The mathematical roles serve research and teaching documents alike. |
| Declare the roles `objective`, `instruction` and `error` among the neutral roles of `scholia`. Amends the teaching roles of `paideia`. | The roles pass the test of a neutral role: their labels, "Objective", "Instructions" and "Common Mistake", read as native in a report, a manual or a talk. |
| Keep the name `method` for the neutral role. | The name reads as native in research, teaching and technical documents, and `approach` already names a role of `paideia`. |
| Ship in `paideia` the teaching mechanisms and the concepts common to teachers, and the eleven resource types and the competency grid as a default module that a load key omits. | Teachers other than the first consumer use `paideia`. The default module saves them from rebuilding a common set, and each entry stays overridable. |
| Rename the resource type `notion` to `knowledge`. | The type holds theoretical contents, in contrast with practical methods. |
| Make the course sequence a module of `paideia` that a document loads on request. | Worksheets then load neither the sequence module nor TikZ. |
| Admit figure primitives in `semeia`: the tapered arrow as a TikZ `pic`, the icon badge and the circled number. | These primitives carry no meaning or house value, and several packages draw them today in separate copies. |
| Let each registry own its entries, without reuse across registries, and derive its names by its own pattern: `<package>-resource-<type>` for the colour of a resource type, and one command `\paideiaresource{<type>}` for its tag form. | A resource type and a role of one name differ in icon, so a shared entry gave the colour names no single owner. Distinct patterns keep the names of the two registries apart for every entry, including entries that a document declares later. |
| Declare adapters in a registry of the core, and give each package one setup command. | No file of `scholia` then names a file of `paideia`, and `semeia-shapes` reads its defaults without `semeia-icons`. |
| Let a package declare a fallback adapter with the class value `*`. Decided on 2026-12-09. | The build of a consumer tests Scholia under `report`, `book`, `memoir` and `scrartcl`. These classes receive the article behaviour today. Each package declares its own fallback, so the core holds no default class. |
| Write the core in expl3 with the key interface of the LaTeX kernel. Decided on 2026-12-09. | The core requires no package. Three property lists hold the schemas, the entries with their declaration order, and the adapters, and the kernel keys raise the unknown-key error. |
| Replace the blank tests of Scholia with `\IfBlankTF` of the kernel and `\ifdefempty` of `etoolbox`. Decided on 2026-12-09. | The kernel and `etoolbox` provide this behaviour, and the core does not redefine it. |
| Let the core fix the eight portable keys that the [keys of the source boundary](source-boundary.md#keys) name. Every component accepts them, and its package declares its further keys. Decided on 2026-12-10. | Every skin maps these keys onto its engine. The static gate admits their names only in the core, so a feature file never names a key of a box engine. |
| Declare the setup command of each package with a command of the core, and warn once about inactive engines, when the document ends. Decided on 2026-12-10. | With one declaring command, `scholia`, `paideia` and `scholia-classic` share one key rule and one error for each faulty part of a key. Instances in the body add groups, so the core knows every engine that received a group only when the document ends. |
| Reserve the component `strings` in every setup command for the keys `strings/<string>` and `strings/language`. Decided on 2026-12-10. | A string is never rendered, so an ordinary component would accept the portable keys without a reader. |
| Keep the string tables of each package in files, and let each package give the core the prefix of its files. A missing string falls back to English with one information message. Decided on 2026-12-10. | Thus the core knows no file name of a package and reads only two tables: English and the document language. A document adds a language with a file or a declaration. |
| Name the string commands `\scholiaDeclareStrings`, `\scholiaDeclareStringFiles`, `\scholiaString` and `\scholiaDeclareLanguage`. Decided on 2026-12-10. | The declaring commands follow `\<package>Declare<Object>`, and the reader carries the package prefix and a capitalized word. |
| Reserve the component `skins` in every setup command for the key `skins/theme` of `\scholiasetup`. Decided on 2026-12-10. | The order of the themes holds for the whole document, and a theme order is never rendered, so the portable keys would have no reader. |
| Let a feature give the fields of the record in its call to the skin, and let a field of the call override a portable key. Decided on 2026-12-10. | Each form declares its fields, and the core rejects an undeclared field. A feature that fills the title slot `title` thus overrides the portable key `title` without a second field. |
| Let the skin that a theme assigns to a role serve only when it implements the form of the instance. Otherwise the skin that the same theme assigns to the form serves, then the next theme, then the plain skin. Decided on 2026-12-10. | A role skin may draw the block of a role without drawing its tag, so the tag of the role still follows the theme. |
| Name the skin commands `\scholiaDeclareForm`, `\scholiaDeclareSkin`, `\scholiaDeclareSkinForm`, `\scholiaDeclareTheme`, `\scholiaSkinBegin`, `\scholiaSkinEnd`, `\scholiaSkinUse` and `\scholiaField`. Decided on 2026-12-10. | The declaring commands follow `\<package>Declare<Object>`, and the commands that draw and read an instance carry the package prefix and capitalized words. *Field* stays the term of the skin record, as the registry row states. |
| Name the key commands `\scholiaDeclareSetup`, `\scholiaDeclareComponent`, `\scholiaSetKeys`, `\scholiaKeyValue` and `\scholiaEngineGroup`. Decided on 2026-12-10. | The two declaring commands follow `\<package>Declare<Object>`, and the three commands that apply and read the keys of an instance carry the package prefix and capitalized words. |
| Name the registry commands `\scholiaDeclareRegistry`, `\scholiaDeclareEntry`, `\scholiaEntryProperty`, `\scholiaIfEntryTF` and `\scholiaMapEntries`. Decided on 2026-12-10. | The declaring commands follow `\<package>Declare<Object>`, and the readers and the test add two name forms for the commands called by packages. An entry holds *properties*, and *field* stays the term of the skin record. |
| Let a package without forms, such as `semeia`, pass the contract gate on four facts instead of a test skin. Decided on 2026-12-10. | Such a package has no skin to test. The four facts show that it draws its features without Scholia, names no consumer, defines no colour and loads only the packages that its features use. |
| Delete interfaces without a reason to persist. | Documents that stay at an earlier release keep their behavior there. |
| Publish no umbrella package. | An umbrella would change the slide look at a version move without preserving the former behavior. |
| Rewrite each special-purpose name to a generic form of the grammar, the item mechanism, the disclosure command, the table form or the sequence module. | A name kept only because it exists couples documents to the current design. |
| Before the package split, each slice updates the current `build.lua`. | Splitting the build first would stop the current fixtures from compiling while old features remain in the old tree. |
| Derive every new name from the naming convention of the source boundary. | Each name then states its object and its form, and no slice decides names alone. |
| Define body names at the end of the preamble, and raise an error on a taken name. | A document that also loads a rival package, such as `xsim`, receives the key that renames the form. |
| Reject icon file names from the first release. | Maintained documents migrate with the release, so a deprecation period would serve no document. |
| Configure SlateFlow through Beamer templates, a theme option and Beamer colours. | Beamer users already know these mechanisms, so the theme needs no setup command. |
| Carry meaning in roles, and mark content that is not final with the portable key `provisional`. | A status vocabulary repeated what roles state and tied the grammar to documents that argue claims. |
| Move icons and generic drawing commands into `semeia`, which loads without Scholia or Diakosmos. | Documents of every kind use these marks, and a house style or a component package would impose an unrelated dependency. |
| Direct each dependency between packages toward the more stable package, and connect two general packages only at a composition root: the preamble of a document or the house style of a consumer. Name *bridge* that connecting code, and keep *adapter* for the code that connects a package to a document class. Thus SlateFlow holds no bridge to `scholia`, and Diakosmos may hold bridges. Amends "Keep each look that also serves documents without Scholia usable without Scholia, and register it as a skin through a separate adapter module". | The [source boundary](source-boundary.md#^dependency-direction) cites both references: the Stable Dependencies Principle of R. C. Martin and the Composition Root of M. Seemann. If a general package held a bridge, it would impose the other package on each of its users. |
| Leave typography, page geometry and section numbering to the consumer's preamble. | Each consumer fixes the look of its own documents, and standard packages such as `geometry` and `titlesec` provide the mechanism. A house style such as Diakosmos would impose its look on documents of other kinds. |
| Give a role entry an optional counter for the title slot `number`. | Authors numbered alternative approaches by hand, and three of the five corrections that use them repeat the number 1. The same rule numbers exercises. |
| Name *plain skin* the skin that each package ships for each of its forms, without a box engine, TikZ or icons. Replaces the term *fallback skin*. | The name states what the skin draws, without colour, frame or icon, in the sense of the plain colour and font themes of SlateFlow. |
| Set the document-level default of the disclosure policy through the key `disclosure/policy` of `\paideiasetup`. | The key follows the `<component>/<key>` paths of the setup commands, and keeps the name of the instance key `policy` of `\answer`. |
| Hold the mapping from each former name to its replacement in one data file. The rewrite script reads the file, and a generator writes from it the rename tables of the migration guide and the target column of the public-surface inventory. | The tables of the guide repeated the targets of the inventory, so two copies kept by hand could drift. |

> [!WARNING] Preserved defects
> A regression fixture covers the headline. No registered visual baseline covers it. The regression gate compiles every fixture without rejecting its boxes. The cards baseline does not cover the headline.
>
> One article fixture reports an overfull `\hbox`: `test-interactive.tex`, at lines 186–189, by 464.55 pt. It does not load the headline.
>
> The visual baselines preserve one further defect: `\gradeitemtracked` never prints its second argument. The comment of the command calls that argument the description.
