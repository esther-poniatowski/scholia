# Scope audit for Scholia source work

**Status:** Completed. The end of the pause is described in the [outcome](#^outcome).

Geonexus is now supported by the portable runtime of Scholia. By contrast, a broader redesign of Scholia's source tree was prepared by three architecture commits. Therefore, the completed consumer support is separated in this audit from that independent programme. The programme was paused until 2026-12-05 by the source-work policy informed by this audit.

## Question

Does Geonexus need Scholia to adopt the [four-layer source boundary](source-boundary.md)?

A task is needed by Geonexus only if Scholia cannot be consumed correctly without that task. Tasks that make Scholia easier to extend belong to Scholia's own roadmap.

## Geonexus support

Since commit `95202d1`, the complete runtime tree can be installed by the standard build system. The public package entry point is tested by the installed-use check, in which a file is built through this entry point. Therefore, Scholia can be loaded by Geonexus without a nested source checkout or a private checkout path.

A different defect is addressed by the three architecture commits. Some choices are assigned by the current source files to more than one concern:

- pedagogical behavior;
- visual policy;
- package mechanics;
- document-class effects.

Each concern is assigned to one of four layers by the source-boundary record. That split is not required for Geonexus to resolve or use the package.

## How the scope grew

The consumer-support phase ends with commit `95202d1`. The source redesign begins with commit `7ef185b`.

| Checkpoint | Role | Production source moved |
| --- | --- | --- |
| Commit `95202d1` | installs the complete runtime package and tests installed use | no |
| Commit `7ef185b` | defines the four-layer source boundary | no |
| Commit `e35067c` | assigns source and public surfaces to owners | no |
| Commit `8727fc9` | pilots a strict visual-regression gate | no |

The proposed redesign becomes reviewable and safer to execute through three preparatory records:

- the [source inventory](source-inventory.md), in which existing files are assigned to target owners;
- the [public-surface inventory](public-surface-inventory.md), in which each exported interface is assigned to its target form or to deletion;
- the [visual-baseline protocol](visual-baselines.md), by which rendered output is protected during future source moves.

Future source moves are prepared by these records. Production files remain in their existing directories.

## Cause of the drift

The original boundary of the work was crossed through four steps:

1. The mixing of concerns in Scholia was exposed by the portable package work.
2. The mixed concerns were reframed in this work as a repository-wide ownership problem.
3. That problem was first addressed by a renderer-contract model, which required exhaustive inventories and new gates. That model was later replaced by the block grammar.
4. The work continued without a comparison between the expanded scope and the consumer need already satisfied.

The architecture problem remains valid. However, a checkpoint was missing from the work. At that checkpoint, the solved consumer problem should have been separated from the broader package design.

## Strongest alternative

The strongest alternative is to complete all visual baselines before the pause. By that route, a larger share of the current output is preserved before future source moves. However, the remaining fixture work is identified in the inventories. The captured images might also become stale during a long pause.

This coverage might be needed independently by routine Scholia work. Without that need, the current checkpoint is not made safer by the completion of the visual gate. Therefore, the repository can pause now without extending the drift.

## Conclusion

Scholia can be consumed by Geonexus through the portable runtime. By contrast, an independent redesign is prepared by the three architecture commits. Since production files remain in their existing directories, the present checkpoint is recoverable. Therefore, further architecture work requires a current Scholia goal and explicit approval.

The general lesson concerns scope. A local fix can grow into a repository-wide programme. In that event, the expanded work must be approved by the researcher. Only then may work continue.

## Outcome

The source work was authorized by the researcher on 2026-12-05. The goal of the work is to migrate maintained documents to each new interface by which their setup is improved. As fixed in the [source boundary](source-boundary.md), the repository is now split into four packages: `semeia`, `scholia`, `scholia-classic` and `paideia`. The strongest alternative of this audit became the first task: the visual baselines precede every source move. The current state is recorded in the [source-work handoff](refactoring-handoff.md).

^outcome
