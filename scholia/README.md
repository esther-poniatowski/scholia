# Scholia

Scholia provides LaTeX blocks that state their meaning, such as warnings, tips and theorems. The source of a document names the meaning of each block, and a separate package, called a look, draws the block. Without a look, each block prints the name of its meaning in bold, without colour, frame or icon. The look `scholia-classic` draws the blocks with colours, frames and icons.

## Modules

A document loads one line for each kind of content that it uses:

| Content of the document | Loading line |
| --- | --- |
| blocks such as warnings, tips and methods | `\usepackage{scholia}` |
| definitions, theorems, proofs and notations | `\usepackage{scholia-math}` |
| a list of sessions, or the outline of a talk as a diagram | `\usepackage{scholia-sequence}` |

Each block also exists as a mark, a tag and a badge. The same keys set the title, the number and the drawing of any block, for one block or for the whole document. A document declares further roles, skins and looks of its own. The labels follow the language that `babel` or `polyglossia` sets, English or French.

## Quick start

The following document prints a warning and a tip:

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

The package requires the LaTeX release of November 2023, and loads no other package.

## Documentation

The [manual](docs/manual/scholia-manual.pdf) presents the roles, their forms and their keys, the sequences, and the declaration of roles, skins and looks. The [change log](CHANGES.md) records the changes of each version.

## License

Copyright 2025-2026 Esther Poniatowski.

This work may be distributed and/or modified under the conditions of the [LaTeX Project Public License](LICENSE), version 1.3c or later.
