# Scope audit for Scholia source work

**Status:** Completed. The end of the pause is described in the [outcome](#^outcome).

Scholia now supports Geonexus through its portable runtime. By contrast, three architecture commits prepared a broader redesign of Scholia's source tree. Therefore, this audit separates the completed consumer support from that independent programme and informed the source-work policy that paused that programme until 2026-12-05.

## Question

Does Geonexus need Scholia to adopt the [four-layer source boundary](source-boundary.md)?

Geonexus needs a task only if it cannot consume Scholia correctly without that task. Tasks that make Scholia easier to extend belong to Scholia's own roadmap.

## Geonexus support

Since commit `95202d1`, the complete runtime tree can be installed by the standard build system. The public package entry point is tested by the installed-use check, which builds a file through it. Therefore, Geonexus can load Scholia without a nested source checkout or a private checkout path.

The three architecture commits address a different defect. Current source files assign some choices to more than one concern:

- pedagogical behavior;
- visual policy;
- package mechanics;
- document-class effects.

Each concern is assigned to one of four layers by the source-boundary record. Geonexus does not need that split to resolve or use the package.

## How the scope grew

Commit `95202d1` ends the consumer-support phase. Commit `7ef185b` begins the source redesign.

| Checkpoint | Role | Production source moved |
| --- | --- | --- |
| Commit `95202d1` | installs the complete runtime package and tests installed use | no |
| Commit `7ef185b` | defines the four-layer source boundary | no |
| Commit `e35067c` | assigns source and public surfaces to owners | no |
| Commit `8727fc9` | pilots a strict visual-regression gate | no |

The proposed redesign is prepared by three records, which make it reviewable and safer to execute:

- The [source inventory](source-inventory.md) assigns existing files to target owners.
- The [public-surface inventory](public-surface-inventory.md) assigns each exported interface to its target form or to deletion.
- The [visual-baseline protocol](visual-baselines.md) protects rendered output during future source moves.

These records prepare future source moves. Production files remain in their existing directories.

## Cause of the drift

The work crossed its original boundary through four steps:

1. Portable package work exposed how Scholia mixes concerns.
2. The work reframed the mixed concerns as a repository-wide ownership problem.
3. That problem was first addressed by a renderer-contract model, which required exhaustive inventories and new gates. That model was later replaced by the block grammar.
4. Work continued without comparing the expanded scope with the consumer need already satisfied.

The architecture problem remains valid. However, the work lacked a checkpoint. That checkpoint should have separated the solved consumer problem from the broader package design.

## Strongest alternative

The strongest alternative is to complete all visual baselines before the pause. That route preserves more current output before future source moves. However, the remaining fixture work is identified in the inventories. A long pause might also make the captured images stale.

This coverage might be needed independently by routine Scholia work. Without that need, completing the visual gate does not make the current checkpoint safer. Therefore, the repository can pause now without extending the drift.

## Conclusion

Geonexus can consume Scholia through the portable runtime. By contrast, the three architecture commits prepare an independent redesign. Since production files remain in their existing directories, the present checkpoint is recoverable. Therefore, further architecture work requires a current Scholia goal and explicit approval.

The general lesson concerns scope. A local fix can grow into a repository-wide programme. In that event, the expanded work must be approved by the researcher. Only then may work continue.

## Outcome

The researcher authorized the source work on 2026-12-05. The goal of the work is to migrate maintained documents to each new interface that improves their setup. As fixed in the [source boundary](source-boundary.md), the repository is now split into four packages: `semeia`, `scholia`, `scholia-classic` and `paideia`. The strongest alternative of this audit became the first task: the visual baselines precede every source move. The current state is recorded in the [source-work handoff](refactoring-handoff.md).

^outcome
