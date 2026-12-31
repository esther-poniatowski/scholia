# Credits and Attributions

The third-party resources used in the packages of Scholia are listed below.

## Icons

The icons of the package `semeia` are from **Lucide Icons**, except those whose names begin with `minimalist-`.

- **Source:** https://lucide.dev/
- **License:** ISC License
- **Copyright:** Copyright (c) for portions of Lucide are held by Cole Bemis 2013-2022 as part of Feather (MIT). All other copyright (c) for Lucide are held by Lucide Contributors 2022.

### ISC License Text

```
Permission to use, copy, modify, and/or distribute this software for any
purpose with or without fee is hereby granted, provided that the above
copyright notice and this permission notice appear in all copies.

THE SOFTWARE IS PROVIDED "AS IS" AND THE AUTHOR DISCLAIMS ALL WARRANTIES
WITH REGARD TO THIS SOFTWARE INCLUDING ALL IMPLIED WARRANTIES OF
MERCHANTABILITY AND FITNESS. IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR
ANY SPECIAL, DIRECT, INDIRECT, OR CONSEQUENTIAL DAMAGES OR ANY DAMAGES
WHATSOEVER RESULTING FROM LOSS OF USE, DATA OR PROFITS, WHETHER IN AN
ACTION OF CONTRACT, NEGLIGENCE OR OTHER TORTIOUS ACTION, ARISING OUT OF
OR IN CONNECTION WITH THE USE OR PERFORMANCE OF THIS SOFTWARE.
```

### Icons Used

Each icon with a drawing source in the folder `semeia/svg/` is a Lucide icon. No color is set by the shipped PDF files, so each icon takes the color given to it by the document.

### Distribution Format

Icons are organized by format, in two folders:
- **`semeia/src/icons/`**: the PDF files of the icon set of the package `semeia`, drawn by name with the command `\semeiaicon`
- **`semeia/svg/`**: the SVG drawing sources of these icons, for regenerating them in other formats or colors

For crisp vector rendering at any size, the icons are used by default in their PDF format.

## Minimalist Theme Icons

The icons whose names begin with `minimalist-` were imported from the standalone "minimalist" beamer theme (original work by Esther Poniatowski). Unlike the Lucide icons, these icons have no drawing source in the folder `semeia/svg/`.

## Beamer Theme

The former beamer headline modes and progress bar, now frame layouts of the Beamer theme SlateFlow, are original work, incorporating design patterns from the standalone "minimalist" beamer theme (original work by Esther Poniatowski).

## Contributors

The following individuals have contributed code or ideas to this package:

| Contributor        | Contribution                                                                                                                        |
|--------------------|-------------------------------------------------------------------------------------------------------------------------------------|
| **Réginald Bayle** | Interactive hide/reveal feature (`interactive` module, until release 0.2.0) - OCG-based toggle functionality for progressive content disclosure in PDFs |

## Fonts

No font is bundled with the packages. The font families of their blocks are those loaded by the document.
