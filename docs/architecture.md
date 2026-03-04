# Architecture

## 1. Objective
Build a macOS-native, real-time dictation app using **Swift + SwiftUI** and Apple Speech APIs.  
The app must provide fast transcript feedback, predictable resource usage, and reliable insertion into the active app.

## 2. Scope and Constraints
- Platform: macOS only.
- Baseline hardware target: Apple Silicon.
- Baseline OS target: macOS 14+.
- Speech runtime: Apple Speech only (`SFSpeechRecognizer` + `AVAudioEngine`).
- UX default: hold-to-talk, partial + final transcription, Accessibility-first insertion.
  Optional hands-free mode remains user opt-in (disabled by default).
- Recognition policy: on-device preferred by default.

Out of scope:
- Electron or cross-platform shells.
- Whisper or other bundled ASR engines.
- Cloud-first transcription architecture.

## 3. High-Level System
```text
SwiftUI App (macos/App)
  -> Feature Modules (macos/Features)
    -> Core Services (macos/Core)
      -> Speech Pipeline (macos/Core/Speech)
      -> Accessibility Insertion
      -> Permissions + Config + Diagnostics
```

## 4. Module Layout
- `macos/App/`: lifecycle, dependency wiring, state bootstrap.
  Current stable global trigger wiring uses Carbon hotkey registration (`cmd+shift+space`).
- `macos/Features/Dictation`: hold-to-talk UX, session state, transcript rendering.
- `macos/Features/Permissions`: microphone/speech/accessibility onboarding and recovery.
- `macos/Features/Insertion`: insertion strategy state and user-visible outcomes.
- `macos/Features/QuickEntry`: compact review/edit/insert panel with keyboard-first controls.
- `macos/Features/Settings`: language, recognition preference, hotkey, diagnostics.
- `macos/Features/TextExpander`: snippet configuration, runtime status, and expansion diagnostics.
- `macos/UI/`: reusable SwiftUI design-system components.
- `macos/Core/`: business logic services and orchestration.
- `macos/Core/Speech/`: audio capture and recognition lifecycle.

## 5. Core Services
- `DictationSessionCoordinator`: owns session lifecycle; enforces single active session.
- `SpeechRecognizerService`: wraps speech recognition and emits partial/final transcript states.
  Applies on-device preference and reports fallback status when unavailable.
  Emits optional word-level confidence spans for low-confidence highlighting.
- `AudioCaptureService`: manages `AVAudioEngine` taps and deterministic start/stop.
- `ConfidenceHighlightingResolver`: normalizes confidence metadata, applies low-confidence thresholding, and provides fallback token highlighting when segment metadata is unavailable.
- `AdaptiveTriggerCoachingResolver`: tracks repeated short failed hold-to-talk sessions and generates contextual coaching tips.
- `InsertionService`: performs Accessibility insertion and fallback flow.
  Emits insertion status with target-app metadata when available.
  On accessibility failure, transcript is buffered for fallback insert/copy actions.
  On successful insert, arms a short post-insert undo window and routes undo through native shortcut simulation.
- `PermissionService`: tracks microphone/speech/accessibility authorization states.
- `TextInputMonitorService`: captures global key-down input for local trigger matching when Text Expander is enabled.
- `TextExpansionEngine`: resolves trigger matches with app-filter and boundary validation.
- `TextExpanderStore`: persists snippet definitions locally (`~/Library/Application Support/Flow/state/text-expander.json`).
- `SpokenSnippetExpansionEngine`: resolves spoken phrase matches on final transcript text with normalization, boundary checks, and overlap handling.
- `SpokenSnippetStore`: persists spoken snippet definitions locally (`~/Library/Application Support/Flow/state/spoken-snippets.json`).
- `ConfigStore`: persists user settings and runtime defaults.
  File-backed store path: `~/Library/Application Support/Flow/state/config.json`.
  Settings updates surface UI persistence states (`saving`, `saved`, `failed`) and apply at runtime when supported.
- `DiagnosticsService`: local-only performance and failure logging.
  Supports local refresh, export, clear, and 7-day retention pruning.
- `PerformanceSamplingService`: captures process CPU and memory samples and computes baseline status against SLO budgets.
  Stores rolling first-partial latency history and powers profile-aware tuning (`balanced`, `lowLatency`, `efficiency`).

## 6. Internal Contract
Message names and payload shapes are defined in [protocol.md](/Users/hiteshgorana/Documents/side-projects/flow/docs/protocol.md).  
Do not duplicate or redefine command/event schemas in module code or other docs.

