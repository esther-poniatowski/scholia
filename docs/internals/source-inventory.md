# Source inventory

This inventory maps every runtime file to the target units that must replace the current file. Its scope comprises 30 TeX source files and 77 icon assets. The package documentation and eight regression fixtures consume that runtime source.

Some current files span more than one layer because their source remains unsplit. Each target unit has one owner under the [source boundary](source-boundary.md). Only units owned by the feature layer carry a feature family.

## TeX source

The table states the target units for every current file. The same table names the required checks. Maintainers must declare both before moving a file.

| Current file | Current layers | Target units | Existing coverage | Required move |
| --- | --- | --- | --- | --- |
| `scholia.sty` | entry point; all four internal layers | `core-entry`; `core-mechanics`; `beamer-adapter` | all fixtures; installed-use smoke test | move imports and saved `enumerate` behavior to their consumers, then retain only code that reads flags and composes selected components |
| `base/scholia-article.sty` | adapter, theme | `article-adapter`; `neutral-theme` | indirect article fixtures | split class calls from concrete values |
| `base/scholia-beamer.sty` | entry point, adapter, theme | `beamer-adapter`; `neutral-theme`; `core-entry` | all Beamer fixtures | split class calls, values and feature loading |
| `base/scholia-boxes.sty` | feature, theme | `slice-labels`; `boundary-compat` | missing | split the renderer and resolve generic visual exports |
| `base/scholia-code.sty` | feature, theme | `slice-code` | missing | split the semantic code role from listing styles |
| `base/scholia-colors.sty` | theme | `neutral-theme` | indirect | move to `themes/neutral/` |
| `base/scholia-factories.sty` | core, feature, theme | `core-mechanics`; `slice-labels`; `slice-callouts` | indirect | split generic mechanics from feature factories and rendered forms |
| `base/scholia-graphics.sty` | core, theme | `core-mechanics`; `boundary-compat` | icons partial; arrow missing | split asset lookup from rendering and resolve generic exports |
| `base/scholia-layout.sty` | feature, theme | `boundary-compat` | missing | preserve the current facade in the neutral theme until task `boundary-compat` selects a contract or removal schedule |
| `base/scholia-style.sty` | theme | `neutral-theme` | indirect | move to the neutral theme |
| `base/scholia-text.sty` | feature, theme | `slice-text`; `slice-exercises` | missing | split behavior from rendered form |
| `beamer/scholia-headline.sty` | feature, theme, adapter | `slice-headline`; `beamer-adapter`; `boundary-compat` | `test-beamer-headline.tex` | split state, geometry and Beamer templates |
| `beamer/scholia-utilities.sty` | theme, adapter | `slice-beamer-helpers`; `boundary-compat` | missing | preserve the helpers behind the Beamer adapter until task `boundary-compat` settles their public status |
| `callouts/scholia-callouts-framework.sty` | feature, theme | `slice-callouts` | partial | split role data from TikZ and tcolorbox code |
| `callouts/scholia-callouts-types.sty` | feature, theme | `slice-callouts` | partial | split semantic roles from icons, colors and geometry |
| `cards/scholia-cards-framework.sty` | feature, theme | `slice-cards` | `test-cards.tex`; icon-free fixture | split state and API from rendering |
| `cards/scholia-cards-types.sty` | feature, theme | `slice-cards` | `test-cards.tex` | split the role from its color and icon |
| `typedpages/scholia-typedpages-framework.sty` | feature, theme, adapter | `slice-typed-pages`; `article-adapter` | `test-typedpages.tex` | split registry, banner and page-style calls |
| `typedpages/scholia-typedpages-types.sty` | feature, theme | `slice-typed-pages` | `test-typedpages.tex` | split role presets from colors and icons |
| `labels/scholia-labels.sty` | feature, theme | `slice-labels` | missing | replace concrete factory use with a renderer contract |
| `exercises/scholia-exercises.sty` | feature, theme | `slice-exercises` | partial | split counters and solution behavior from icons, boxes and columns |
| `grading/scholia-grading.sty` | feature, theme | `slice-grading` | missing | move arithmetic into the contract and move boxes, tables and spacing into the theme |
| `numbering/scholia-numbering.sty` | feature, theme | `slice-numbering` | missing | split counters from square and circle geometry |
| `math/scholia-math.sty` | feature, theme | `slice-mathematics`; `boundary-compat` | missing | retain `StackRel` and freeze the replacement helpers until task `boundary-compat` chooses repair or removal |
| `summary/scholia-summary.sty` | feature, theme | `slice-summaries`; `slice-roles`; `boundary-compat` | partial | move role access to the shared registry and move table code into the theme |
| `progression/scholia-outline.sty` | feature, theme | `slice-course-sequence`; `boundary-compat` | missing | move the data model into a feature contract and move TikZ code into the theme |
| `progression/scholia-progression.sty` | feature, theme | `slice-course-sequence`; `boundary-compat` | missing | move list behavior into the feature and move visual code into the theme |
| `interactive/scholia-interactive.sty` | feature, theme, adapter | `slice-interaction`; `article-adapter`; `beamer-adapter` | both interactive fixtures | split optional content group behavior, appearance and class branches |
| `i18n/strings-en.tex` | feature | `slice-callouts`<br>`slice-typed-pages`<br>`slice-exercises`<br>`slice-grading`<br>`slice-summaries`<br>`slice-course-sequence`<br>`boundary-locales` | partial | move active labels with their features and preserve dormant keys until task `boundary-locales` |
| `i18n/strings-fr.tex` | feature | `slice-callouts`<br>`slice-typed-pages`<br>`slice-exercises`<br>`slice-grading`<br>`slice-summaries`<br>`slice-course-sequence`<br>`boundary-locales` | partial | move active labels with their features and preserve dormant keys until task `boundary-locales` |

