# Internals

Developer documentation for the project's architecture and implementation. The source boundary and the inventories describe the packages of the repository and the replacement of each former interface. The source-work handoff records the remaining work.

- [Source boundary](source-boundary.md): assigns each functionality to one package, module and layer, and fixes the interfaces between them
- [Source inventory](source-inventory.md): traces each file of the former source tree to its replacement, and each target unit to its former source
- [Public surface inventory](public-surface-inventory.md): assigns each exported interface of the former package to its replacement or to deletion
- [Visual baselines](visual-baselines.md): detects unintended rendering changes
- [Scope audit](refactoring-scope-audit.md): distinguishes completed consumer support from the independent internal source work
- [Source-work handoff](refactoring-handoff.md): routes the next source work from its current state
