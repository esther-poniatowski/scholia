# Internals

Developer documentation for the project's architecture and implementation. The source boundary and inventories describe the accepted target. The runtime still uses its existing module layout, and the source-work handoff records the status of the migration.

- [Source boundary](source-boundary.md): assigns each functionality to one package, module and layer, and fixes the interfaces between them
- [Source inventory](source-inventory.md): assigns each runtime file and asset class to its target module or to deletion
- [Public surface inventory](public-surface-inventory.md): assigns each exported interface to its target form or to deletion
- [Visual baselines](visual-baselines.md): detects unintended rendering changes while source moves into the target packages
- [Scope audit](refactoring-scope-audit.md): distinguishes completed consumer support from the independent internal source work
- [Source-work handoff](refactoring-handoff.md): routes the next source work from its current state