## Target units

Each row below describes one unit with one owner. The task identifier links the unit to the work that moves it. A target path also supplies the new `sourcefiles` and `tdsdirs` entry for the delivery gate.

| Target identifier | Target unit | Owner | Feature family | Applies to | Current source | Target path | Coverage | Task |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `package-entry` | package entry point | entry point | — | both adapters | `scholia.sty`, `base/scholia-beamer.sty` | `scholia.sty` | all fixtures; installed-use smoke test | `core-entry` |
| `core-loader-hooks` | loader and hook mechanics | core | — | both adapters | `scholia.sty`, `base/scholia-factories.sty` | `core/scholia-core.sty` | core contract tests | `core-mechanics` |
| `core-asset-lookup` | asset lookup | core | — | both adapters | `base/scholia-graphics.sty` | `core/scholia-assets.sty` | installed-use asset fixture | `core-mechanics` |
| `feature-role-registry` | shared content roles | feature | roles | both adapters | typed pages, labels and summaries | `features/roles.sty` | role-registry contract test | `slice-roles` |
| `theme-neutral-policy` | neutral tokens and global policy | theme | — | both adapters | base colors and style files | `themes/neutral/scholia-neutral.sty` | article and Beamer theme fixtures | `neutral-theme` |
| `theme-neutral-assets` | neutral assets | theme | — | both adapters | `icons/pdf/` | `themes/neutral/icons/pdf/` | asset checker; installed-use fixture | `boundary-assets` |
| `adapter-article` | article class bindings | adapter | — | article | article base, typed pages and interaction | `adapters/article.sty` | focused article-adapter fixture | `article-adapter` |
| `adapter-beamer` | Beamer class bindings | adapter | — | Beamer | entry point and Beamer modules; saved `enumerate` behavior | `adapters/beamer.sty` | Beamer fixtures | `beamer-adapter` |
| `feature-code` | code contract | feature | code | both adapters | code base | `features/code.sty` | dedicated code fixture | `slice-code` |
| `renderer-code` | code renderer | theme | — | both adapters | code base | `themes/neutral/renderers/code.sty` | dedicated code fixture | `slice-code` |
| `feature-text` | text contract | feature | text | both adapters | text base | `features/text.sty` | dedicated blanks fixture | `slice-text` |
| `renderer-text` | text renderer | theme | — | both adapters | text base | `themes/neutral/renderers/text.sty` | dedicated blanks fixture | `slice-text` |
| `feature-labels` | label contract | feature | labels | both adapters | boxes, factories and labels | `features/labels.sty` | dedicated labels fixture | `slice-labels` |
| `renderer-labels` | label renderer | theme | — | both adapters | boxes, factories and labels | `themes/neutral/renderers/labels.sty` | dedicated labels fixture | `slice-labels` |
| `feature-callouts` | callout contract | feature | callouts | both adapters | callout files, factories and locale files | `features/callouts.sty`; `features/callouts/i18n/*.tex` | dedicated callout fixture | `slice-callouts` |
| `renderer-callouts` | callout renderer | theme | — | both adapters | callout files and factories | `themes/neutral/renderers/callouts.sty` | dedicated callout fixture | `slice-callouts` |
| `feature-cards` | card contract | feature | cards | both adapters | card files | `features/cards.sty` | `test-cards.tex` | `slice-cards` |
| `renderer-cards` | card renderer | theme | — | both adapters | card files | `themes/neutral/renderers/cards.sty` | `test-cards.tex` | `slice-cards` |
| `feature-typed-pages` | typed-page contract | feature | typed pages | article | typed-page and locale files | `features/typedpages.sty`; `features/typedpages/i18n/*.tex` | `test-typedpages.tex` | `slice-typed-pages` |
| `renderer-typed-pages` | typed-page renderer | theme | — | article | typed-page files | `themes/neutral/renderers/typedpages.sty` | `test-typedpages.tex` | `slice-typed-pages` |
| `feature-exercises` | exercise contract | feature | exercises | both adapters | exercises, text base and locale files | `features/exercises.sty`; `features/exercises/i18n/*.tex` | dedicated exercise fixture | `slice-exercises` |
| `renderer-exercises` | exercise renderer | theme | — | both adapters | exercises and text base | `themes/neutral/renderers/exercises.sty` | dedicated exercise fixture | `slice-exercises` |
| `feature-grading` | grading contract | feature | grading | both adapters | grading and locale files | `features/grading.sty`; `features/grading/i18n/*.tex` | dedicated grading fixture | `slice-grading` |
| `renderer-grading` | grading renderer | theme | — | both adapters | grading file | `themes/neutral/renderers/grading.sty` | dedicated grading fixture | `slice-grading` |
| `feature-numbering` | numbering contract | feature | numbering | both adapters | numbering file | `features/numbering.sty` | dedicated numbering fixture | `slice-numbering` |
| `renderer-numbering` | numbering renderer | theme | — | both adapters | numbering file | `themes/neutral/renderers/numbering.sty` | dedicated numbering fixture | `slice-numbering` |
| `feature-mathematics` | mathematics contract | feature | mathematics | both adapters | mathematics file | `features/mathematics.sty` | dedicated mathematics fixture | `slice-mathematics` |
| `renderer-mathematics` | mathematics renderer | theme | — | both adapters | mathematics file | `themes/neutral/renderers/mathematics.sty` | dedicated mathematics fixture | `slice-mathematics` |
| `compat-replacement-facade` | replacement-helper facade | feature | mathematics | both adapters | mathematics file | `features/mathematics-compat.sty` | focused replacement-helper fixture | `boundary-compat` |
| `compat-replacement-renderer` | replacement-helper renderer | theme | — | both adapters | mathematics file | `themes/neutral/compat/mathematics.sty` | focused replacement-helper fixture | `boundary-compat` |
| `feature-summaries` | summary contract | feature | summaries | article | summary and locale files | `features/summaries.sty`; `features/summaries/i18n/*.tex` | dedicated summary fixture | `slice-summaries` |
| `renderer-summaries` | summary renderer | theme | — | article | summary file | `themes/neutral/renderers/summaries.sty` | dedicated summary fixture | `slice-summaries` |
| `feature-course-sequence` | course-sequence contract | feature | course sequence | Beamer | progression and locale files | `features/progression.sty`; `features/progression/i18n/*.tex` | dedicated Beamer fixture | `slice-course-sequence` |
| `renderer-course-sequence` | course-sequence renderer | theme | — | Beamer | progression file | `themes/neutral/renderers/progression.sty` | dedicated Beamer fixture | `slice-course-sequence` |
| `feature-outline` | outline contract | feature | outline | Beamer | outline file | `features/outline.sty` | dedicated Beamer fixture | `slice-course-sequence` |
| `renderer-outline` | outline renderer | theme | — | Beamer | outline file | `themes/neutral/renderers/outline.sty` | dedicated Beamer fixture | `slice-course-sequence` |
| `feature-interaction` | hide-and-reveal contract | feature | interaction | both adapters | hide-and-reveal module | `features/interaction.sty` | both interactive fixtures | `slice-interaction` |
| `renderer-interaction` | hide-and-reveal renderer | theme | — | both adapters | hide-and-reveal module | `themes/neutral/renderers/interaction.sty` | both interactive fixtures | `slice-interaction` |
| `feature-headline` | headline contract | feature | headline | Beamer | headline file | `features/headline.sty` | `test-beamer-headline.tex` | `slice-headline` |
| `renderer-headline` | headline renderer | theme | — | Beamer | headline file | `themes/neutral/renderers/headline.sty` | `test-beamer-headline.tex` | `slice-headline` |
| `renderer-beamer-helpers` | Beamer helper renderer | theme | — | Beamer | Beamer utilities | `themes/neutral/renderers/beamer-helpers.sty` | focused Beamer helper fixture | `slice-beamer-helpers` |
| `adapter-beamer-helpers` | Beamer helper facade | adapter | — | Beamer | Beamer utilities | `adapters/beamer-helpers.sty` | focused Beamer helper fixture | `slice-beamer-helpers` |
| `compat-structural-markers` | structural-marker compatibility | theme | — | both adapters | layout base | `themes/neutral/compat/layout.sty` | dedicated structural-marker fixture | `boundary-compat` |
| `compat-generic-theme` | generic theme facades | theme | — | both adapters | boxes and graphics files | `themes/neutral/compat/public.sty` | facade fixtures | `boundary-compat` |
| `compat-article-theme` | article theme facades | theme | — | article | summary file | `themes/neutral/compat/article.sty` | summary fixture | `boundary-compat` |
| `compat-beamer-theme` | Beamer theme facades | theme | — | Beamer | headline file | `themes/neutral/compat/beamer.sty` | headline fixture | `boundary-compat` |
| `compat-dormant-locales` | dormant locale compatibility | feature | localization compatibility | both adapters | both locale files | `features/i18n-compat/` | locale-key parity check | `boundary-locales` |

