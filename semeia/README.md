# Semeia

Semeia provides graphic primitives for LaTeX documents, such as icons, arrows and badges. A document places these primitives among its content or inside a figure. Each primitive states no role and imposes no house style.

## Overview

Three properties delimit the package:

- A primitive is a mark that a document places among its content or inside a figure.
- A primitive *without meaning* draws a mark but states no role. A warning callout states a role, so it belongs to a semantic package, whose commands name roles. The Scholia package is one such package, and it draws its icons and badges with semeia.
- A primitive *without house values* takes neutral defaults, such as black or light gray, instead of the colors of one house style. Each primitive exposes every color and dimension as a key, so a document or a theme sets its own look.

## Features

Semeia consists of two modules. A document loads the module whose primitives it draws:

| Module | Primitives | Requires |
| --- | --- | --- |
| `semeia-icons` | the icon set; the registry of icon names, with `\semeiaDeclareIcon`; the drawing command `\semeiaicon` | `graphicx`, `xcolor`, `pgfkeys` |
| `semeia-shapes` | the inline arrow; the tapered arrow; the halo; the icon badge; the circled number | TikZ, `semeia-icons` |

**Icons.** The command `\semeiaicon` draws an icon by its registered name. Each icon of the set has the file `semeia-icon-<name>.pdf`, such as `semeia-icon-goal.pdf` for the icon `goal`. The prefix keeps `\includegraphics{goal}` from drawing the icon in a document without its own figure `goal`. No icon of the set fixes a color. Therefore, an icon takes the color of its key `color`, by default the color in force. A file name is not an icon name: `\semeiaicon{goal.pdf}` raises an error, and its help text names `\semeiaDeclareIcon`. The command `\semeiaDeclareIcon{<name>}{<file>}` registers a new name or gives a registered name another file. The file may take any format of `\includegraphics`, such as PDF or PNG. A declared file may set its own colors, and the icon then keeps them. A name registered inside a group stays registered until the end of that group.

**Shapes.** Each shape takes its keys under one prefix. A shape has a command for running text, a TikZ form for a picture, or both:

| Primitive | Key prefix | Command for running text | TikZ form |
| --- | --- | --- | --- |
| inline arrow | `arrow` | `\semeiaarrow[<keys>]` | none |
| tapered arrow | `taper` | none | the pic `semeia taper arrow={<keys>}` |
| halo | `halo` | `\semeiahalo[<keys>]{<content>}` | none |
| icon badge | `badge` | `\semeiabadge[<keys>]{<icon name>}` | the node style `semeia badge={<keys>}` |
| circled number | `circled number` | `\semeiacircled[<keys>]{<text>}` | the node style `semeia circled number={<keys>}` |

The two forms of the icon badge differ in their content. The command takes an icon name and sizes and colors the icon with its own keys, `badge/icon height` and `badge/icon color`. The node style draws its circle around any node content.

Both arrows measure each width from the spine, the center line of the arrow. Therefore, each width key of an arrow holds a half-width, and so does the key `shaft` of the inline arrow.

**Defaults.** The setup command `\semeiasetup` sets the defaults of both modules. In this command, each key carries the prefix of its primitive, as in `icon/height` or `arrow/color`. Keys given to one command, pic or node style take no prefix and leave the defaults unchanged. An unknown key raises an error that names its full path, such as `/semeia/icon/size`.

## Quick start

Run in this folder, the command `l3build install` installs semeia. Run at the root of the repository, the same command installs the four packages of the repository. In the following document, `semeia-shapes` loads both modules. The document raises the height of inline icons and draws a teal icon, an arrow, a badge and a circled number in one line:

```latex
\documentclass{article}
\usepackage{semeia-shapes} % also loads semeia-icons
\semeiasetup{icon/height=1.2em}

\begin{document}
Goal \semeiaicon[color=teal]{goal}, next \semeiaarrow[direction=right, color=blue],
badge \semeiabadge{goal}, step \semeiacircled{2}.
\end{document}
```

Inside a TikZ picture, the tapered arrow takes its end points as keys, and the badge applies as a node style. The end points are absolute coordinates, so the pic stays at the origin:

```latex
\begin{tikzpicture}
  \pic {semeia taper arrow={from={(0,0)}, to={(3,1)}, bend=0.4cm, color=red!45}};
  \node[semeia badge] at (4,1) {\semeiaicon{goal}};
\end{tikzpicture}
```

## Documentation

The [manual](docs/manual/semeia-manual.pdf) shows each primitive with its keys and their defaults, and the table of the registered icons. In the [shapes module](src/semeia-shapes.sty), the header comment of each section lists the keys of its shape. The [icons module](src/semeia-icons.sty) lists its keys in its header comment and registers the name of each icon of the set.

The [change log](CHANGES.md) records the changes of each version.

## License

The [LaTeX Project Public License](LICENSE), version 1.3c or later, covers the code of semeia. The [icon credits](CREDITS.md) give the source of each icon: Lucide, under the ISC License, or the minimalist Beamer theme.
