# Source-work handoff

**Status:** Architecture programme paused. Focused headline repair committed in `4121fd4` and delivered to Mixture.

The headline procedure below is complete. The [source-work policy](refactoring-priority.md) governs any request to reopen the broader architecture programme. Such a request requires a fresh scope and explicit authorization from the researcher.

## Task state

The following items locate completed and pending work:

- **Geonexus support:** Commit `95202d1` installs the complete runtime and checks installed use.
- **Design:** The [source boundary](source-boundary.md), [source inventory](source-inventory.md), and [public-surface inventory](public-surface-inventory.md) define the proposed source tree.
- **Visual gate:** The [visual-baseline protocol](visual-baselines.md), command, and cards pilot are committed in commit `8727fc9`.
- **Source tree:** Production files remain in their existing directories.
- **Proposed work:** The unchecked [task-list items](../../TODO.md) define the remaining scope.
- **Implementation checkpoint:** Commit `4121fd4` on `main`, pushed to `origin`, holds the headline repair. Its parent `8727fc9` was the clean checkpoint before the pause records.
- **Focused package repair:** Commit `4121fd4` derives the banner text width from `\paperwidth`, both margins, the measured icon node and the 6 pt gap. The banner now lies between the text margins. The four Beamer fixtures report no box, and `l3build check` passes.
- **Contribution guide:** The root [contribution guide](../../CONTRIBUTING.md) now tells contributors how to prepare and verify a change.
- **Delivery:** Mixture commit `cb1d8a6` pins commit `4121fd4`, and the three Mixture decks pass their layout gate.

## Active constraints

These constraints prevent future maintainers from expanding the task silently:

- Do not move production source until the researcher approves the applicable source work.
- Keep ordinary package work within the goal that authorizes it.
- Keep `\usepackage{scholia}` as the public entry point.
- Test existing consumers before making a state name or compatibility alias private.
- Close every applicable gate for public interfaces and regression behavior before moving source.
- Repair either preserved visual defect only in a separate reviewed change.
- Keep the headline repair separate from source moves, renderer replacement and the other paused boundary tasks.

## Open questions

The delivery of the headline repair has no unresolved choice. The [task list](../../TODO.md) holds a separate task for a wrapped banner. The present repair does not authorize that task. The unresolved choices of the paused architecture programme do not enter this repair.

## Provenance

Five sources establish the checkpoint and the scope boundary:

- **Repository records:** The current records and the commits named in the [scope audit](refactoring-scope-audit.md) establish the implementation state.
- **Repository tools:** Git supplied the repository state and change history. Hermeneia checked the changed prose.
- **Independent review:** A separate Codex subagent reviewed the semantic model and current diff on 2026-10-28.
- **Repair review:** A separate Claude subagent tested the headline diff adversarially on 2026-10-29. Its cases varied the font size, the page format, the margins and the TikZ styles. Its report led to two changes: the banner now draws in page coordinates, and the task list holds a separate task for a wrapped banner.
- **Consumer evidence:** The Mixture [layout audit](https://github.com/esther-poniatowski/mixture-input-encoding/blob/fca67fbf8749f2cc5b0feceb197716051dabd4d2/_audits/beamer-layout-gate.md) reproduces the shared headline overflow across three decks.

## Decision log

The table preserves the choices that delimit the active repair.

| Decision | Rationale |
| --- | --- |
| Pause the source-boundary programme. | Portable runtime support already closes the Geonexus task. |
| Keep the committed design records and test tools. | The records form a coherent checkpoint, and no production source has moved. |
| Permit focused package work. | The pause governs the architecture programme rather than routine package support. |
| Require a current Scholia goal and explicit researcher authorization. | Unchecked tasks show possible future work. The researcher has not activated the broad source-boundary tasks. |
| Treat gates as prerequisites rather than triggers. | Gates make approved work safe, but they cannot show that the work is needed. |
| Repair the generic headline geometry in Scholia and deliver it through an accepted commit. | The defect belongs to shared package behavior. Each consumer retains ownership of the layout of its individual frames. |
| Measure the width of the icon node rather than fix it. | The icon height is 1.2 em, so its width and the excess change with the font of each mode. |
| Place the banner between both text margins. | The task derives the text width from both margins, and both headline templates start at the left edge of the page. |
| Repair a wrapped banner in a separate task. | Any repair changes the height of the headline. Therefore, it changes the layout of every frame in every consumer. |

## Active headline procedure

Mixture commit `cb1d8a6` delivers the repair. Every step is complete as of 2026-10-29:

- [x] **For the focused repair:** Reproduce the headline overflow with the regression fixture `tests/test-beamer-headline.tex` and the Mixture consumer audit.
- [x] **For the focused repair:** Change only the generic headline geometry, run `l3build check`, and inspect the rendered headline fixture and the affected Mixture pages.
- [x] **After the focused repair:** Commit and push the accepted repair.
- [x] **For the delivery:** Let Mixture pin commit `4121fd4` and rerun all three decks.

The broader architecture programme remains paused. Reopen it only through the [source-work policy](refactoring-priority.md) and the pending [task-list items](../../TODO.md).

> [!WARNING] Preserved defects
> A regression fixture covers the headline. No registered visual baseline covers it. The regression gate compiles every fixture without rejecting its boxes. The cards baseline does not cover the headline. The typed-page global page-style defect remains outside the authorized repair.
>
> Two article fixtures still report one overfull `\hbox` each. Neither loads the headline:
>
> - `test-typedpages.tex` and the installed smoke test: 10.29 pt;
> - `test-interactive.tex`, lines 184–187: 473.27 pt.
