# Contributing

Contributors must serve one authorized repository outcome without expanding the paused source-boundary programme. This repository is the sole development checkout for Scholia.

## Before editing

Install the maintainer prerequisites stated in the [installation guide](docs/guide/installation.md). Then, select an authorized task from the [task list](TODO.md). An unchecked architecture task records possible work but does not authorize that work.

Read the [source-work policy](docs/internals/refactoring-priority.md) before changing a production file. The policy distinguishes focused package work from the paused architecture programme. Apply every Scholia edit in this checkout rather than through a consumer repository or an installed package tree.

## Change scope

Each change must serve one stated outcome. Preserve the package entry point `\usepackage{scholia}` and every public interface outside the authorized change.

A focused fixture must exercise the changed behavior. Add each new regression fixture to `regression_test_files` in [the build configuration](build.lua). A rendering change covered by an existing baseline record must also follow the [visual-baseline protocol](docs/internals/visual-baselines.md).

Update the applicable user guide when public behavior changes. Record a user-visible change in [the change log](CHANGES.md). When the set of delivered files changes, update the lists in [the build configuration](build.lua) and regenerate [the package manifest](MANIFEST.md).

## Verification

The standard package gate compiles every regression fixture, audits runtime assets and tests an installed package tree:

```sh
l3build check
```

Changes to the visual-baseline implementation must also pass its Ruby tests:

```sh
ruby tests/test_visual_baseline.rb
```

When a baseline record covers changed output, capture every affected page. Inspect each page before promoting a new baseline. The [visual-baseline protocol](docs/internals/visual-baselines.md) defines the commands and the acceptance criteria. When no baseline covers the changed output, compile and inspect every affected regression fixture.

Follow [the commit-message template](.gitmessage). Report the checks run and any gate unavailable on the current machine.
