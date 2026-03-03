## Relevant Files

- macos/Features/Permissions/ - Feature UI/state surface for Permission Onboarding + Recovery.
- macos/Core/ - Core service logic for PermissionService + recovery actions.
- tests/unit/permission-onboarding-recoveryTests.swift - Unit tests for core logic and state transitions.
- tests/integration/permission-onboarding-recoveryIntegrationTests.swift - Integration coverage for happy path and recovery path.
- docs/protocol.md - Command/event contract updates if message behavior changes.
- docs/features.md - Scope verification (v1) and behavior alignment.

### Notes

- This task file is generated from tasks/prd-permission-onboarding-recovery.md.
- Release scope target: v1.
- Keep implementation aligned with docs/architecture.md and docs/ui-ux.md.

## Instructions for Completing Tasks

IMPORTANT: As you complete each task, check it off by changing - [ ] to - [x].
Update this file after each sub-task completion.

## Tasks

- [ ] 0.0 Create feature branch
  - [ ] 0.1 Create and checkout a branch (for example: git checkout -b feature/permission-onboarding-recovery)

- [ ] 1.0 Review PRD and lock acceptance criteria for Permission Onboarding + Recovery
  - [ ] 1.1 Read tasks/prd-permission-onboarding-recovery.md and copy acceptance criteria into implementation notes.
  - [ ] 1.2 Confirm in-scope and out-of-scope behavior against docs/features.md (v1).
  - [ ] 1.3 Identify protocol, UX, and architecture dependencies before coding.

- [ ] 2.0 Implement core Permission Onboarding + Recovery behavior in macOS modules
  - [ ] 2.1 Add/modify core services under macos/Core for PermissionService + recovery actions.
  - [ ] 2.2 Wire command/event interactions to follow docs/protocol.md where applicable.
  - [ ] 2.3 Add state persistence/config handling needed for this feature.

- [ ] 3.0 Integrate UI/UX states and user-facing controls for Permission Onboarding + Recovery
  - [ ] 3.1 Implement SwiftUI states/components in macos/Features/Permissions/.
  - [ ] 3.2 Add user feedback for active, success, and error states.
  - [ ] 3.3 Validate keyboard accessibility and VoiceOver labels for new controls.

- [ ] 4.0 Add unit/integration coverage and failure-path handling
  - [ ] 4.1 Add unit tests for feature logic, edge conditions, and state transitions.
  - [ ] 4.2 Add integration tests covering the primary flow and at least one failure/recovery path.
  - [ ] 4.3 Verify transcript preservation/no data loss behaviors where applicable.

- [ ] 5.0 Validate against performance/privacy guardrails and update docs
  - [ ] 5.1 Run feature QA checklist and confirm expected behavior in target apps.
  - [ ] 5.2 Check performance/privacy expectations against AGENTS.md and docs/architecture.md.
  - [ ] 5.3 Update docs and task checkboxes to reflect final implementation state.
