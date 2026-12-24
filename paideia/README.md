# Paideia

Paideia provides the constructs of teaching material in LaTeX: exercises with their kind and level, hints, numbered questions, solutions, answers to fill in, grading scales, rubrics, competency grids, resource references and typed pages. The package builds on the blocks of the package `scholia`, so each construct takes the keys of a Scholia block. The look `scholia-classic` draws the constructs with colours, frames and icons.

## Quick start

The line `\usepackage{paideia}` loads the package and `scholia`. The following document prints an exercise with two questions, their points and a line for each answer:

```latex
\documentclass{article}
\usepackage[T1]{fontenc}
\usepackage{paideia}

\begin{document}

\begin{exercisebox}[title=Images, kind=guided, level=1]
  Let $f(x) = 2x + 1$.
  \question Compute $f(3)$. \gradepoints{1 pt}

  The image is \answer[width=2cm]{$7$}.
  \question Solve $f(x) = 5$. \gradepoints{2 pts}

  The solution is \answer[width=2cm]{$x = 2$}.
\end{exercisebox}

\end{document}
```

The setup `\paideiasetup{disclosure/policy=shown}` prints each answer in place of its line, so the same source gives the worksheet and its corrected version.

## Requirements

The package requires the LaTeX release of November 2023 and the package `scholia`. The package loads `amssymb`, `array`, `longtable`, `multicol` and `xcolor`.

## Documentation

The [manual](docs/manual/paideia-manual.pdf) presents each construct with its keys, in the order of the preparation of a chapter. The [change log](CHANGES.md) records the changes of each version.

## License

Copyright 2025-2026 Esther Poniatowski.

This work may be distributed and/or modified under the conditions of the [LaTeX Project Public License](LICENSE), version 1.3c or later.
