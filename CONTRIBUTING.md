# Contributing

Contributors must serve one authorized repository outcome. This repository is the sole development checkout for Scholia.

## Before editing

Install the maintainer prerequisites stated in the [installation guide](docs/guide/installation.md). Then, select a task from the [task list](TODO.md).

Read the [source boundary](docs/internals/source-boundary.md) before changing a production file. The record assigns each functionality to its package, module and layer. Apply every Scholia edit in this checkout rather than through a consumer repository or an installed package tree.

## Change scope

Each change must serve one stated outcome. Preserve every public interface outside the authorized change. The [public-surface inventory](docs/internals/public-surface-inventory.md) states which interfaces the package split replaces or deletes.

A focused fixture must exercise the changed behavior. Add each new regression fixture to `regression_test_files` in [the build configuration](build.lua). A rendering change covered by an existing baseline record must also follow the [visual-baseline protocol](docs/internals/visual-baselines.md).

Update the applicable user guide when public behavior changes. Record a user-visible change in [the change log](CHANGES.md). When the set of delivered files changes, update the lists in [the build configuration](build.lua) and regenerate [the package manifest](MANIFEST.md).

## Verification

The standard package gate scans the production files for the syntax that their layer rejects, compiles every regression fixture, audits runtime assets, tests an installed package tree and checks every visual baseline:

```sh
l3build check
```

Changes to the implementation of the static gate, of the visual-baseline gate or of the record readers that both gates share (`scripts/scholia_records.rb`) must also pass the Ruby tests of the changed unit:

```sh
ruby tests/test_scholia_records.rb
ruby tests/test_static_boundary.rb
ruby tests/test_visual_baseline.rb
```

When a baseline record covers changed output, capture every affected page. Inspect each page before promoting a new baseline. The [visual-baseline protocol](docs/internals/visual-baselines.md) defines the commands and the acceptance criteria. When no baseline covers the changed output, compile and inspect every affected regression fixture.

Follow [the commit-message template](.gitmessage). Report the checks run and any gate unavailable on the current machine.
