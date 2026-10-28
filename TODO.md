# Scholia task list

This list identifies the next work on Scholia.

- [ ] Ratify the source boundary.
- [ ] Create a source inventory. Assign every production file, exported command and load-time flag to an owner. Assign a feature family only to source owned by the feature layer.
- [ ] For every inventory row, add a child task that moves or retires its source before work begins.
- [ ] Implement the visual-baseline protocol and record the pages declared by the source inventory. Preserve the known Beamer headline overflow until its separate repair.
- [ ] Define core registries, feature renderer contracts and a minimal test theme.
- [ ] Add static boundary checks. Plant an allowed case and a rejected case for every scan row and bypass case.
- [ ] Migrate every feature family through a vertical slice. Each child task supplies its contract, neutral renderer and applicable adapter bindings. The child also updates `build.lua` and passes the installed-use and visual gates.
  - [ ] Migrate callouts first.
  - [ ] Migrate cards.
  - [ ] Migrate typed pages.
  - [ ] Migrate labels and translated strings.
  - [ ] Migrate exercises.
  - [ ] Migrate grading.
  - [ ] Migrate numbering.
  - [ ] Migrate mathematics commands.
  - [ ] Migrate summaries.
  - [ ] Migrate progression.
  - [ ] Migrate interactive commands.
  - [ ] Migrate Beamer headlines.
  - [ ] Migrate Beamer utilities.
  - [ ] Migrate or retire each exported base command according to the source inventory.
- [ ] Migrate every residual file owned by a non-feature layer. Each child task updates delivery paths and passes the applicable gates.
  - [ ] Migrate shared package mechanisms into `core/`.
  - [ ] Move the built-in theme tokens, renderers and icon assets into `themes/neutral/`.
  - [ ] Migrate global article integration into the article adapter.
  - [ ] Migrate global Beamer integration into the Beamer adapter.
  - [ ] Keep `scholia.sty` responsible only for reading flags and composing layers.
- [ ] Audit the final tree for unassigned source and class calls outside adapters. Verify that adapters import no neutral-theme module.
- [ ] Run `l3build manifest` after the final slice and commit the regenerated [package manifest](MANIFEST.md) with the source-boundary closure.
- [ ] Fit the beamer headline banner inside its box. In `beamer/scholia-headline.sty`, `\scholia@beamer@banner` places a TikZ picture whose width (the icon disc, a 6 pt gap and a text node of `0.91\paperwidth`) exceeds the box that holds it, which is `\paperwidth` wide but inset by `\beamer@leftmargin` and `\beamer@rightmargin`. Every frame of a deck in `objective` or `frametitle` mode therefore reports an overfull `\hbox` of about 49 pt. The text width must be derived from `\paperwidth`, the two margins, the icon and the gap; the change moves the right edge of the banner on every deck, so it needs a visual review.
