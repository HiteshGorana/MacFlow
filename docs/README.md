# Docs Index

Use this folder as the source of truth for product and implementation decisions.

- [architecture.md](/Users/hiteshgorana/Documents/side-projects/flow/docs/architecture.md): system design, module boundaries, SLOs, compatibility, and data policy.
- [features.md](/Users/hiteshgorana/Documents/side-projects/flow/docs/features.md): release-scoped feature list (`v1`, `v1.1`, `later`).
- [ui-ux.md](/Users/hiteshgorana/Documents/side-projects/flow/docs/ui-ux.md): UI surfaces, interaction principles, accessibility, and acceptance criteria.
- [user-flow.md](/Users/hiteshgorana/Documents/side-projects/flow/docs/user-flow.md): end-to-end user journeys and recovery behavior.
- [protocol.md](/Users/hiteshgorana/Documents/side-projects/flow/docs/protocol.md): internal command/event schema and versioning rules.
- [sequence.md](/Users/hiteshgorana/Documents/side-projects/flow/docs/sequence.md): dependency-aware implementation order and release checkpoints.
- [dev-handoff.md](/Users/hiteshgorana/Documents/side-projects/flow/docs/dev-handoff.md): current runtime baseline, stable command context, and smoke test checklist for agent handoff.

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

## macOS Privacy Testing (Recommended)

Running `swift run FlowApp` can attribute permissions to `Terminal/iTerm` instead of Flow.  
For proper permission onboarding/recovery testing, run as a bundled app:

1. `./scripts/run-dev-app-bundle.sh`

This launches `.build/Flow.app` with:
- a stable bundle id (`com.flowapp.dev`, override with `FLOW_BUNDLE_ID`)
- `NSMicrophoneUsageDescription`
- `NSSpeechRecognitionUsageDescription`

If permission state gets stuck, reset TCC:
1. `tccutil reset Microphone com.flowapp.dev`
2. `tccutil reset SpeechRecognition com.flowapp.dev`
3. `tccutil reset Accessibility com.flowapp.dev`
