# Visual baselines

The protocol protects the rendering of Scholia while its source moves into the packages of the [source boundary](source-boundary.md). The protocol implements the pixel comparison of the behavior and visual gate. That gate is defined in the source boundary, with the other acceptance gates.

## Coverage model

Each target unit receives a persistent identifier in the target record `tests/targets.yaml` of its package. Each identifier is assigned to one gate in the coverage registry. Visual identifiers must occur in committed image records. Nonvisual entries must name their governing checks. Their reasons must explain why the contract cannot be tested by pixels.

However, a visual state can still lack a source, such as a plain skin before its slice. The registry entry of such a state must hold the key `pending`. Its value names the task of the [task list](../../TODO.md) that creates the source. That task must capture the baseline of the identifier in the change that creates the source. The same change must delete the key `pending`.

Six states of an identifier are rejected by the audit form of the command `support/visual-baseline`:

- an inventory identifier absent from the coverage registry;
- a registry identifier absent from the inventory;
- a visual identifier absent from every committed image record and without the key `pending`;
- a pending identifier whose task is not open in the task list;
- a pending identifier that occurs in a committed image record;
- a nonvisual identifier that occurs in a committed image record.

One rendered page can cover two or more visual identifiers. One identifier can also require two or more pages or states. Therefore, each image record must list the exact identifiers exercised by its page.

## Files

The coverage registry at `tests/visual-baselines/coverage.yaml` is authoritative. Baseline records must use the path pattern `<package>/tests/visual-baselines/<family>/<adapter>/baseline.yaml`. Committed images must remain beside their record. Candidate images and visual diffs stay in the ignored directory `build/visual-baselines/`.

A complete baseline record contains these units:

| Unit | Purpose |
| --- | --- |
| fixture | names one repository-relative TeX fixture |
| toolchain | pins each executable and the external TeX inputs |
| resolution | fixes rasterization at 144 dots per inch |
| images | assigns selected pages, image paths and hashes to visual target identifiers |

The packages set no document font. Therefore, the preamble of each `article` fixture must set the sans-serif family, the font of the maintained documents. The sans-serif family of the headings of the package `scholia-classic` is checked by the case `classic-heading-family.tex` of the case file `scholia-classic/tests/cases.lua`, which keeps the serif default for this purpose.

The toolchain block records:

- the builder and engine;
- the TeX Live revision and external-input digest;
- the rasterizer and comparator.

The external-input digest is computed by the command from the fresh recorder file, in four steps:

1. discard generated outputs and repository files;
2. replace the local TeX root with logical paths;
3. hash each unique input file;
4. sort and hash the logical-path records.

The resulting digest remains equal when the same TeX files occupy different absolute roots.

When a fixture is rewritten by a move, the fixture can read another set of external files. For example, a fixture that leaves the former entry point no longer reads the packages loaded by this entry point. Then the digest of the rewritten fixture differs, while the TeX Live revision stays the same, and the record is rejected by the check. The maintainer must capture the rewritten fixture and compare each candidate image with its committed image. The move passes when every other toolchain field is equal and no page has an unequal pixel. Then only the digest of the record is rewritten, by the promote form.

## Commands

Candidate images are captured with the capture form, `support/visual-baseline capture <record>`, which builds the fixture in a clean build directory. These images and a candidate record go to the ignored build tree. Every candidate image must be inspected by a maintainer before the promote form is run.

The declared record is replaced with its last captured candidate by the promote form, `support/visual-baseline promote <record>`. First, this form builds the fixture from the current sources and renders each declared page again. Each candidate image must equal its page as rendered now. The recorded digest covers only the external TeX inputs. Therefore, a change to a repository source leaves every recorded check of a prior candidate intact. A stale candidate is revealed only by the pages rendered now. A stale candidate fails. Then, each differing page is listed with its count of unequal pixels, and one diff image per page is written under `build/visual-baselines/promotions/`. An interrupted replacement remains recoverable through a temporary copy and a backup. This form must be run only after visual review.

The current rendering is compared with a committed record by the check form, `support/visual-baseline check <record>`, which reads the record without writing it. The comparison follows four steps:

1. rebuild the fixture with the recorded toolchain;
2. rasterize the selected pages;
3. compare image widths, heights and decoded channel sets;
4. count pixels with unequal channel values.

One unequal pixel fails the check. A failed check reports the unequal-pixel count and the diff path of each differing page. A passed check reports the count, 0, and both image hashes of each page.

The coverage of the target units is verified by the audit form, `support/visual-baseline audit`, which compares the target records of the four packages, the coverage registry and the committed image records. The audit succeeds after each target has one gate and each visual target has an image or an open pending task. Each pending identifier is listed with its task in the report of the audit.

The command admits only the engine `pdflatex` and owns its fixed invocation templates. Records must name each tool and its release. Records must never store shell commands. Every path must remain relative to its declared repository area. These inputs are rejected by the parser:

- absolute paths and parent traversal;
- unknown or duplicate keys;
- aliases and unsupported syntax.

## Baseline changes

When source moves, maintainers must run the check with the recorded toolchain. The check cannot update a baseline.

An intentional rendering change must use capture in a separate reviewed change. The visual review must compare committed images, candidate images and generated diffs. Once the reviewers have accepted the images, the candidate can be installed with the promote form.

A toolchain upgrade must also use a separate change. That change must update all affected baselines together. The new records must identify each changed tool exactly and give new external-input digests. Every regenerated image must be inspected by the reviewers, including images whose decoded pixels remain equal.

## Build gate

The focused fixtures of each package are registered in the list `fixtures` of its build file. Therefore, each fixture is compiled by the tool `l3build` independently of the visual command. The document date is fixed by the visual command in every build, through the variable `SOURCE_DATE_EPOCH`. The tool `l3build` fixes the same date when it compiles the fixtures. Therefore, the bytes of a committed fixture PDF change only when its pages change.

After compiling the fixtures, the check of a package compares every committed record of that package with its rendering. For this purpose, it runs the check form without a record, with the options `--package` and `--tree`. The tree given by the second option holds the package and its requirements, and each build of a fixture reads that tree alone. Without the option `--tree`, a build reads the sources of the four packages. The coverage registry spans the four packages. Therefore, the audit is skipped by the check of a package, and run by the build file of the repository after the checks of the packages. In both runs, a failed audit or one unequal pixel fails the build. The check also fails when the toolchain of the machine differs from the recorded toolchain. Therefore, a toolchain upgrade must update the records first, in a [separate change](#baseline-changes).
