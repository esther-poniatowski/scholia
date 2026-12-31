# Changelog of semeia

All notable changes to the package `semeia` are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/), and this package adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [0.1.0] - 2026-12-28

### Added

- The package `semeia`, which provides graphic primitives without meaning or house values. The package can be loaded without Scholia:
  - the icon set is registered by the module `semeia-icons`. An icon is drawn with the command `\semeiaicon[height=..., color=...]{<name>}`, from its name, such as `goal` for the file `semeia-icon-goal.pdf`. It takes the colour of the key `color`, by default the colour in force. No colour is set by the icon files, and the colours of a new icon can be removed by the script `semeia/scripts/semeia-strip-colors`. A name is registered or overridden by the command `\semeiaDeclareIcon{<name>}{<file>}`. A file name raises an error that names this command
  - five shapes are provided by the module `semeia-shapes`: the inline arrow (the command `\semeiaarrow`), the tapered arrow (the TikZ pic `\pic {semeia taper arrow={...}}`), the halo (the command `\semeiahalo`), the icon badge (the command `\semeiabadge`, whose key `icon color` colours its icon, and the TikZ style `semeia badge`) and the circled number (the command `\semeiacircled` and the TikZ style `semeia circled number`)
  - the defaults of both modules are set by the command `\semeiasetup{<component>/<key>=<value>}`
- The manual of `semeia`, in `docs/manual/`, where each example is printed as its source, then its drawing

### Changed

- The version of the package is 0.1.0, as stated in its modules
- The package installs into `tex/latex/semeia/`; formerly the four packages installed into one tree under `tex/latex/scholia/`. Its CTAN archive holds the files read by TeX, the manual, the README, the change log and the license

### Fixed

- A page transparency group is no longer declared by the PDF icons, except by the file `semeia-icon-minimalist-light-bulb.pdf`, whose drawing uses transparency. A page can hold only one such group, so a warning of pdfTeX was raised by a page that included more than one icon. The drawing commands of each icon are unchanged. Rendered alone, each icon is identical pixel for pixel. Inside a document, a few edge pixels of some badges are rendered differently by Poppler
