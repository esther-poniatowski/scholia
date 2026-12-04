# Installation

A source checkout installs Scholia into a texmf tree through `l3build`.

## Requirements

A source checkout requires the following software and LaTeX packages:

- LaTeX2e (2020/10/01 or later)
- `tcolorbox` with `skins`, `breakable`, `xparse` libraries
- `tikz`, `xparse`, `etoolbox`, `enumitem`, `xcolor`
- `l3build` to install Scholia from a source checkout

Maintainers need three additional tools for visual baselines:

- Ruby version 2.6 or newer, with the standard Psych parser;
- Poppler, including the `pdfinfo` and `pdftoppm` commands;
- ImageMagick 7, including the `magick` command.

## Runtime Installation

The standard target installs Scholia into the specified texmf root, rather than
into the final package directory:

```sh
l3build install --texmfhome ~/texmf
```

The command installs only the complete runtime tree under
`~/texmf/tex/latex/scholia/`. The checkout retains these non-runtime contents:

- documentation;
- regression fixtures;
- vector icon sources;
- release metadata.

Afterward, LaTeX can load the package normally:

```latex
\usepackage{scholia}
```

The TeX variable `TEXMFHOME` selects this texmf root when a build must use the
isolated package tree:

```sh
TEXMFHOME=/absolute/path/to/texmf latexmk document.tex
```

## Development and Release Targets

The following targets keep the maintainer steps separate:

Release targets follow the TeX Directory Structure (TDS) and Comprehensive
TeX Archive Network (CTAN) conventions.

- `l3build doc` typesets the manual.
- `l3build check` compiles the regression fixtures, audits runtime assets, and
  verifies an installed-use build staged by the standard `l3build` installer.
  The runtime-only target described earlier uses Scholia’s own installer.
- `l3build manifest` regenerates the repository, TDS, and CTAN inventories.
- `l3build ctan` validates the package and assembles the CTAN and TDS archives.

Maintainer targets also require `latexmk`.

The archive includes the manual and regression examples. The Markdown guides and contribution instructions are available in the source checkout.

The [visual-baseline protocol](../internals/visual-baselines.md) documents each command and its review gate.
