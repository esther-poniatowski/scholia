# Changelog of semeia

All notable changes to the package `semeia` are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/), and this package adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [0.1.0] - 2026-12-28

### Added

- The package `semeia`, which provides graphic primitives without meaning or house values. A document loads it without Scholia:
  - `semeia-icons` registers the icon set. `\semeiaicon[height=..., color=...]{<name>}` draws an icon by its name, the stem of its file, in the colour of its key `color`, by default the colour in force. No icon file sets a colour, and the script `semeia/scripts/semeia-strip-colors` removes the colours of a new icon. `\semeiaDeclareIcon{<name>}{<file>}` registers or overrides a name. A file name raises an error that names `\semeiaDeclareIcon`
  - `semeia-shapes` draws the inline arrow `\semeiaarrow`, the tapered arrow `\pic {semeia taper arrow={...}}`, the halo `\semeiahalo`, the icon badge (`\semeiabadge`, whose key `icon color` colours its icon, and the TikZ style `semeia badge`) and the circled number (`\semeiacircled` and the TikZ style `semeia circled number`)
  - `\semeiasetup{<component>/<key>=<value>}` sets the defaults of both modules
- The manual of `semeia`, in `docs/manual/`, which prints each example as its source, then its drawing

### Changed

- The package states its version, 0.1.0
- The package installs into `tex/latex/semeia/`; formerly the four packages installed into one tree under `tex/latex/scholia/`. Its CTAN archive holds the files that TeX reads, the manual, the README, the change log and the license

### Fixed

- The PDF icons no longer declare a page transparency group, except `minimalist-light-bulb.pdf`, whose drawing uses transparency. A page holds one such group, so pdfTeX warned when a page included more than one icon. The drawing commands of each icon are unchanged. Rendered alone, each icon is identical pixel for pixel. Inside a document, Poppler renders a few edge pixels of some badges differently
