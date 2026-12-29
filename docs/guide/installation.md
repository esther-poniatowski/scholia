# Installation

The packages `semeia`, `scholia`, `scholia-classic` and `paideia` can be installed by one of two routes: from the Comprehensive TeX Archive Network (CTAN) by a TeX distribution, or from a source checkout of this repository into a texmf tree by `l3build`.

## Installation from a TeX Distribution

The packages are distributed from CTAN by TeX Live and by MiKTeX. MiKTeX can install a missing package when the package is first loaded by a document. In TeX Live, the four packages can be installed by the package manager `tlmgr`:

```sh
tlmgr install semeia scholia scholia-classic paideia
```

The package manager `tlmgr` installs packages only into the current release of TeX Live. Under a release of TeX Live before the current one, the packages must be installed from a source checkout, as described in the following sections.

## Requirements of a Source Checkout

An installation from a source checkout requires the following software:

- a LaTeX release of November 2023 or later. TeX Live 2026, with the engine pdfLaTeX, is the distribution used by the regression suite;
- the packages loaded by each package of Scholia, all part of TeX Live. These packages are listed in the section *Requirements* of the manual of each package;
- `l3build`, which copies the files into the texmf tree.

The command `l3build check` requires four additional tools:

- Ruby version 2.6 or newer, with the standard Psych parser;
- Poppler, including the `pdfinfo`, `pdftoppm` and `pdftotext` commands;
- ImageMagick 7, including the `magick` command;
- Chromata, including the `chromata-build` and `chromata-check` commands, which compare the colours of `scholia-classic` with their palette records.

Chromata is pinned in a conda environment named `scholia-tools` by the file [`environment.yml`](../../environment.yml). When the environment is created from the root of the checkout, Chromata is downloaded from GitHub:

```sh
conda env create -f environment.yml
```

The check can then run inside that environment:

```sh
conda run -n scholia-tools l3build check
```

A document that loads the packages needs none of these four tools.

## Runtime Installation

The four packages can be installed into the specified texmf root, rather than into the final package directory, by the standard target:

```sh
l3build install --texmfhome ~/texmf
```

The command installs each package into a folder of its own: `~/texmf/tex/latex/semeia/`, `~/texmf/tex/latex/scholia/`, `~/texmf/tex/latex/paideia/` and `~/texmf/tex/latex/scholia-classic/`. The checkout retains these non-runtime contents:

- documentation;
- regression fixtures;
- vector icon sources;
- release metadata.

For a build that must use the isolated package tree, this texmf root can be selected by the TeX variable `TEXMFHOME`:

```sh
TEXMFHOME=/absolute/path/to/texmf latexmk document.tex
```

## Pinned Checkouts

The checkout of this repository can be pinned at one commit by a workspace, through a Git submodule or through a commit named in its build configuration. For the packages of a release, that commit should be the release commit. The release commit carries one tag per package, `<package>-<version>`, such as `scholia-0.3.0`. The packages can then be installed from the pinned checkout by the command of the section *Runtime Installation*.

## Package Loading

After either route of installation, each package can be loaded by its bare name, without a path. In the following lines, the package `scholia` is loaded together with the look that draws its blocks:

```latex
\usepackage{scholia}
\usepackage{scholia-classic}
```

Each package tests the date of each of its required packages. An older required package stops the document with an error that names the package and its minimum date, such as `paideia requires scholia of 2026-12-28 or later`. The four packages of one release satisfy each other.

## Development and Release Targets

Release targets follow the conventions of the TeX Directory Structure (TDS) and of CTAN. The following targets keep the maintainer steps separate:

- `l3build doc` typesets the manual of each package in its folder `docs/manual/`, with its required packages.
- `l3build check` checks each package against its requirements alone: its regression fixtures, its document cases, its audits and its visual baselines. Then, the target compiles the complete examples of the manuals against the four installed packages, as written and with the look `scholia-classic`.
- `l3build manifest` regenerates the file `MANIFEST.md` of each package.
- `l3build tag --date <date>` writes the version of each package and the date into its modules, and the minimum dates of its requirements into its date tests.
- `l3build ctan` checks each package and assembles its CTAN and TDS archives.

Maintainer targets also require `latexmk`.

The archive of each package holds the files read by TeX, its manual, its README, its change log and its license. The source checkout also holds these files:

- the sources of the manuals;
- the regression fixtures;
- the Markdown guides;
- the rewrite script of the migration guide;
- the contribution instructions.

Each command is documented with its review gate in the [visual-baseline protocol](../internals/visual-baselines.md).
