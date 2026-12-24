# Scholia Classic

Scholia Classic is a look for the packages `scholia` and `paideia`: it draws each of their blocks, marks, tags, badges and teaching constructs with colours, frames and icons. A document that loads the look keeps its source unchanged.

## Quick start

The look needs one line, before or after the line of `scholia` or of `paideia`:

```latex
\documentclass{article}
\usepackage[T1]{fontenc}
\usepackage{scholia}
\usepackage{scholia-classic}

\begin{document}

\begin{warningbox}[title=Data loss]
  The update erases every unsaved file.
\end{warningbox}

\end{document}
```

The key `skin` gives a role the drawing of another role, and each role takes a named colour that the preamble can redefine. The key `color/darken` of `\scholiaclassicsetup` mixes the titles and their icons with black: with the value 50, every title reaches the contrast of 4.5 that WCAG 2.1 requires for a text.

## Requirements

The package requires the LaTeX release of November 2023 and the packages `semeia` and `scholia`. The package loads `tcolorbox` and `tikz`. With `paideia`, the package also loads `amssymb`, `array`, `colortbl`, `longtable`, `multicol`, `multicolrule` and `ulem`.

## Documentation

The [manual](docs/manual/scholia-classic-manual.pdf) shows the drawing of each role and of each skin, the colours, and the examples of the manuals of `scholia` and `paideia` drawn by the look. The [change log](CHANGES.md) records the changes of each version.

## License

Copyright 2025-2026 Esther Poniatowski.

This work may be distributed and/or modified under the conditions of the [LaTeX Project Public License](LICENSE), version 1.3c or later.
