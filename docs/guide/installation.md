# Installation

A source checkout installs the packages `semeia`, `scholia`, `scholia-classic` and `paideia` into a texmf tree through `l3build`.

## Requirements

An installation from a source checkout requires the following software:

- a LaTeX release of November 2023 or later. The regression suite runs under TeX Live 2026
  with pdfLaTeX;
- the packages that each package of Scholia loads, all part of TeX Live. The section
  *Requirements* of the [manual](../../doc/scholia-manual.pdf) lists them;
- `l3build`, which copies the files into the texmf tree.

The command `l3build check` needs four additional tools:

- Ruby version 2.6 or newer, with the standard Psych parser;
- Poppler, including the `pdfinfo`, `pdftoppm` and `pdftotext` commands;
- ImageMagick 7, including the `magick` command;
- Chromata, including the `chromata-build` and `chromata-check` commands, which compare the colours of `scholia-classic` with their palette records.

The file [`environment.yml`](../../environment.yml) pins Chromata in a conda environment named `scholia-tools`. Creating the environment from the root of the checkout downloads Chromata from GitHub:

```sh
conda env create -f environment.yml
```

The check then runs inside that environment:

```sh
conda run -n scholia-tools l3build check
```

A document that loads the packages needs none of these four tools.

## Runtime Installation

The standard target installs the four packages into the specified texmf root, rather than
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

Afterward, a document loads each package by its bare name, without a path. The following lines load the blocks of `scholia` and the look that draws them:

```latex
\usepackage{scholia}
\usepackage{scholia-classic}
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
