# Source-work handoff

**Status:** Source work authorized on 2026-12-05. The [source boundary](source-boundary.md) was rewritten on that date and amended on 2026-12-06. No production source has moved.

## Task state

The following items locate completed and pending work:

- **Design:** The [source boundary](source-boundary.md) defines the four packages, their modules and their interfaces. The [source inventory](source-inventory.md) and the [public-surface inventory](public-surface-inventory.md) assign each current file and each exported interface to its target, or mark it as deleted.
- **Evidence:** The [third architecture review](../_audits/scholia-architecture-3.md) holds the findings behind the record of 2026-12-05. An independent review of 2026-12-06 holds the findings behind the amendment; its report is not yet in the audit folder. The audit folder is not tracked.
- **Visual gate:** The [visual-baseline protocol](visual-baselines.md), its command and the cards pilot are committed in commit `8727fc9`.
- **Source tree:** Production files remain in their existing directories.
- **Next work:** The [task list](../../TODO.md) orders the slices. The task `boundary-visual` must capture the baselines before any feature moves. The task `static-checks` precedes `core`, and `core` precedes every slice of `scholia`, `scholia-classic` and `paideia`, because these slices depend on the registries, the keys and the skin interface. The task `slice-semeia` depends on neither and precedes `slice-blocks`. The task `naming` precedes `slice-paideia`.

## Active constraints

These constraints keep each slice within the record:

- Move a functionality only to the owner that the source boundary assigns.
- Delete an interface only when the public-surface inventory marks it as deleted.
- Pass the contract, static, visual and delivery gates of the source boundary before closing a slice.
- Make `scholia-classic` reproduce the current rendering of each role. Submit a change that alters the rendering on purpose as a separate reviewed change.
- Repair either preserved visual defect only in a separate reviewed change.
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
| Ship the current look as the package `scholia-classic`, and give each package of concepts a fallback skin without a box engine, TikZ or icons. | `scholia` owns concepts, not looks. A document that uses another look loads neither `tcolorbox`, TikZ nor `semeia`. |
| Resolve the skin of an instance from its key `skin`, then from the first theme in the key `theme` that assigns a skin to its role or form, then from the fallback skin. A document that loads several themes must set `theme`. | A theme restyles every role through one skin per form, and still gives one role its own look, as the card of `idea`. An explicit order of themes replaces the load order, which the record never lets decide. |
| Give the headline modes and the plain deck look to SlateFlow, as an outer theme and plain colour and font themes that a presentation loads without the SlateFlow look. Amends "Give Beamer frame chrome to the theme". | Frame chrome fills the template slots of a theme. Presentations of two consumers use the modes, and loaded alone, the outer theme spares them the adoption of a whole look. |
| Move SlateFlow, with its adapter module, to a repository of its own. Replaces "Ship SlateFlow's objective icon inside the theme". | SlateFlow serves presentations of several consumers without Scholia, so the membership rules of this repository admit none of its files. The banner takes its icon from a Beamer template, so no icon copy remains. |
| Move each of the four packages to a repository of its own at task `package-split`, and keep them in this repository until then. | Each package is published for its own users, with its own releases and issues, as SlateFlow already is. During the slices, a change to a shared interface lands in one commit. |
| Define `\setobjective` in the Beamer adapter of `paideia`, connected to the banner of SlateFlow through a package hook. | The learning objective is a teaching concept, and the banner is a neutral frame element. |
| Declare the neutral roles in `scholia`, the roles of mathematical exposition in its module `scholia-math`, and the teaching roles in `paideia`. | A neutral role reads as native in a document of another domain. The mathematical roles serve research and teaching documents alike. |
| Ship in `paideia` the teaching mechanisms and the concepts common to teachers, and the eleven resource types and the competency grid as a default module that a load key omits. | Teachers other than the first consumer use `paideia`. The default module saves them from rebuilding a common set, and each entry stays overridable. |
| Rename the resource type `notion` to `knowledge`. | The type holds theoretical contents, in contrast with practical methods. |
| Make the course sequence a module of `paideia` that a document loads on request. | Worksheets then load neither the sequence module nor TikZ. |
| Admit figure primitives in `semeia`: the tapered arrow as a TikZ `pic`, the icon badge and the circled number. | These primitives carry no meaning or house value, and several packages draw them today in separate copies. |
| Let each registry own its entries, without reuse across registries, and derive its names by its own pattern: `<package>-resource-<type>` for the colour of a resource type, and one command `\paideiaresource{<type>}` for its tag form. | A resource type and a role of one name differ in icon, so a shared entry gave the colour names no single owner. Distinct patterns keep the names of the two registries apart for every entry, including entries that a document declares later. |
| Declare adapters in a registry of the core, and give each package one setup command. | No file of `scholia` then names a file of `paideia`, and `semeia-shapes` reads its defaults without `semeia-icons`. |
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
| Keep each look that also serves documents without Scholia usable without Scholia, and register it as a skin through a separate adapter module. | The adapter is the only file that depends on the skin interface. |
| Leave typography, page geometry and section numbering to the consumer's preamble. | Each consumer fixes the look of its own documents, and standard packages such as `geometry` and `titlesec` provide the mechanism. A house style such as Diakosmos would impose its look on documents of other kinds. |
| Give a role entry an optional counter for the title slot `number`. | Authors numbered alternative approaches by hand, and three of the five corrections that use them repeat the number 1. The same rule numbers exercises. |

> [!WARNING] Preserved defects
> A regression fixture covers the headline. No registered visual baseline covers it. The regression gate compiles every fixture without rejecting its boxes. The cards baseline does not cover the headline. The typed-page global page-style defect remains open in the `repair-typedpage-style` task.
>
> Two article fixtures still report one overfull `\hbox` each. Neither loads the headline:
>
> - `test-typedpages.tex` and the installed smoke test: 10.29 pt;
> - `test-interactive.tex`, lines 184–187: 473.27 pt.
