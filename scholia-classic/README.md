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

The drawing of another role can be given to a role by the key `skin`, and the named colour of each role can be redefined in the preamble. The titles and their icons can be mixed with black by the key `color/darken` of the command `\scholiaclassicsetup`: with the value 50, every title reaches the contrast of 4.5 required for a text by WCAG 2.1.

## Requirements

The package requires the LaTeX release of November 2023 or later and the packages `semeia` and `scholia`. The package loads the packages `tcolorbox` and `tikz`. With the package `paideia`, it also loads the packages `amssymb`, `array`, `colortbl`, `longtable`, `multicol`, `multicolrule` and `ulem`.

## Documentation

The drawing of each role and of each skin is shown in the [manual](docs/manual/scholia-classic-manual.pdf), with the colours and with the examples of the manuals of `scholia` and `paideia` drawn by the look. The changes of each version are recorded in the [change log](CHANGES.md).

## License

Copyright 2025-2026 Esther Poniatowski.

This work may be distributed and/or modified under the conditions of the [LaTeX Project Public License](LICENSE), version 1.3c or later.