## 7. Dictation Flow
1. User presses and holds a trigger.
2. `dictation.start` is handled by `DictationSessionCoordinator`.
3. Permissions are validated for microphone/speech/accessibility.
4. `AudioCaptureService` starts `AVAudioEngine` and streams buffers.
5. `SpeechRecognizerService` starts recognition with partial results enabled.
6. `transcript.partial` updates UI in near real time and may include low-confidence spans.
7. On stop/release, recognition finalizes and emits `transcript.final` with optional low-confidence spans.
8. Final transcript passes through Spoken Snippets expansion (when enabled) before insertion.
9. `InsertionService` writes into focused target and emits `insertion.result` when insertion is requested.
10. Successful insertion arms a 5-second undo window for the most recent inserted text.
11. Final transcript is also committed to local snippet history for recovery/reuse.
    Menu bar reuse path supports one-click snippet copy via local clipboard fallback service.
12. `dictation.stop` clears recognition/audio resources safely.
13. Adaptive trigger coaching evaluates short failed sessions and surfaces tips only after threshold breaches.
14. Optional hands-free mode reuses the global trigger as a start/stop toggle when enabled.

### Text Expander Flow
1. User enables Text Expander in Settings and grants Input Monitoring.
2. `TextInputMonitorService` streams global key-down events with frontmost app bundle id.
3. `AppContainer` maintains a capped in-memory rolling buffer (128 chars max) and resets on app focus change.
4. On boundary input (`space`, `enter`, `tab`, punctuation), `TextExpansionEngine` resolves the best snippet match.
5. If matched, insertion removes the just-typed trigger and inserts replacement text (plus boundary) via Accessibility-first path with fallback.
6. Recursion suppression blocks synthetic expansion keystrokes from retriggering.
7. Expansion metrics update (`events`, `matches`, `expansions`, `skips`, last latency) and post-insert undo is armed.

### Spoken Snippets Flow
1. User enables Spoken Snippets (enabled by default) and manages phrase snippets in Settings.
2. On final transcript commit, `AppContainer` invokes `SpokenSnippetExpansionEngine` before insertion.
3. Engine applies case-insensitive, whitespace-normalized, boundary-aware matching.
4. Overlapping candidates resolve with longest-trigger-wins, then deterministic timestamp tie-breakers.
5. Replacements are applied in one pass against original transcript ranges to avoid recursive re-triggering.
6. Expanded text follows the same insertion/fallback pipeline as normal final transcripts.
7. Diagnostics track expansion-applied vs expansion-skipped paths and expansion latency.

## 8. Compatibility Matrix
- Apple Silicon + macOS 14+: fully supported target.
- Intel Macs: not a v1 support target.
- If on-device recognition is unavailable for a language/device, the app surfaces an explicit unsupported-state message and recovery guidance.

## 9. Performance SLOs
- First partial token: p50 `<300ms`, p95 `<500ms`.
- Idle CPU: `<2%` while not dictating.
- Active session budget: CPU `<35%`, memory `<600MB` on baseline hardware.
- Stability: no unbounded memory growth during 30+ minute sessions.
- Settings expose runtime baseline status and profile controls; warnings/critical states remain local-only and recoverable without transcript loss.

## 10. Reliability and Failure Modes
- Permission denied: deep-link guidance and retry action.
- Recognizer unavailable/interrupted: recover when possible; otherwise return to clean idle state.
- Insertion failure: preserve transcript and offer fallback action.
- Input Monitoring denied: Text Expander remains in permission-required state with System Settings recovery action.
- Expansion mismatch paths (app-filtered, boundary mismatch, disabled runtime) emit local diagnostics skip entries.
- Spoken Snippets no-match paths keep transcript unchanged and emit local skip diagnostics.
- Post-insert undo failure: preserve transcript state and expose recoverable retry action.
- Any fatal path emits an `error` event with a recommended next action.

## 11. Data, Privacy, and Retention
- Local-first diagnostics; no remote telemetry in v1.
- Raw audio is not stored by default.
- Raw typed input history from Text Expander is not persisted; only snippet definitions and aggregate counters are stored.
- Privacy baseline check reports raw-audio policy compliance at runtime.
- Recent transcript history stores up to 3 snippets and auto-expires after 24 hours.
- Diagnostics logs rotate with a default 7-day retention.
- Settings surface supports manual retention checks and snippet clearing.
- Suggested local paths:
  - `~/Library/Application Support/Flow/diagnostics/`
  - `~/Library/Application Support/Flow/state/`

## 12. Testing Strategy
- Unit tests (`tests/unit`): coordinator logic, config persistence, protocol mapping, insertion policy.
- Integration tests (`tests/integration`): permissions, partial/final transcript behavior, insertion fallback.
- Regression rule: every bug fix must include a test update.
- Coverage target: `>=80%` on `macos/Core` and `macos/Core/Speech`.

## 13. Delivery Phases
1. Speech + permission foundation.
2. Hold-to-talk dictation UX.
3. Accessibility insertion reliability + fallback.
4. Hardening: diagnostics, recovery, performance tuning, test expansion.
