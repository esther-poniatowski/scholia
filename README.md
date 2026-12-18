# Scholia

[![Maintenance](https://img.shields.io/maintenance/yes/2026)]()
[![License: LPPL](https://img.shields.io/badge/License-LPPL--1.3c-blue.svg)](https://www.latex-project.org/lppl/)

Typesets blocks that state their meaning, such as warnings, theorems and exercises, in
LaTeX documents and Beamer presentations.

---

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Quick Start](#quick-start)
- [Documentation](#documentation)
- [Contributing](#contributing)
- [Acknowledgments](#acknowledgments)
- [License](#license)

## Overview

### Motivation

Reports, articles and course documents repeat the same kinds of content, such as
definitions, warnings, exercises and grading scales. When each document defines its own
blocks, their interfaces and their drawings diverge. Moreover, a change of look
requires an edit of every document.

### Advantages

- **Meaning apart from drawing** — the source of a document names the meaning of each
  block, and a separate package draws the block. A change of look leaves the text
  unchanged.
- **One interface for every block** — the same keys set the title, the colour, the icon
  and the number of any block, for one block or for the whole document.
- **Output without a look** — without the look, each block prints its label in bold,
  without colour, frame or icon.
- **Separate packages** — a report loads the blocks without the teaching features, and a
  document that draws only icons loads neither.
- **Support for Beamer** — the same commands work in an article and in a presentation,
  under the Beamer theme that the presentation loads.
- **Support for English and French** — the labels follow the language that `babel` or
  `polyglossia` sets.

---

## Features

- [x] **Blocks** (`scholia`): Set warnings, tips, methods, summaries and seven other kinds
  of blocks, each also as a one-line mark, an inline tag or a badge. A document declares
  further kinds of its own.
- [x] **Mathematical exposition** (`scholia-math`): Set definitions, theorems, proofs and
  notations.
- [x] **Sequences** (`scholia-sequence`): Draw the sessions of a course or the parts of a
  talk as a list or as a diagram, and mark the current stage.
- [x] **Classic look** (`scholia-classic`): Draw every block with colours, frames and
  icons.
- [x] **Teaching material** (`paideia`): Compose exercises, solutions, numbered questions,
  grading scales, rubrics, competency grids and typed pages.
- [x] **Answers to fill in** (`paideia`): Print each answer, or a line or dots in its
  place, from the same source.
- [x] **Graphic marks** (`semeia`): Draw icons, arrows, halos, badges and circled numbers,
  without the other packages.

---

## Quick Start

The [installation guide](docs/guide/installation.md) installs the packages. After the
installation, the following document prints a definition and an exercise with two
questions. Its line for `paideia` also loads `scholia`:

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

No package changes the fonts, the margins or the section titles of the document. Without
the line `\usepackage{scholia-classic}`, the same document prints each label in bold,
without colour, frame or icon.

---

## Documentation

The source checkout provides these documents for users and maintainers. The release archive includes the manual.

| Guide | Content |
| ----- | ------- |
| [Manual](doc/scholia-manual.pdf) | Interfaces, defaults, drawings and requirements of the packages `scholia`, `scholia-classic`, `paideia` and `semeia` |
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

- Icons: [Lucide](https://lucide.dev/) (ISC License).

---

## License

Copyright 2025-2026 Esther Poniatowski.

This work may be distributed and/or modified under the conditions of the
LaTeX Project Public License (LPPL), version 1.3c or later.
See [LICENSE](LICENSE) for the full license text.
