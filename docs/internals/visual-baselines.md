# Visual baselines

The rendering of Scholia is protected by this protocol while the source moves into the packages of the [source boundary](source-boundary.md). The pixel comparison of the behavior and visual gate is implemented by the same protocol. That gate is defined in the source boundary, with the other acceptance gates.

## Coverage model

Each target unit receives a persistent identifier in the target record `tests/targets.yaml` of its package. Each identifier is assigned to one gate in the coverage registry. Visual identifiers must occur in committed image records. In each nonvisual entry, the governing checks must be named, with the reason why the contract cannot be tested by pixels.

However, a visual state can still lack a source, such as a plain skin before its slice. Such a state must be marked in its registry entry by the key `pending`. The value of this key is the name of the task, in the [task list](../../TODO.md), by which the source is created. The baseline of the identifier must be captured by that task, in the change in which the source is created. The key `pending` must be deleted in the same change.

Six states of an identifier are rejected by the audit form of the command `support/visual-baseline`:

- an inventory identifier absent from the coverage registry;
- a registry identifier absent from the inventory;
- a visual identifier absent from every committed image record and without the key `pending`;
- a pending identifier whose task is not open in the task list;
- a pending identifier that occurs in a committed image record;
- a nonvisual identifier that occurs in a committed image record.

Two or more visual identifiers can be covered by one rendered page. One identifier can also require two or more pages or states. Therefore, the exact identifiers exercised by a page must be listed in the image record of that page.

## Files

The coverage registry at `tests/visual-baselines/coverage.yaml` is authoritative. Baseline records must use the path pattern `<package>/tests/visual-baselines/<family>/<adapter>/baseline.yaml`. Committed images must remain beside their record. Candidate images and visual diffs stay in the ignored directory `build/visual-baselines/`.

A complete baseline record contains these units:

| Unit | Purpose |
| --- | --- |
| fixture | names one repository-relative TeX fixture |
| toolchain | pins each executable and the external TeX inputs |
| resolution | fixes rasterization at 144 dots per inch |
| images | assigns selected pages, image paths and hashes to visual target identifiers |

No document font is set by the packages. Therefore, the sans-serif family, the font of the maintained documents, must be set in the preamble of each `article` fixture. The sans-serif family of the headings of the package `scholia-classic` is checked by the case `classic-heading-family.tex` of the case file `scholia-classic/tests/cases.lua`. For this purpose, the serif default is kept in this case.

The following elements are recorded in the toolchain block:

- the builder and engine;
- the TeX Live revision and external-input digest;
- the rasterizer and comparator.

The external-input digest is computed by the command from the fresh recorder file, in four steps:

1. discard generated outputs and repository files;
2. replace the local TeX root with logical paths;
3. hash each unique input file;
4. sort and hash the logical-path records.

The resulting digest remains equal when the same TeX files are stored under different absolute roots.

When a fixture is rewritten by a move, the fixture can read another set of external files. For example, a fixture that leaves the former entry point no longer reads the packages loaded by this entry point. Then the digest of the rewritten fixture differs, while the TeX Live revision stays the same, and the record is rejected by the check. The maintainer must capture the rewritten fixture and compare each candidate image with its committed image. The move passes when every other toolchain field is equal and no page has an unequal pixel. Then only the digest of the record is rewritten, by the promote form.

## Commands

Candidate images are captured with the capture form, `support/visual-baseline capture <record>`, from a build of the fixture in a clean build directory. These images and a candidate record are written to the ignored build tree. Every candidate image must be inspected by a maintainer before the promote form is run.

The declared record is replaced with its last captured candidate by the promote form, `support/visual-baseline promote <record>`. First, the fixture is built from the current sources, and each declared page is rendered again. Each candidate image must equal its page as rendered now. Only the external TeX inputs are covered by the recorded digest. Therefore, every recorded check of a prior candidate remains intact after a change to a repository source. A stale candidate is revealed only by the pages rendered now. A stale candidate fails. Then, each differing page is listed with its count of unequal pixels, and one diff image per page is written under `build/visual-baselines/promotions/`. An interrupted replacement remains recoverable through a temporary copy and a backup. This form must be run only after visual review.

The current rendering is compared with a committed record by the check form, `support/visual-baseline check <record>`, without any change to the record. The comparison follows four steps:

1. rebuild the fixture with the recorded toolchain;
2. rasterize the selected pages;
3. compare image widths, heights and decoded channel sets;
4. count pixels with unequal channel values.

The check fails on one unequal pixel. After a failed check, the unequal-pixel count and the diff path of each differing page are reported. After a passed check, the count, 0, and both image hashes of each page are reported.

The coverage of the target units is verified by the audit form, `support/visual-baseline audit`, through a comparison of the target records of the four packages, the coverage registry and the committed image records. The audit succeeds after each target has one gate and each visual target has an image or an open pending task. Each pending identifier is listed with its task in the report of the audit.

Only the engine `pdflatex` is admitted by the command. The fixed invocation templates belong to the command. Each tool and its release must be named in the records. Shell commands must never be stored in the records. Every path must remain relative to its declared repository area. These inputs are rejected by the parser:

- absolute paths and parent traversal;
- unknown or duplicate keys;
- aliases and unsupported syntax.

## Baseline changes

When source moves, maintainers must run the check with the recorded toolchain. A baseline cannot be updated by the check.

The images of an intentional rendering change must be captured with the capture form, in a separate reviewed change. Committed images, candidate images and generated diffs must be compared in the visual review. Once the images have been accepted by the reviewers, the candidate can be installed with the promote form.

A toolchain upgrade must also be made in a separate change. All affected baselines must be updated together in that change. In the new records, each changed tool must be identified exactly, and new external-input digests must be given. Every regenerated image must be inspected by the reviewers, including images whose decoded pixels remain equal.

## Build gate

The focused fixtures of each package are registered in the list `fixtures` of its build file. Therefore, each fixture is compiled by the tool `l3build` independently of the visual command. The document date is fixed by the visual command in every build, through the variable `SOURCE_DATE_EPOCH`. The same date is fixed by the tool `l3build` when the fixtures are compiled. Therefore, the bytes of a committed fixture PDF change only when its pages change.

After the fixtures are compiled, every committed record of a package is compared with the current rendering, in the check of that package. For this purpose, the check form is run without a record, with the options `--package` and `--tree`. The package and its requirements are held in the tree given by the second option, and only that tree is read by each build of a fixture. Without the option `--tree`, the sources of the four packages are read by a build. The coverage registry spans the four packages. Therefore, the audit is skipped by the check of a package, and run by the build file of the repository after the checks of the packages. In both runs, the build fails on a failed audit or on one unequal pixel. The check also fails when the toolchain of the machine differs from the recorded toolchain. Therefore, for a toolchain upgrade, the records must be updated first, in a [separate change](#baseline-changes).
