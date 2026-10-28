# Source boundary

**Status:** Accepted.

Scholia defines pedagogical document structures and renders them through a neutral theme. Current source files mix pedagogical rules, drawing code and document-class policy. This record assigns one owner to each choice. Scholia retains one repository, one release and one public package entry point.

## Criteria

The source boundary must satisfy five criteria:

- Each governing choice has one owner.
- Dependencies point from concrete code toward declared contracts.
- A feature can be tested with a theme made only for tests.
- The existing public commands keep their documented behavior.
- The package remains useful without a private checkout.

A change may propagate to downstream layers. For example, a new pedagogical role may require a renderer and an adapter binding. The layer that defines the role still owns the governing choice.

## Alternatives

The strongest alternative extracts only visual tokens. Colors and icons would move into a theme. Fonts and dimensions would move with them, while each feature would retain its renderer. This route costs less. The token-only route also limits visual drift. However, it cannot replace feature geometry. Therefore, the feature files would keep visual policy.

Instead, Scholia uses renderer contracts. Each feature declares semantic inputs and renderer actions. The selected theme supplies the renderer. The selected adapter connects that renderer to one document-class interface. This route moves more source. However, a second theme can replace both tokens and geometry. Therefore, renderer contracts satisfy the boundary criteria.

## Layers

One owner test assigns each choice.

| Layer | Owner test | Owns | Must not own |
| --- | --- | --- | --- |
| Core | How does the package compose components? | loaders, registries, hook mechanics and asset lookup | pedagogical or visual policy |
| Features | What does a pedagogical structure mean and do? | public commands, state, behavior and renderer contracts | concrete rendering or class calls |
| Theme | How does a semantic role look? | visual tokens, assets and renderer implementations | pedagogical state or class calls |
| Adapter | How does Scholia use one document class? | calls the `article` or `beamer` interface | semantic roles or theme values |

The core parses load-time flags and dispatches their values. The flag map assigns each value to its semantic owner.

| Flag | Semantic owner | Contract |
| --- | --- | --- |
| `english`, `french` | features | choose translated pedagogical labels |
| `solutions` | exercises feature | expose or conceal solutions |
| `interactive` | interactive feature | enable hide-and-reveal behavior |
| `noicons` | theme | render without icon assets |
| `beamer` | adapter selector | choose the Beamer adapter; a loaded Beamer class may choose it automatically |
| `minimal` | core composition profile | omit optional components and request the theme's icon-free mode |
| `draft` | core compatibility surface | accept as a no-op, warn that it is deprecated, then remove it at the next breaking release |

^flag-map

The `minimal` profile may combine choices, but it does not take ownership from their layers. The core expands the profile, then each selected component interprets its own value.

## Dependency direction

The package entry point loads the layers in this order:

1. Core mechanisms establish registries and composition hooks.
2. Feature modules declare public behavior and renderer contracts.
3. The selected theme registers implementations of those renderer contracts.
4. The selected adapter binds class commands to the registered interfaces.

The dependencies remain acyclic:

```text
feature modules  ──> core mechanisms
theme            ──> feature renderer contracts + core registries
adapter          ──> document-class API + core integration contracts
scholia.sty      ──> composes one theme and one adapter
```

An adapter may consume abstract values through a core registry. The adapter may not import the neutral theme. Likewise, a feature may invoke its renderer contract but may not import a theme or adapter.

The target directories express the same boundary:

| Directory | Purpose |
| --- | --- |
| `core/` | provides composition mechanisms |
| `features/` | defines pedagogical interfaces and renderer contracts |
| `themes/neutral/` | provides the built-in visual policy |
| `adapters/` | connects Scholia to supported document classes |

Translated labels belong to their features. Built-in icons belong to the neutral theme, although release files may retain a separate asset directory.

## Public and repository boundaries

The public entry point remains `\usepackage{scholia}`. Documented educational commands retain their contracts. Internal module paths remain private.

The supported adapters are `article` and `beamer`, because both have regression fixtures. Fallback code for other paged classes does not add those classes to the supported set.

A generic visual command remains public only when it serves a stated educational contract. The source audit must classify every exported command before moving source. A helper without such a contract becomes private or enters a separate deprecation process.

Scholia retains its public license, neutral theme and independent release. The current split adds no private build or runtime dependency. In particular, Scholia does not require Diakosmos.

The current workspace rule treats the TeX color layer as the source. Chromata may take that role only when public contributors can run it under compatible terms. Source-drift checks must also cover the generated output. The present source split leaves that route open.

This work creates no additional repository.

| Owner | Retained concern |
| --- | --- |
| Projects | authored contents and forms prepared for venues |
| Diakosmos | house-style policy |
| Chromata | algorithms that derive palettes |

## Acceptance gates

Before source moves, the audit must assign every exported command and load-time flag. Afterward, every slice must pass four gates.

### Contract gate

A minimal test theme must render each feature without importing a value from the neutral theme. Tests must also show that the adapter imports no neutral-theme module.

### Static gate

The source inventory assigns every production `.sty` and `.tex` file to a layer. The checker discards text after an unescaped `%`, then scans the remaining token stream. The scan includes every macro body. The scan also includes the right side of `\let`, so a local wrapper does not hide a forbidden token.

Feature files reject the following detectable syntax:

| Class | Rejected syntax |
| --- | --- |
| Color definition | `\definecolor`, `\providecolor`, `\colorlet` |
| Color use | `\color`, `\textcolor`, `\colorbox`, `\fcolorbox` |
| Length | a numeric value followed by a TeX unit; `\newlength`, `\setlength`, `\addtolength` |
| Horizontal spacing | `\hspace`, `\hskip`, `\kern`, `\mkern` |
| Vertical spacing | `\vspace`, `\vskip`, `\raisebox` |
| Drawing command | a control sequence beginning with `\tikz`, `\pgf` or `\tcb` |
| Drawing environment | `tikzpicture` or `tcolorbox` |
| Box constructor A | `\newtcolorbox`, `\renewtcolorbox`, `\providetcolorbox` |
| Box constructor B | `\newtcbox`, `\renewtcbox`, `\tcbox` |
| Box color key | `colback`, `colframe`, `coltext`, `coltitle` followed by `=` |
| Box rule key | `boxrule`, `arc`, `outer arc`, `sharp corners` |
| Box spacing key A | `boxsep`, `left`, `right`, `top` followed by `=` |
| Box spacing key B | `bottom`, `lefttitle`, `righttitle` followed by `=` |
| Box skin key | `enhanced`, `breakable`, `boxed title style`, `attach boxed title` |
| Table color | `\rowcolor`, `\arrayrulecolor`, `\cellcolor` |
| Font family | `\rmfamily`, `\sffamily`, `\ttfamily` |
| Font series | `\mdseries`, `\bfseries` |
| Font shape | `\upshape`, `\itshape`, `\slshape`, `\scshape` |
| Font selector | `\fontfamily`, `\fontseries`, `\fontshape`, `\fontsize` |
| Asset command | `\includegraphics`; a path starting with `icons/` |
| Asset suffix | a path ending in `.pdf`, `.png` or `.svg` |
| Import | `xcolor`, `tikz`, `tcolorbox` or `graphicx` in a package import |

Font-size commands match this regular-expression alternative:

```text
tiny|scriptsize|footnotesize|small|normalsize|large|Large|LARGE|huge|Huge
```

Files outside adapters reject the following detectable syntax:

| Class | Rejected syntax |
| --- | --- |
| Beamer | a control sequence beginning with `\beamer`, `\setbeamer`, `\usebeamer` or `\insertframe` |
| Page style | `\pagestyle`, `\thispagestyle` or a control sequence beginning with `\fancy` |
| Section style | `\titleformat` or `\titlespacing` |
| Page geometry | `\geometry`, `\newgeometry` or `\restoregeometry` |
| Import | `beamer`, `fancyhdr`, `titlesec` or `geometry` in a package import |

Only three cases bypass these scans. Tests and examples lie outside the production-file inventory. A renderer contract may name semantic slots, but it may contain no rejected syntax. Finally, the core selector may call `\@ifclassloaded{beamer}` only to choose an adapter.

Code that builds a control-sequence name at runtime requires an explicit allowlist entry. The entry must name a declared core or feature contract. Every other `\csname` in feature files fails the check. For each table row and bypass case, a test must plant matching source and confirm the expected result.

### Behavior and visual gate

The existing examples must compile through the public entry point. Article and Beamer fixtures must pass with the neutral theme.

Visual baseline files live below `tests/visual-baselines/<family>/<adapter>/`. The [visual-baseline protocol](visual-baselines.md) defines their capture, comparison and upgrade workflow. Each family records these fields in `baseline.yaml`:

| Field | Recorded value |
| --- | --- |
| `fixture` | source fixture path |
| `toolchain` | exact external build and comparison environment |
| `dpi` | 144 dots per inch |
| `images` | selected pages, image paths, hashes and visual target identifiers |

Before a feature moves, maintainers build its declared fixtures and commit the selected page images. After the move, they use the same toolchain releases and external TeX inputs to build those fixtures. The comparator decodes both images and counts pixels with unequal channel values. The boundary gate admits zero unequal pixels. Its report records the two hashes, the unequal-pixel count and a diff image under `build/visual-baselines/`.

The coverage registry classifies every target unit as visual or assigns it to a nonvisual gate. A visual target must occur in at least one image record. Each image names the targets exercised by its selected page.

Reviewers inspect every committed page for its pedagogical role and visual layout. A non-zero comparison fails the boundary slice. When authors intentionally alter a rendered page, they submit a separate reviewed change. That change updates the images and `baseline.yaml`.

The initial baselines freeze the current Beamer headline overflow. The cards baseline also freezes the typed-page style outside typed pages. That style prints empty metadata. The same style labels physical page 1 as page 2. The boundary work preserves both defects. Separate reviewed changes repair the defects. Those changes also update the affected baselines.

### Delivery gate

Each vertical feature slice must update `sourcefiles` and `tdsdirs` in `build.lua`. The slice must also update the TeX directory layout. Then, `l3build check` must pass its installed-use smoke test against the staged package rather than the source tree. After the final slice, `l3build manifest` regenerates the [package manifest](../../MANIFEST.md) in the same change.

## Consequences

The source moves by feature family rather than by horizontal directory. Each slice completes one feature across every layer and gate. Callouts form the first slice because they exercise semantic roles, icons and box geometry without requiring every other feature.

The split adds internal interfaces and tests. In return, pedagogical code no longer fixes one visual grammar, and a future optional Diakosmos theme can implement the same contracts without becoming a Scholia dependency.
