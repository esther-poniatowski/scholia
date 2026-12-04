# Scholia task list

This list identifies the next work on Scholia.

> [!IMPORTANT] Source work paused
> The [source-work policy](docs/internals/refactoring-priority.md) pauses the source-boundary programme while permitting focused package work. The unchecked items define the remaining scope; they do not authorize further work. The [source-work handoff](docs/internals/refactoring-handoff.md) records the restart state.

- [x] Ratify the [source boundary](docs/internals/source-boundary.md).
- [x] Create the [source inventory](docs/internals/source-inventory.md) and [public-surface inventory](docs/internals/public-surface-inventory.md). Assign every production file, exported interface and load-time flag to an owner. Assign a feature family only to source owned by the feature layer.
- [x] For every source-inventory row, state whether its source moves, splits or retires before work begins.
- [ ] **boundary-visual:** Implement the visual-baseline protocol. Name the fixture and page list for every target unit.
  - [x] Implement and test the strict visual-baseline command.
  - [ ] Capture and inspect every declared visual state.
  - [ ] Connect the read-only check to `l3build check` after the coverage audit closes.
- [ ] **boundary-compat:** Resolve the public compatibility surfaces before their source moves.
  - [ ] Decide whether the generic icon, arrow, box and structural-marker facades remain public.
  - [ ] Decide whether the Beamer helper commands remain public.
  - [ ] Define the stable theme keys and named styles.
  - [ ] Define the stable colors and values; give every other name a removal schedule.
  - [ ] Decide whether the incomplete mathematical helpers are repaired or retired.
  - [ ] Choose whether to implement the global reveal commands or retire them.
- [ ] **boundary-assets:** Add an asset checker. Keep all 77 portable-document-format icons in the neutral theme and in delivery output while the generic icon filename remains public.
- [ ] **boundary-locales:** Decide whether the unused numbering and document-metadata keys remain dormant or are retired. Preserve both locale key sets until the task settles their status.
- [ ] **boundary-state:** Search consumers of every unprefixed state name and compatibility alias. Internalize names without external consumers; define a compatibility period for the others.
- [ ] **boundary-effects:** Inventory every global class or theme effect and assign its owner.
  - [ ] Cover changes to standard commands, counters and page styles.
  - [ ] Resolve the typed-page module's global fancy page style.
    - [ ] Outside a typed page, the header prints `Ref.:` without a value.
    - [ ] The footer prints a lone metadata comma and labels the first physical page as page 2.
  - [ ] Cover typography, links and lists.
- [ ] Define core registries, feature renderer contracts and a minimal test theme.
- [ ] Add static boundary checks. Plant an allowed case and a rejected case for every scan row and bypass case.
- [ ] Migrate every feature family through a vertical slice. Each child task supplies its contract, neutral renderer and applicable adapter bindings. The child also updates `build.lua` and passes the installed-use and visual gates.
  - [ ] **slice-roles:** Migrate the shared content-role registry.
  - [ ] **slice-callouts:** Migrate callouts first.
  - [ ] **slice-cards:** Migrate cards.
  - [ ] **slice-typed-pages:** Migrate typed pages.
  - [ ] **slice-labels:** Migrate labels and their translated strings.
  - [ ] **slice-code:** Migrate code interfaces.
  - [ ] **slice-text:** Migrate emphasis and worksheet blanks.
  - [ ] **slice-exercises:** Migrate exercises.
  - [ ] **slice-grading:** Migrate grading.
  - [ ] **slice-numbering:** Migrate numbering.
  - [ ] **slice-mathematics:** Migrate mathematics commands.
  - [ ] **slice-summaries:** Migrate summaries.
  - [ ] **slice-course-sequence:** Migrate course meetings and outlines.
  - [ ] **slice-interaction:** Migrate interactive commands.
  - [ ] **slice-headline:** Migrate Beamer headlines.
  - [ ] **slice-beamer-helpers:** Migrate Beamer presentation helpers.
  - [ ] Migrate or retire each exported base command according to the source inventory.
- [ ] Migrate every residual file owned by a non-feature layer. Each child task updates delivery paths and passes the applicable gates.
  - [ ] **core-mechanics:** Migrate shared package mechanisms into `core/`.
  - [ ] **neutral-theme:** Move the built-in theme tokens, renderers and icon assets into `themes/neutral/`.
  - [ ] **article-adapter:** Migrate global article integration into the article adapter.
  - [ ] **beamer-adapter:** Migrate global Beamer integration, including saved `enumerate` behavior, into the Beamer adapter.
  - [ ] **core-entry:** Keep `scholia.sty` responsible only for reading flags and composing layers.
- [ ] Audit the final tree for unassigned source and class calls outside adapters. Verify that adapters import no neutral-theme module.
- [ ] Run `l3build manifest` after the final slice and commit the regenerated [package manifest](MANIFEST.md) with the source-boundary closure.
- [x] Create the contribution guide referenced by the repository overview ✅ 2026-10-29
- [x] Fit the Beamer headline banner inside its box. ✅ 2026-10-29
  - [x] Derive the text width from `\paperwidth`, both margins, the icon and the 6 pt gap.
  - [x] Remove the overfull `\hbox` reported in every frame using `objective` or `frametitle` mode. Reproduce and measure the excess in the Scholia fixture before changing the geometry.
  - [x] Inspect the changed right edge in the rendered headline regression fixture and the affected Mixture pages. Do not create a new baseline as part of this repair.
- [ ] Keep a wrapped Beamer banner on the page. When the banner text needs two lines, the banner grows upward from its centred 8 mm box, and the top edge of the page clips the first line. TeX reports no box for this defect.
