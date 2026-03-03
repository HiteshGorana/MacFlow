# PRD: Permission Onboarding + Recovery

## 1. Introduction/Overview
Guide users through required permissions and provide clear recovery actions.

This PRD defines requirements for **Permission Onboarding + Recovery** in Flow (macOS-native, Swift + SwiftUI). The goal is to improve dictation quality, reliability, and usability for a mixed audience.

## 2. Goals
- Deliver Permission Onboarding + Recovery in **v1** scope.
- Reduce friction in the dictation workflow.
- Keep behavior aligned with architecture, protocol, and UX standards.

## 3. User Stories
- As a Flow user, I want permission onboarding + recovery so dictation feels fast and dependable.
- As a new user, I want this feature to be clear without extra setup complexity.
- As a returning user, I want this feature to work consistently across sessions.

## 4. Functional Requirements
1. The system must implement this behavior: **Guide users through required permissions and provide clear recovery actions.**.
2. The system must show clear UI states for active, success, and failure paths relevant to this feature.
3. The system must integrate with commands/events in docs/protocol.md when applicable.
4. The system must prevent user text loss during interruptions or errors.
5. The system must persist user-facing config for this feature when applicable.
6. The system must include tests for normal, edge, and failure scenarios.

## 5. Non-Goals (Out of Scope)
- Cross-platform support beyond macOS.
- Electron implementation.
- Whisper/bundled open-source ASR runtime.
- Cloud-first transcription architecture.

## 6. Design Considerations (Optional)
- Follow UI patterns from docs/ui-ux.md.
- Maintain keyboard-first flow and minimal surface area.
- Ensure accessible labels, contrast, and predictable feedback states.

## 7. Technical Considerations (Optional)
- Align module boundaries in docs/architecture.md.
- Keep compatibility with macOS 14+ on Apple Silicon baseline.
- Respect retention/privacy policy from AGENTS.md.
- If protocol changes are needed, update docs/protocol.md and tests.

## 8. Success Metrics
- Feature shipped in planned release window for its scope.
- No regression in core dictation loop reliability.
- Relevant flow remains recoverable in <=2 user actions.
- Performance remains within product SLO guardrails.

## 9. Open Questions
- Should this feature ship enabled by default or behind a toggle?
- Are there app-specific edge cases requiring special handling?
- Is phased rollout needed before broad enablement?
