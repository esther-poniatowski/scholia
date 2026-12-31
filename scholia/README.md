# Scholia

Scholia provides LaTeX blocks that state their meaning, such as warnings, tips and theorems. The meaning of each block is named in the source of the document, and the block can be drawn by a separate package, called a look. Without a look, each block is printed with the name of its meaning in bold, without colour, frame or icon. Colours, frames and icons are added to the blocks by the look `scholia-classic`.

## Modules

For each kind of content used in a document, the corresponding line of this table must stand in the preamble. Several kinds can be served by one line:

| Content of the document | Loading line |
| --- | --- |
| blocks such as warnings, tips and methods | `\usepackage{scholia}` |
| definitions, theorems, proofs and notations | `\usepackage{scholia-math}` |
| a list of sessions, or the outline of a talk as a diagram | `\usepackage{scholia-sequence}` |

Each block also exists as a mark, a tag and a badge. The title, the number and the drawing of any block are set by the same keys, for one block or for the whole document. Further roles, skins and looks can be declared in a document. The labels follow the language set by the package `babel` or `polyglossia`, English or French.

## Quick start

A warning and a tip are printed by the following document:

```latex
\documentclass{article}
\usepackage[T1]{fontenc}
\usepackage{scholia}

\begin{document}

\begin{warningbox}[title=Data loss]
  The update erases every unsaved file.
\end{warningbox}

\begin{tipbox}
  The archive command saves the files first.
\end{tipbox}

\end{document}
```

## Requirements

The package requires the LaTeX release of November 2023 or later, and loads no other package.

## Documentation

The roles, their forms and their keys are presented in the [manual](docs/manual/scholia-manual.pdf), with the sequences and with the declaration of roles, skins and looks. The changes of each version are recorded in the [change log](CHANGES.md).

## License

Copyright 2025-2026 Esther Poniatowski.

This work may be distributed and/or modified under the conditions of the [LaTeX Project Public License](LICENSE), version 1.3c or later.
