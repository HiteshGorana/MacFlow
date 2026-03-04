# Protocol

## 1. Purpose
Define the internal command/event contract used between Flow modules.  
This is the single source of truth for message names and payload shape.

## 2. Versioning Rules
- Current version: `1.0`.
- Additive changes only in minor updates (new optional fields/events).
- Renames or removals require a major version and migration note.

## 3. Shared Envelope
All messages use typed Swift enums/structs (not raw strings in business logic).

Common fields:
- `sessionId: UUID`
- `timestampMs: Int64`
- `version: String` (defaults to `1.0`)

## 4. Commands

### `dictation.start`
Starts a dictation session.

Fields:
- `sessionId`
- `triggerSource`: `hotkey | ui`
- `targetAppBundleId`: `String?`

### `dictation.stop`
Stops the active dictation session.

Fields:
- `sessionId`
- `reason`: `userRelease | userCancel | interruption | error`

### `config.update`
Applies runtime configuration changes.

Fields:
- `patch`: partial config object
  - `patch.appearanceMode: system | light | dark`
  - `patch.launchAtLoginEnabled: Bool?`
  - `patch.developerModeEnabled: Bool?`
  - `patch.languageCode: String?`
  - `patch.preferOnDeviceRecognition: Bool?`
  - `patch.performanceProfile: balanced | lowLatency | efficiency`
  - `patch.holdToTalkEnabled: Bool?`
  - `patch.handsFreeModeEnabled: Bool?`
  - `patch.partialTranscriptionEnabled: Bool?`
  - `patch.adaptiveTriggerCoachingEnabled: Bool?`
  - `patch.confidenceHighlightingEnabled: Bool?`
  - `patch.finalTranscriptCommitEnabled: Bool?`
  - `patch.postInsertUndoEnabled: Bool?`
  - `patch.accessibilityInsertionEnabled: Bool?`
  - `patch.fallbackInsertionEnabled: Bool?`
  - `patch.quickEntryPanelEnabled: Bool?`
  - `patch.textExpanderEnabled: Bool?`
  - `patch.spokenSnippetsEnabled: Bool?`
  - `patch.enforceSingleSession: Bool?`
  - `patch.didCompletePermissionOnboarding: Bool?`
- `source`: `settings | startup | migration`

Diagnostics note:
- Local diagnostics refresh/export/clear operations are service-local and do not emit protocol commands.
- Privacy/retention maintenance operations are also service-local and do not emit protocol commands.
- Menu-bar snippet copy/reuse operations are local UI/service actions and do not emit protocol commands.
- Text Expander runtime (input monitoring, trigger matching, snippet expansion) is service-local and does not emit dedicated protocol commands/events in v1.
- Spoken Snippets runtime (final transcript expansion and diagnostics) is service-local and does not emit dedicated protocol commands/events in v1.

## 5. Events

### `transcript.partial`
Streaming partial transcript updates.

Fields:
- `sessionId`
- `text: String`
- `stability: Double` (`0.0...1.0`)
- `lowConfidenceSpans: [{ location: Int, length: Int, confidence: Double }]?` (optional)

### `transcript.final`
Finalized transcript segment.

Fields:
- `sessionId`
- `text: String`
- `confidence: Double?`
- `lowConfidenceSpans: [{ location: Int, length: Int, confidence: Double }]?` (optional)
- `durationMs: Int`

Behavior notes:
- Emitted once per session when stable final text is available.
- On stop, final text may be derived from the latest stable partial when needed.

### `insertion.result`
Result of text insertion attempt.

Fields:
- `sessionId`
- `success: Bool`
- `method`: `accessibility | fallback`
- `targetAppBundleId: String?`
- `errorCode: String?`

Behavior notes:
- `method=accessibility` is the v1 default insertion path.
- `targetAppBundleId` is included when the focused-app target is known.
- `method=fallback` is emitted for fallback insert or fallback copy actions after accessibility failure.

### `error`
Operational error surfaced to UI/diagnostics.

Fields:
- `sessionId: UUID?`
- `code: String`
- `message: String`
- `recoverable: Bool`
- `recommendedAction: String?`

## 6. Delivery Guarantees
- Events are emitted in order per `sessionId`.
- `transcript.final` is emitted at most once per session segment.
- `insertion.result` must follow `transcript.final` when insertion is requested (`dictation.stop` reason `userRelease`).
- For `userCancel`, `interruption`, or `error`, final text may still be committed to history without insertion.
- Modules must ignore unknown optional fields for forward compatibility.

## 7. Ownership
- Protocol owner: `macos/Core` maintainers.
- Any protocol change must update:
  - `docs/architecture.md`
  - `docs/features.md` (if product behavior changes)
  - tests covering affected message paths
