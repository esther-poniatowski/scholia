# Scholia Classic

Scholia Classic is a look for the packages `scholia` and `paideia`: it draws each of their blocks, marks, tags, badges and teaching constructs with colours, frames and icons. The body of a document stays unchanged when the look is loaded.

## Quick start

The look is loaded by one line, before or after the line of the package `scholia` or `paideia`:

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

A role can take the drawing of another role through the key `skin`, and each role takes a named colour, which can be redefined in the preamble. The titles and their icons can be mixed with black by the key `color/darken` of the command `\scholiaclassicsetup`: with the value 50, every title reaches the contrast of 4.5 required for a text by WCAG 2.1.

## Requirements

The package requires the LaTeX release of November 2023 or later and the packages `semeia` and `scholia`. The package loads the packages `tcolorbox` and `tikz`. With the package `paideia`, it also loads the packages `amssymb`, `array`, `colortbl`, `longtable`, `multicol`, `multicolrule` and `ulem`.

## Documentation

The [manual](docs/manual/scholia-classic-manual.pdf) shows the drawing of each role and of each skin, the colours, and the examples of the manuals of `scholia` and `paideia` drawn by the look. The [change log](CHANGES.md) records the changes of each version.

## License

Copyright 2025-2026 Esther Poniatowski.

This work may be distributed and/or modified under the conditions of the [LaTeX Project Public License](LICENSE), version 1.3c or later.