The locale files supply eight key namespaces:

- exercises and grading;
- typed pages and callouts;
- summaries and course progression;
- numbering and document metadata.

Six namespaces have production consumers and must move with their features. No production source consumes the numbering or document-metadata namespaces. Task `boundary-locales` must decide their status. Until then, both locales retain the same key set.

## Shared role registry

Labels, typed pages and summaries reuse the same content roles. The summary module currently reads the typed-page registry. This dependency makes typed pages own roles used by peer features. Instead, a registry in the feature layer must declare each shared role. Each feature retains its behavior. The neutral theme associates the shared roles with colors and icons.

One registry per feature would declare the same role more than once. Then, two features could define the same role name differently.

## Icon assets

The neutral theme owns all 77 files in `icons/pdf/`. All 77 move to the neutral-theme asset path. Delivery output retains all 77 while `\scholiaicon` accepts arbitrary filenames. Runtime source, fixtures and package documentation use these 32 assets:

```text
ban.pdf
book-marked.pdf
clipboard-check.pdf
cog.pdf
compass.pdf
component.pdf
file-stack.pdf
flag.pdf
goal.pdf
library-big.pdf
lightbulb.pdf
list-checks.pdf
loader.pdf
map-pin-check.pdf
map-pin-pen.pdf
map-pin-plus.pdf
megaphone.pdf
message-circle-question-mark.pdf
minimalist-down-arrow-black.pdf
minimalist-light-bulb.pdf
minimalist-observation.pdf
minimalist-paper-1.pdf
minimalist-right-curve-arrow.pdf
pencil-line.pdf
pencil.pdf
pin.pdf
puzzle.pdf
search-check.pdf
search.pdf
star.pdf
telescope.pdf
triangle-alert.pdf
```

