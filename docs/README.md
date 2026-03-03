# Docs Index

Use this folder as the source of truth for product and implementation decisions.

- [architecture.md](/Users/hiteshgorana/Documents/side-projects/flow/docs/architecture.md): system design, module boundaries, SLOs, compatibility, and data policy.
- [features.md](/Users/hiteshgorana/Documents/side-projects/flow/docs/features.md): release-scoped feature list (`v1`, `v1.1`, `later`).
- [ui-ux.md](/Users/hiteshgorana/Documents/side-projects/flow/docs/ui-ux.md): UI surfaces, interaction principles, accessibility, and acceptance criteria.
- [user-flow.md](/Users/hiteshgorana/Documents/side-projects/flow/docs/user-flow.md): end-to-end user journeys and recovery behavior.
- [protocol.md](/Users/hiteshgorana/Documents/side-projects/flow/docs/protocol.md): internal command/event schema and versioning rules.
- [sequence.md](/Users/hiteshgorana/Documents/side-projects/flow/docs/sequence.md): dependency-aware implementation order and release checkpoints.

If behavior changes, update the owning doc first, then update implementation and tests.

## Developer Setup (Bootstrap)

Project bootstrap planning artifacts live in:
- `/tasks/prd-project-setup.md`
- `/tasks/tasks-project-setup.md`

Quick start:
1. `swift --version` (ensure Swift 6+ on macOS).
2. `swift build`
3. `swift test`

If the app target is needed locally:
1. `swift run FlowApp`
