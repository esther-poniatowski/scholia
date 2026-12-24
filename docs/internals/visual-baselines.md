# Visual baselines

The protocol protects the rendering of Scholia while its source moves into the packages of the [source boundary](source-boundary.md). The protocol implements the pixel comparison of the behavior and visual gate. The record defines that gate and the other acceptance gates.

## Coverage model

Each target unit receives a persistent identifier in the target record `tests/targets.yaml` of its package. The coverage registry assigns one gate to each identifier. Visual identifiers must occur in committed image records. Nonvisual entries name their governing checks. Their reasons explain why pixels cannot test the contract.

However, a visual state may have no source yet, such as a plain skin before its slice. The identifier of such a state holds the key `pending`. Its value names the task of the [task list](../../TODO.md) that creates the source. That task must capture the baseline of the identifier in the change that creates the source. The same change must delete the key `pending`.

The command rejects five states:

- an inventory identifier absent from the coverage registry;
- a registry identifier absent from the inventory;
- a visual identifier absent from every committed image record and without the key `pending`;
- a pending identifier whose task is not open in the task list;
- a pending identifier that occurs in a committed image record.

One rendered page may cover two or more visual identifiers. One identifier may also require two or more pages or states. Therefore, each image record lists the exact identifiers exercised by its page.

## Files

The coverage registry at `tests/visual-baselines/coverage.yaml` is authoritative. Baseline records use the path pattern `<package>/tests/visual-baselines/<family>/<adapter>/baseline.yaml`. Committed images remain beside their record. Candidate images and visual diffs stay in the ignored directory `build/visual-baselines/`.

A complete baseline record contains these units:

| Unit | Purpose |
| --- | --- |
| fixture | names one repository-relative TeX fixture |
| toolchain | pins each executable and the external TeX inputs |
| resolution | fixes rasterization at 144 dots per inch |
| images | assigns selected pages, image paths and hashes to visual target identifiers |

The packages set no document font. Therefore, the preamble of each `article` fixture sets the sans-serif family, the font of the maintained documents. The case `classic-heading-family.tex` of `scholia-classic/tests/cases.lua` keeps the serif default instead. That case checks that the headings of `scholia-classic` stay in sans serif.

The toolchain block records:

- the builder and engine;
- the TeX Live revision and external-input digest;
- the rasterizer and comparator.

The fresh recorder file supplies the external-input digest. The command constructs the digest in four steps:

1. discard generated outputs and repository files;
2. replace the local TeX root with logical paths;
3. hash each unique input file;
4. sort and hash the logical-path records.

The resulting digest remains equal when the same TeX files occupy different absolute roots.

When a move rewrites a fixture, the fixture can read another set of external files. For example, a fixture that leaves the former entry point no longer reads the packages that this entry point loaded. Then the digest of the rewritten fixture differs, while the TeX Live revision stays the same, and the check rejects the record. The maintainer captures the rewritten fixture and compares each candidate image with its committed image. The move passes when every other toolchain field is equal and no page has an unequal pixel. Then the promote form rewrites only the digest of the record.

## Commands

The capture form `support/visual-baseline capture <record>` builds the fixture in a clean build directory. Candidate images and a candidate record go to the ignored build tree. A maintainer inspects every candidate image before running the promote form.

The promote form `support/visual-baseline promote <record>` replaces the declared record with its last captured candidate. First, it builds the fixture from the current sources and renders each declared page again. Each candidate image must equal its page as rendered now. The recorded digest covers only the external TeX inputs. Therefore, a change to a repository source leaves every recorded check of a prior candidate intact. Only the pages rendered now reveal a stale candidate. A stale candidate fails. Then, the command lists each differing page with its count of unequal pixels. The command writes one diff image per page under `build/visual-baselines/promotions/`. A temporary copy and a backup make an interrupted replacement recoverable. Maintainers run this form only after visual review.

The check form `support/visual-baseline check <record>` reads without writing. The command follows four steps:

1. rebuild the fixture with the recorded toolchain;
2. rasterize the selected pages;
3. compare image widths, heights and decoded channel sets;
4. count pixels with unequal channel values.

One unequal pixel fails the check. The report gives both image hashes, the unequal-pixel count and the diff path.

The audit form `support/visual-baseline audit` compares the target records of the four packages, the coverage registry and the committed image records. The audit succeeds after each target has one gate and each visual target has an image or an open pending task. The report lists each pending identifier with its task.

The command admits only the engine `pdflatex` and owns its fixed invocation templates. Records name each tool and its release. Records never store shell commands. Every path remains relative to its declared repository area. The parser rejects these inputs:

- absolute paths and parent traversal;
- unknown or duplicate keys;
- aliases and unsupported syntax.

## Baseline changes

When source moves, maintainers run the check with the recorded toolchain. The check cannot update a baseline.

An intentional rendering change uses capture in a separate reviewed change. The visual review compares committed images, candidate images and generated diffs. Once reviewers accept the images, maintainers install the candidate with the promote form.

A toolchain upgrade also uses a separate change. That change updates all affected baselines together. The new records identify each changed tool exactly and give new external-input digests. Reviewers inspect every regenerated image, including images whose decoded pixels remain equal.

## Build gate

The build file of each package registers its focused fixtures under `fixtures`. Therefore, `l3build` compiles each fixture independently of the visual command. The two interaction fixtures use a fixed document date before entering the baseline set.

After compiling the fixtures, the check of a package runs the check form without a record, with the options `--package` and `--tree`. The form then checks every committed record of that package. The given tree holds the package and its requirements, and each build of a fixture reads that tree alone. Without the option `--tree`, a build reads the sources of the four packages. The coverage registry spans the four packages. Therefore, the check of a package skips the audit, and the build file of the repository runs the audit after the checks of the packages. In both runs, a failed audit or one unequal pixel fails the build. The check also fails when the toolchain of the machine differs from the recorded toolchain. Therefore, a toolchain upgrade must update the records first, in a [separate change](#baseline-changes).
