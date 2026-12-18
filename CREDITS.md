# Credits and Attributions

This document acknowledges third-party resources used in the Scholia LaTeX package.

## Icons

The icons included in this package are from **Lucide Icons**.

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

Each icon with a drawing source in `semeia/svg/` or `icons/svg/` is a Lucide icon. The shipped PDF files set no color, so each icon takes the color that the document gives it.

### Distribution Format

Icons are organized by format:
- **`semeia/icons/`**: the PDF files of the icon set of `semeia`, which `\semeiaicon` draws by name
- **`semeia/svg/`**: the SVG drawing sources of these icons, for regenerating them in other formats or colors
- **`icons/pdf/`** and **`icons/svg/`**: the files without a registered name, which no module reads and a later release removes

The package uses PDF icons by default for crisp vector rendering at any size.

## Minimalist Theme Icons

The icons with the file-name prefix `minimalist-` were imported from the standalone "minimalist" beamer
theme (original work by Esther Poniatowski). Unlike the Lucide icons, these icons have no drawing
source in `semeia/svg/`.

## Beamer Theme

The former beamer headline modes and progress bar, now frame layouts of the Beamer theme
SlateFlow, are original work, incorporating
design patterns from the standalone "minimalist" beamer theme (original work by
Esther Poniatowski).

## Contributors

The following individuals have contributed code or ideas to this package:

| Contributor        | Contribution                                                                                                                        |
|--------------------|-------------------------------------------------------------------------------------------------------------------------------------|
| **Réginald Bayle** | Interactive hide/reveal feature (`interactive` module) - OCG-based toggle functionality for progressive content disclosure in PDFs |

## Fonts

This package does not bundle or load any font. Scholia selects the sans-serif family of the fonts loaded by the document.
