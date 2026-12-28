# Installation

A source checkout installs the packages `semeia`, `scholia`, `scholia-classic` and `paideia` into a texmf tree through `l3build`.

## Requirements

An installation from a source checkout requires the following software:

- a LaTeX release of November 2023 or later. The regression suite runs under TeX Live 2026 with pdfLaTeX;
- the packages that each package of Scholia loads, all part of TeX Live. The section *Requirements* of the manual of each package lists them;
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

The standard target installs the four packages into the specified texmf root, rather than into the final package directory:

```sh
l3build install --texmfhome ~/texmf
```

The command installs each package into a folder of its own: `~/texmf/tex/latex/semeia/`, `~/texmf/tex/latex/scholia/`, `~/texmf/tex/latex/paideia/` and `~/texmf/tex/latex/scholia-classic/`. The checkout retains these non-runtime contents:

- documentation;
- regression fixtures;
- vector icon sources;
- release metadata.

Afterward, a document loads each package by its bare name, without a path. The following lines load the blocks of `scholia` and the look that draws them:

```latex
\usepackage{scholia}
\usepackage{scholia-classic}
```

Each package tests the date of every package that it requires. An older required package stops the document with an error that names the package and its minimum date, such as `paideia requires scholia of 2026-12-24 or later`. The four packages of one release satisfy each other.

The TeX variable `TEXMFHOME` selects this texmf root when a build must use the isolated package tree:

```sh
TEXMFHOME=/absolute/path/to/texmf latexmk document.tex
```

## Development and Release Targets

The following targets keep the maintainer steps separate:

Release targets follow the TeX Directory Structure (TDS) and Comprehensive TeX Archive Network (CTAN) conventions.

- `l3build doc` typesets the manual of each package in its folder `docs/manual/`, with the packages that it requires.
- `l3build check` checks each package against its requirements alone: its regression fixtures, its document cases, its audits and its visual baselines. Then, the target compiles the complete examples of the manuals against the four installed packages, as written and with the look `scholia-classic`.
- `l3build manifest` regenerates the file `MANIFEST.md` of each package.
- `l3build tag --date <date>` writes the version of each package and the date into its modules, and the minimum dates of its requirements into its date tests.
- `l3build ctan` checks each package and assembles its CTAN and TDS archives.

Maintainer targets also require `latexmk`.

The archive of each package holds the files that TeX reads, its manual, its README, its change log and its license. The source checkout also holds these files:

- the sources of the manuals;
- the regression fixtures;
- the Markdown guides;
- the rewrite script of the migration guide;
- the contribution instructions.

The [visual-baseline protocol](../internals/visual-baselines.md) documents each command and its review gate.