No current consumer names the remaining 45 assets. Nevertheless, the generic filename interface makes them reachable. Therefore, task `boundary-assets` classifies them as compatibility-retained:

```text
activity.pdf
award.pdf
axis-3d.pdf
binoculars.pdf
blocks.pdf
book-open-text.pdf
boxes.pdf
bring-to-front.pdf
chart-spline.pdf
circle-chevron-right.pdf
circle-dot-dashed.pdf
circle-dot.pdf
circle-pile.pdf
circle-star.pdf
crosshair.pdf
diameter.pdf
flag-triangle-right.pdf
flame.pdf
flashlight.pdf
haze.pdf
highlighter.pdf
key-round.pdf
key.pdf
locate-fixed.pdf
medal.pdf
message-circle-question-mark-black.pdf
milestone.pdf
minimalist-bi-arrow-horizontal.pdf
minimalist-down-arrow-white.pdf
minimalist-paper-2.pdf
minimalist-paper-3.pdf
minimalist-paper-4.pdf
mouse-pointer-click.pdf
move-3d.pdf
rotate-3d.pdf
scale-3d.pdf
scan-eye.pdf
settings.pdf
shapes.pdf
sparkle.pdf
spotlight.pdf
square-mouse-pointer.pdf
trending-up.pdf
trophy.pdf
zap.pdf
```

