# Scholia

[![Maintenance](https://img.shields.io/maintenance/yes/2026)]()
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

Reports, articles and course documents repeat the same kinds of content, such as definitions, warnings, exercises and grading scales. When each document defines its own blocks, their interfaces and their drawings diverge. Moreover, a change of look requires an edit of every document.

### Advantages

- **Meaning apart from drawing** — the source of a document names the meaning of each block, and a separate package draws the block. A change of look leaves the text unchanged.
- **One interface for every block** — the same keys set the title, the colour, the icon and the number of any block, for one block or for the whole document.
- **Output without a look** — without the look, each block prints its label in bold, without colour, frame or icon.
- **Separate packages** — a report loads the blocks without the teaching features, and a document that draws only icons loads neither.
- **Support for Beamer** — the same commands work in an article and in a presentation, under the Beamer theme that the presentation loads.
- **Support for English and French** — the labels follow the language that `babel` or `polyglossia` sets.

---

## Packages

The repository holds four packages. Each package has its own README, manual, change log and version:

| Package | Content | Manual |
| ------- | ------- | ------ |
| [`scholia`](scholia/README.md) | blocks for any document, roles of mathematical exposition, and sequences of stages | [scholia-manual.pdf](scholia/docs/manual/scholia-manual.pdf) |
| [`paideia`](paideia/README.md) | teaching: exercises, solutions, questions, answers to fill in, grading, and typed pages | [paideia-manual.pdf](paideia/docs/manual/paideia-manual.pdf) |
| [`scholia-classic`](scholia-classic/README.md) | colours, frames and icons for the blocks of `scholia` and `paideia` | [scholia-classic-manual.pdf](scholia-classic/docs/manual/scholia-classic-manual.pdf) |
| [`semeia`](semeia/README.md) | icons, arrows, halos, badges and circled numbers, for use without the other packages | [semeia-manual.pdf](semeia/docs/manual/semeia-manual.pdf) |

A document loads one line for each kind of content that it uses:

| Content of the document | Loading line |
| ----------------------- | ------------ |
| blocks such as warnings, tips and methods | `\usepackage{scholia}` |
| definitions, theorems, proofs and notations | `\usepackage{scholia-math}` |
| a list of sessions, or the outline of a talk as a diagram | `\usepackage{scholia-sequence}` |
| teaching material | `\usepackage{paideia}`, which also loads `scholia` |
| colours, frames and icons for all of these | `\usepackage{scholia-classic}` |
| an icon in the text | `\usepackage{semeia-icons}` |
| an arrow, a halo, a badge or a circled number | `\usepackage{semeia-shapes}` |

Each line loads the modules that it needs, and the order of the lines does not matter. Each line gives the bare name of the package, without a path, because the packages find each other by that name.

---

## Quick Start

The [installation guide](docs/guide/installation.md) installs the packages. After the installation, the following document prints a definition and an exercise with two questions. Its line for `paideia` also loads `scholia`:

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

No package changes the fonts, the margins or the section titles of the document. Without the line `\usepackage{scholia-classic}`, the same document prints each label in bold, without colour, frame or icon.

---

## Documentation

The source checkout provides these documents for users and maintainers. The archive of each package includes its manual.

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

- Icons: [Lucide](https://lucide.dev/) (ISC License), as the [icon credits](semeia/CREDITS.md) of `semeia` state.

---

## License

Copyright 2025-2026 Esther Poniatowski.

This work may be distributed and/or modified under the conditions of the LaTeX Project Public License (LPPL), version 1.3c or later. See [LICENSE](LICENSE) for the full license text.
