# Semeia

Semeia provides graphic primitives for LaTeX documents, such as icons, arrows and badges. These primitives can be placed among the content of a document or inside a figure. Each primitive states no role and imposes no house style.

## Overview

The package is delimited by three properties:

- A primitive is a mark placed among the content of a document or inside a figure.
- A primitive *without meaning* draws a mark but states no role. A warning callout states a role, so it belongs to a semantic package, whose commands name roles. One such package is `scholia`, and the icons and badges of its blocks are drawn with semeia by the look `scholia-classic`.
- A primitive *without house values* takes neutral defaults, such as black or light gray, instead of the colors of one house style. Every color and dimension of a primitive is exposed as a key, so the look of the primitive can be set by a document or a theme.

## Features

Semeia consists of two modules. For each primitive drawn in a document, the module that provides it must be loaded. The module `semeia-icons` is also loaded by the module `semeia-shapes`:

| Module | Primitives | Requires |
| --- | --- | --- |
| `semeia-icons` | the icon set; the registry of icon names, with the command `\semeiaDeclareIcon`; the drawing command `\semeiaicon` | the packages `graphicx`, `xcolor` and `pgfkeys` |
| `semeia-shapes` | the inline arrow; the tapered arrow; the halo; the icon badge; the circled number | TikZ and the module `semeia-icons` |

**Icons.** An icon is drawn by its registered name with the command `\semeiaicon`. Each icon of the set has the file `semeia-icon-<name>.pdf`, such as `semeia-icon-goal.pdf` for the icon `goal`. Because of this prefix, the icon is not drawn by the call `\includegraphics{goal}` in a document without its own figure `goal`. No color is fixed by the icons of the set. Therefore, an icon takes the color of its key `color`, by default the color in force. A file name is not an icon name: an error is raised by the call `\semeiaicon{goal.pdf}`, and the command `\semeiaDeclareIcon` is named in the help text of that error. A new name can be registered, or a registered name given another file, with the command `\semeiaDeclareIcon{<name>}{<file>}`. The file may take any format of the command `\includegraphics`, such as PDF or PNG. Colors may be set by a declared file, and are then kept by the icon. A name registered inside a group stays registered until the end of that group.

**Shapes.** The keys of each shape share one prefix. A shape has a command for running text, a TikZ form for a picture, or both:

| Primitive | Key prefix | Command for running text | TikZ form |
| --- | --- | --- | --- |
| inline arrow | `arrow` | `\semeiaarrow[<keys>]` | none |
| tapered arrow | `taper` | none | the pic `semeia taper arrow={<keys>}` |
| halo | `halo` | `\semeiahalo[<keys>]{<content>}` | none |
| icon badge | `badge` | `\semeiabadge[<keys>]{<icon name>}` | the node style `semeia badge={<keys>}` |
| circled number | `circled number` | `\semeiacircled[<keys>]{<text>}` | the node style `semeia circled number={<keys>}` |

The two forms of the icon badge differ in their content. The command takes an icon name, and the icon is sized and colored by two keys read by this command alone, `badge/icon height` and `badge/icon color`. The node style draws its circle around any node content.

Each width of both arrows is measured from the spine, the center line of the arrow. Therefore, each width key of an arrow holds a half-width, and so does the key `shaft` of the inline arrow.

**Defaults.** The defaults of both modules are set with the setup command `\semeiasetup`. In this command, each key carries the prefix of its primitive, as in `icon/height` or `arrow/color`. Keys given to one command, pic or node style take no prefix and leave the defaults unchanged. An unknown key raises an error that names its full path, such as `/semeia/icon/size`.

## Quick start

Semeia can be installed by the command `l3build install`, run in this folder. The four packages of the repository can be installed by the same command, run at the root of the repository. In the following document, both modules are loaded by the line of the module `semeia-shapes`. The height of inline icons is raised, and a teal icon, an arrow, a badge and a circled number are drawn in one line:

```latex
\documentclass{article}
\usepackage{semeia-shapes} % also loads semeia-icons
\semeiasetup{icon/height=1.2em}

\begin{document}
Goal \semeiaicon[color=teal]{goal}, next \semeiaarrow[direction=right, color=blue],
badge \semeiabadge{goal}, step \semeiacircled{2}.
\end{document}
```

Inside a TikZ picture, the end points of the tapered arrow are given as keys, and the badge is applied as a node style. The end points are absolute coordinates, so the pic stays at the origin:

```latex
\begin{tikzpicture}
  \pic {semeia taper arrow={from={(0,0)}, to={(3,1)}, bend=0.4cm, color=red!45}};
  \node[semeia badge] at (4,1) {\semeiaicon{goal}};
\end{tikzpicture}
```

## Documentation

Each primitive is shown with its keys and their defaults in the [manual](docs/manual/semeia-manual.pdf), which also holds the table of the registered icons. The keys of each shape are listed in the header comment of its section, in the [shapes module](src/semeia-shapes.sty). The keys of the icons are listed in the header comment of the [icons module](src/semeia-icons.sty), and the name of each icon of the set is registered in that module.

The changes of each version are recorded in the [change log](CHANGES.md).

## License

The code of semeia is covered by the [LaTeX Project Public License](LICENSE), version 1.3c or later. The source of each icon is given in the [icon credits](CREDITS.md): Lucide, under the ISC License, or the minimalist Beamer theme.
