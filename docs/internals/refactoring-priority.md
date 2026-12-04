# When source work may resume

**Status:** Accepted.

Scholia source files must remain in their current tree until the researcher explicitly approves further architecture work. The [scope audit](refactoring-scope-audit.md) shows that portable runtime support already satisfies Geonexus. Therefore, the researcher must prioritize the broader redesign separately.

## Paused work

The pause covers every task that implements the [source-boundary plan](source-boundary.md):

- unfinished boundary gates;
- core contracts and static checks;
- vertical feature slices;
- residual-layer moves;
- the final source audit.

The [task list](../../TODO.md) records this scope. An unchecked item does not authorize work.

## Permitted work

The pause leaves normal package work active. A concrete need may allow maintainers to:

- publish a release or repair an install path;
- preserve an interface required by an active consumer;
- repair a defect with focused regression coverage;
- correct documentation that describes current behavior.

Each change must serve only its stated goal. Touching a source file does not authorize the corresponding architecture slice.

## When work may resume

Resume the internal source work only when both tests pass:

1. A current Scholia goal shows that the proposed source split is the appropriate remedy.
2. The researcher explicitly approves the full programme or a bounded part of it.

The first test passes when Scholia has:

- a committed second theme;
- a blocked necessary change;
- repeated boundary defects.

By contrast, a checklist or elapsed time cannot substitute for the two tests.

Once the researcher approves the work, the maintainer must revalidate these inputs before moving production source:

- repository state;
- public consumers;
- source and public-surface inventories;
- compatibility choices;
- regression gates.

The revalidated inputs constrain approved work. Those inputs cannot authorize the work.

A goal may concern only shared visual tokens. For such a goal, compare the full plan with a plan that extracts only tokens. Use the four-layer model only when the goal requires replaceable feature geometry.

## Development checkout

This repository remains the sole development checkout. Consumer repositories may declare Scholia and resolve it locally. However, maintainers must not edit Scholia through those repositories. All Scholia changes use this checkout and its own tests.

## Separate defects

The horizontal Beamer headline overflow was repaired in commit `4121fd4`. The wrapped-banner clipping issue and the typed-page global page style remain separate defects. The current [visual baseline](visual-baselines.md) covers the typed-page behavior on the cards fixture.

## Retained work

The committed boundary records, inventories, and visual-baseline pilot remain useful. The repository needs no rollback.
