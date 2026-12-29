# Contributing

Contributors must serve one authorized repository outcome. This repository is the sole development checkout for Scholia.

## Before editing

Install the maintainer prerequisites stated in the [installation guide](docs/guide/installation.md). Then, select a task from the [task list](TODO.md).

Read the [source boundary](docs/internals/source-boundary.md) before changing a production file. The record assigns each functionality to its package, module and layer. Assign each new production file to a target unit of the record `tests/targets.yaml` of its package. Apply every Scholia edit in this checkout rather than through a consumer repository or an installed package tree.

## Change scope

Each change must serve one stated outcome. Preserve every public interface outside the authorized change. The [public-surface inventory](docs/internals/public-surface-inventory.md) states which interfaces the package split replaces or deletes.

A focused fixture must exercise the changed behavior. Add each new regression fixture to the list `fixtures` in the build file of its package, such as [the build file of `scholia`](scholia/build.lua). A document case compiles a small document and reads its log or its printed text. Add each new case to the case file `tests/cases.lua` of its package. A fixture or a case that loads several packages belongs to the folder `tests/` of the package among them that requires the others. The check of a package compiles against that package and its requirements alone. A case that loads `scholia-classic` belongs to [the case file of `scholia-classic`](scholia-classic/tests/cases.lua). A rendering change covered by an existing baseline record must also follow the [visual-baseline protocol](docs/internals/visual-baselines.md).

Update the applicable user guide when public behavior changes. Record a user-visible change in the change log `CHANGES.md` of each package that it concerns. When the set of files of a package changes, regenerate the manifest of each package with `l3build manifest`.

The build file of each package holds its version and the table `requirements`. The table gives the minimum date of each package that the package requires. When a package starts to use an interface of a newer release of a required package, raise the date of that package in the table. After that change, `l3build tag --date <date>` writes the dates into the date tests. The check of a package fails while a date test differs from its table, or while a `\RequirePackage` of a module of another package has no date test after it.

## Verification

The standard gate runs from [the build file of the repository](build.lua). The build file checks each package from a clean build, against a tree that holds the package and its requirements alone. The check of a package runs these gates:

- the palette gate of `scholia-classic`;
- the static gate of the production files;
- the regression fixtures and the document cases;
- the audits of the icons and of the string tables;
- the visual baselines.

Then, the build file audits the coverage of the baselines and compiles the complete examples of the manuals against the four installed packages, as written and with the look `scholia-classic`. The following command runs the whole gate:

```sh
conda run -n scholia-tools l3build check
```

The command `l3build check` in a package folder checks that package alone. The target `clean` first empties the folder `build/`, shared by the four packages:

```sh
conda run -n scholia-tools --cwd paideia l3build clean
conda run -n scholia-tools --cwd paideia l3build check
```

The environment `scholia-tools` provides Chromata, which compiles the palette records. The [installation guide](docs/guide/installation.md#requirements-of-a-source-checkout) states how to create it.

To change the target of a former interface, edit its row in the data file `scholia/scripts/rewrite-data.lua`, then regenerate the tables of the [public-surface inventory](docs/internals/public-surface-inventory.md) and the rename tables of the [migration guide](docs/guide/migration.md). The check of `scholia` fails while a table differs from the data file:

```sh
texlua scholia/scripts/rewrite-tables write
```

The modules of the rewrite script stand in `scholia/scripts/rewrite/`, and their golden cases in `scholia/tests/rewrite/cases.lua`. The check of `scholia` runs these cases, and the following command runs them alone, from the folder `scholia/`:

```sh
texlua tests/rewrite/run.lua
```

To change a colour of `scholia-classic`, edit its record in `scholia-classic/palette/`, then refresh the generated layers:

```sh
conda run -n scholia-tools scholia-classic/scripts/palette write
```

Changes to the implementation of the static gate, of the palette gate, of the visual-baseline gate or of the record readers that they share (`support/scholia_records.rb`) must also pass the Ruby tests of the changed unit:

```sh
ruby support/tests/test_scholia_records.rb
ruby support/tests/test_static_boundary.rb
ruby support/tests/test_visual_baseline.rb
conda run -n scholia-tools ruby scholia-classic/tests/test_palette_gate.rb
```

When a baseline record covers changed output, capture every affected page. Inspect each page before promoting a new baseline. The [visual-baseline protocol](docs/internals/visual-baselines.md) defines the commands and the acceptance criteria. When no baseline covers the changed output, compile and inspect every affected regression fixture.

Follow [the commit-message template](.gitmessage). Report the checks run and any gate unavailable on the current machine.
