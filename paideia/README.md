# Paideia

Paideia provides the constructs of teaching material in LaTeX: exercises with their kind and level, hints, numbered questions, solutions, answers to fill in, grading scales, rubrics, competency grids, resource references and typed pages. The package builds on the blocks of the package `scholia`, so the keys of a Scholia block can be given to each construct. The constructs can be drawn with colours, frames and icons by the look `scholia-classic`.

## Quick start

The package is loaded together with the package `scholia` by the line `\usepackage{paideia}`. An exercise with two questions, their points and a line for each answer are printed by the following document:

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

With the setup `\paideiasetup{disclosure/policy=shown}`, each answer is printed in place of its line, so the worksheet and its corrected version are obtained from the same source.

## Requirements

The package requires the LaTeX release of November 2023 or later and the package `scholia`. The package loads the packages `amssymb`, `array`, `longtable`, `multicol` and `xcolor`.

## Documentation

Each construct is presented with its keys in the [manual](docs/manual/paideia-manual.pdf), in the order of the preparation of a chapter. The changes of each version are recorded in the [change log](CHANGES.md).

## License

Copyright 2025-2026 Esther Poniatowski.

This work may be distributed and/or modified under the conditions of the [LaTeX Project Public License](LICENSE), version 1.3c or later.
