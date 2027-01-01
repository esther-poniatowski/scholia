# Contributing

Contributors must serve one authorized repository outcome. This repository is the sole development checkout for Scholia.

## Before editing

Install the maintainer prerequisites stated in the [installation guide](docs/guide/installation.md). Then, select a task from the [task list](TODO.md).

Read the [source boundary](docs/internals/source-boundary.md) before changing a production file. Each functionality is assigned to its package, module and layer in that record. Assign each new production file to a target unit of the record `tests/targets.yaml` of its package. Apply every Scholia edit in this checkout rather than through a consumer repository or an installed package tree.

## Change scope

Each change must serve one stated outcome. Preserve every public interface outside the authorized change. The interfaces replaced or deleted by the package split are listed in the [public-surface inventory](docs/internals/public-surface-inventory.md).

The changed behavior must be exercised by a focused fixture. Add each new regression fixture to the list `fixtures` in the build file of its package, such as [the build file of the package `scholia`](scholia/build.lua). A document case compiles a small document and reads its log or its printed text. Add each new case to the case file `tests/cases.lua` of its package. A fixture or a case that loads several packages must stand in the folder `tests/` of the package among them that requires the others. The check of a package compiles against that package and its requirements alone. A case that loads the package `scholia-classic` must stand in [the case file of `scholia-classic`](scholia-classic/tests/cases.lua). A rendering change covered by an existing baseline record must also follow the [visual-baseline protocol](docs/internals/visual-baselines.md).

When a change alters public behavior, that change must also update the user documentation, which consists of:

- the [user guides](docs/guide/);
- the [repository overview](README.md);
- the README, the change log `CHANGES.md` and the manual in `docs/manual/` of each affected package.

The change log records each user-visible change. When the set of files of a package changes, regenerate the manifest of each package with the command `l3build manifest`.

The version of each package is set in its build file, which also holds the table `requirements`. The minimum date of each required package is given in that table. When a package starts to use an interface of a newer release of a required package, raise the date of that package in the table. After that change, the dates must be written into the date tests by the command `l3build tag --date <date>`. The check of a package fails while a date test differs from its table, or while a command `\RequirePackage` for a module of another package has no date test after it.

## Verification

The standard gate runs from [the build file of the repository](build.lua). Each package is checked from a clean build, against a tree that holds the package and its requirements alone. The check of a package consists of these gates:

- the palette gate of the package `scholia-classic`;
- the static gate of the production files;
- the regression fixtures and the document cases;
- the audits of the icons and of the string tables;
- the visual baselines.

After the checks of the four packages, the coverage of the baselines is audited by the build file of the repository. The complete examples of the manuals are also compiled by that file against the four installed packages, as written and with the look `scholia-classic`. The whole gate can be run by the following command:

```sh
conda run -n scholia-tools l3build check
```

One package can be checked alone by the command `l3build check`, run in the folder of that package. That check should start from an empty folder `build/`, shared by the four packages and emptied by the target `clean`:

```sh
conda run -n scholia-tools --cwd paideia l3build clean
conda run -n scholia-tools --cwd paideia l3build check
```

The palette records are compiled by the tool Chromata, provided by the conda environment `scholia-tools` named in these commands. The creation of that environment is described in the [installation guide](docs/guide/installation.md#requirements-of-a-source-checkout).

To change the target of a former interface, edit its row in the data file `scholia/scripts/rewrite-data.lua`, then regenerate the tables of the [public-surface inventory](docs/internals/public-surface-inventory.md) and the rename tables of the [migration guide](docs/guide/migration.md). The check of the package `scholia` fails while a table differs from the data file:

```sh
texlua scholia/scripts/rewrite-tables write
```

The modules of the rewrite script stand in the folder `scholia/scripts/rewrite/`, and their golden cases in the file `scholia/tests/rewrite/cases.lua`. These cases are run by the check of the package `scholia`, and can be run alone, from the folder `scholia/`, by the following command:

```sh
texlua tests/rewrite/run.lua
```

To change a colour of the look `scholia-classic`, edit its record in the folder `scholia-classic/palette/`, then refresh the generated layers:

```sh
conda run -n scholia-tools scholia-classic/scripts/palette write
```

Changes to the implementation of the static gate, of the palette gate, of the visual-baseline gate or of the record readers shared by these gates (file `support/scholia_records.rb`) must also pass the Ruby tests of the changed unit:

```sh
ruby support/tests/test_scholia_records.rb
ruby support/tests/test_static_boundary.rb
ruby support/tests/test_visual_baseline.rb
conda run -n scholia-tools ruby scholia-classic/tests/test_palette_gate.rb
```

When changed output is covered by a baseline record, capture every affected page. Inspect each page before promoting a new baseline. The commands and the acceptance criteria are defined in the [visual-baseline protocol](docs/internals/visual-baselines.md). When the changed output is covered by no baseline, compile and inspect every affected regression fixture.

Follow [the commit-message template](.gitmessage). Report the checks run and any gate unavailable on the current machine.
