# Scholia

![Maintenance](https://img.shields.io/maintenance/yes/2026)
[![License: LPPL](https://img.shields.io/badge/License-LPPL--1.3c-blue.svg)](https://www.latex-project.org/lppl/)

Typesets blocks that state their meaning, such as warnings, theorems and exercises, in LaTeX documents and Beamer presentations.

---

## Table of Contents

- [Overview](#overview)
- [Packages](#packages)
- [Quick Start](#quick-start)
- [Documentation](#documentation)
- [Contributing](#contributing)
- [Acknowledgments](#acknowledgments)
- [License](#license)

## Overview

### Motivation

The same kinds of content, such as definitions, warnings, exercises and grading scales, recur in reports, articles and course documents. When the blocks are defined separately in each document, their interfaces and their drawings diverge. Moreover, every document must be edited for each change of look.

### Advantages

- **Meaning apart from drawing** — the meaning of each block is named in the source of the document, and the block can be drawn by a separate package. The text stays unchanged when the look is replaced.
- **One interface for every block** — the title, the colour, the icon and the number of any block are set by the same keys, for one block or for the whole document.
- **Output without a look** — without a look, that is, a package that draws the blocks, such as `scholia-classic`, the label of each block is printed in bold, without colour, frame or icon.
- **Separate packages** — the blocks can be loaded without the teaching features, and icons can be drawn without either.
- **Support for Beamer** — the same commands work in an article and in a presentation, under the Beamer theme loaded by the presentation.
- **Support for English and French** — the labels follow the language set by the package `babel` or `polyglossia`.

---

## Packages

Four packages are held in the repository, each with its own README, manual, change log and version:

| Package | Content | Manual |
| ------- | ------- | ------ |
| [`scholia`](scholia/README.md) | blocks for any document, roles of mathematical exposition, and sequences of stages | [scholia-manual.pdf](scholia/docs/manual/scholia-manual.pdf) |
| [`paideia`](paideia/README.md) | teaching: exercises, solutions, questions, answers to fill in, grading, and typed pages | [paideia-manual.pdf](paideia/docs/manual/paideia-manual.pdf) |
| [`scholia-classic`](scholia-classic/README.md) | colours, frames and icons for the blocks of `scholia` and `paideia` | [scholia-classic-manual.pdf](scholia-classic/docs/manual/scholia-classic-manual.pdf) |
| [`semeia`](semeia/README.md) | icons, arrows, halos, badges and circled numbers, for use without the other packages | [semeia-manual.pdf](semeia/docs/manual/semeia-manual.pdf) |

For each kind of content used in a document, the corresponding line of this table must stand in the preamble. Several kinds can be served by one line:

| Content of the document | Loading line |
| ----------------------- | ------------ |
| blocks such as warnings, tips and methods | `\usepackage{scholia}` |
| definitions, theorems, proofs and notations | `\usepackage{scholia-math}` |
| a list of sessions, or the outline of a talk as a diagram | `\usepackage{scholia-sequence}` |
| teaching material | `\usepackage{paideia}`, which also loads the package `scholia` |
| colours, frames and icons for all of these | `\usepackage{scholia-classic}` |
| an icon in the text | `\usepackage{semeia-icons}` |
| an arrow, a halo, a badge or a circled number | `\usepackage{semeia-shapes}` |

The modules required by each line are loaded with it, and the lines can stand in any order. Each line must give the bare name of the package, without a path, because the packages find each other by that name.

---

## Quick Start

The packages can be installed as described in the [installation guide](docs/guide/installation.md). After the installation, a definition and an exercise with two questions can be printed by the following document. The package `scholia` is loaded there by the line of the package `paideia`:

```latex
\documentclass{article}
\usepackage[T1]{fontenc}
\usepackage{paideia}
\usepackage{scholia-math}
\usepackage{scholia-classic}

\begin{document}

\begin{definitionbox}[title=Function]
A \textbf{function} $f: A \to B$ assigns exactly one element of $B$
to each element of $A$.
\end{definitionbox}

\begin{exercisebox}[title=Linear equations, kind=guided]
Solve $2x + 5 = 11$.
\question Subtract 5 from both sides.
\question Divide both sides by 2.
\end{exercisebox}

\end{document}
```

The fonts, the margins and the section titles of the document remain unchanged, whichever packages are loaded. Without the line `\usepackage{scholia-classic}`, each label of the same document is printed in bold, without colour, frame or icon.

---

## Documentation

These documents are provided for users and maintainers by the source checkout. The manual of each package is also included in its archive.

| Guide | Content |
| ----- | ------- |
| Manuals | Interfaces, defaults, drawings and requirements of each package, linked from the [table of packages](#packages) |
| [Installation](docs/guide/installation.md) | Runtime installation and maintainer targets |
| [Migration](docs/guide/migration.md) | Replacement of each former interface by the four packages |
| [Architecture and internals](docs/internals/index.md) | Source boundaries and implementation contracts |

---

## Contributing

Contribution guidelines are described in [CONTRIBUTING.md](CONTRIBUTING.md).

---

## Acknowledgments

### Authors

**Author**: Esther Poniatowski

### Credits

- Icons: [Lucide](https://lucide.dev/) (ISC License), as stated in the [icon credits](semeia/CREDITS.md) of the package `semeia`.

---

## License

Copyright 2025-2026 Esther Poniatowski.

This work may be distributed and/or modified under the conditions of the LaTeX Project Public License (LPPL), version 1.3c or later. See [LICENSE](LICENSE) for the full license text.
