# Internals

Developer documentation for the project's architecture and implementation. The source boundary and inventories describe the accepted target. The runtime still uses its existing module layout, and the source-work policy records the status of the migration.

- [Source boundary](source-boundary.md): separates pedagogical choices, visual policy, class bindings and package mechanisms
- [Source inventory](source-inventory.md): assigns each runtime file and asset class to the move that preserves its contract
- [Public surface inventory](public-surface-inventory.md): assigns each exported interface to a retained contract or compatibility route
- [Visual baselines](visual-baselines.md): detects unintended rendering changes while source moves between layers
- [Scope audit](refactoring-scope-audit.md): distinguishes completed consumer support from the independent internal source work
- [When source work may resume](refactoring-priority.md): governs when the internal source work may resume
- [Source-work handoff](refactoring-handoff.md): routes the authorized headline repair while preserving the pause on broader source work