A scan of the installed directory and current consumers produced these two sets. Task `boundary-assets` must make an asset checker reproduce both sets. The checker cannot authorize deleting an asset. The public filename interface remains unrestricted until task `boundary-compat` settles the filename contract.

## Fixture debt

| Family | Current fixture | Required action |
| --- | --- | --- |
| entry point and installed package | all eight fixtures; installed-use smoke test | retain |
| article adapter | cards, interaction, icon-free mode, typed pages | add a focused adapter fixture |
| Beamer adapter and headline | headline, lists, interaction, icon-free mode | retain and extend after the split |
| cards | `test-cards.tex` | retain |
| typed pages | `test-typedpages.tex` | retain |
| interaction | article and Beamer interaction fixtures | retain |
| callouts | incidental use only | add a dedicated fixture |
| exercises | incidental use only | add a dedicated fixture |
| code, blanks, structural markers and labels | none | add one fixture per contract |
| grading, numbering and mathematics | none | add one fixture per family |
| summaries | partial typed-page and icon-free use | add a dedicated fixture |
| progression and outline | none | add a dedicated Beamer fixture |
| Beamer utilities and neutral arrow renderer | none | add focused fixtures before deciding whether to retain them |

Every family requires a declared fixture and page list before the visual-baseline task can complete.

## Package flags

The [flag map in the source boundary](source-boundary.md#^flag-map) defines every load-time flag. The entry point reads all eight flags. The entry point owns only two concerns: `minimal` selects components, and `draft` preserves a deprecated compatibility surface. Feature, theme and adapter owners interpret the other values.
