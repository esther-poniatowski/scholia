# Configuration

## Package Options

Options are passed at load time:

```latex
\usepackage[english]{scholia}
\usepackage{scholia} % detects the beamer class automatically
\usepackage[interactive]{scholia}
\usepackage[minimal]{scholia}
```

| Option | Description | Default |
| ------ | ----------- | ------- |
| `english` | English strings. | Yes |
| `french` | French strings. | No |
| `beamer` | Select Beamer mode explicitly. Use only with the Beamer class, which selects the mode automatically. | Auto-detected |
| `solutions` | Show solutions in exercises (via `\solutionBlank`). | No |
| `interactive` | Enable hide/reveal features based on OCG (requires capable viewer). | No |
| `noicons` | Disable icon loading (text-only callouts). | No |
| `minimal` | Implies `noicons` and skips explicit loading of table packages. Use `noicons` alone when the document needs summary tables or grading rubrics. | No |
| `draft` | Reserved option with no current effect. | No |

## Compatibility

### TeX Engines

| Engine | Status |
|---|---|
| pdfLaTeX | Covered by the regression suite. |
| XeLaTeX | Not yet covered by the regression suite. |
| LuaLaTeX | Not yet covered by the regression suite. |

### Document Classes

| Class | Status |
|---|---|
| `article` | Covered by the regression suite. |
| `beamer` | Covered by the regression suite. |
| `book`, `report`, `memoir`, `scrartcl` | Not yet in the regression suite. |

### TeX Distributions

| Distribution | Status |
|---|---|
| TeX Live 2024 | Tested. |
| TeX Live 2026 | Focused pdfLaTeX examples and the manual build checked. |
| MiKTeX | Untested. |

## Requirements

- LaTeX2e (2020/10/01 or later)
- `tcolorbox` with `skins`, `breakable`, `xparse` libraries
- `tikz`, `xparse`, `etoolbox`, `enumitem`, `xcolor`

In Beamer, let Scholia load `enumitem`. Preloading it can break numbered lists. If the preamble already loads `tcolorbox` with a restricted set of libraries, load `listings` explicitly before Scholia.

## Internal Structure

These internal files under `base/`, `beamer/`, `callouts/`, `cards/`,
`typedpages/`, `grading/`, `exercises/`, and related directories form the
implementation layout. The source code documents the modules for maintainers,
but the internal API is not stable for external documents.
