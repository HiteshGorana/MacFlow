# Features

## Product Scope
Flow is a macOS-native dictation app built with Swift + SwiftUI and Apple Speech.  
This document is release-scoped so implementation and UX docs stay aligned.

Contract note:
- Internal commands/events are defined in [protocol.md](/Users/hiteshgorana/Documents/side-projects/flow/docs/protocol.md).

## v1 (Must-Have)

### 1. Hold-to-Talk Dictation
Start recording only while trigger is held.  
Reduces accidental capture and keeps control predictable.

### 2. Real-Time Partial Transcription
Show partial text while speaking.  
Users get immediate feedback before final insert.

### 3. Final Transcript Commit
Emit stable final text when dictation stops.  
Final output is used for insertion and history.
On cancel/interruption paths, commit to history without forced insertion.

### 4. On-Device Recognition Preference
Prefer on-device recognition whenever available.  
Improves privacy and reduces network dependence.
If unavailable, fall back safely and surface explicit status in settings.

### 5. Session Lifecycle Guardrails
Single active session with explicit start/stop events.  
Prevents overlapping dictation state.

### 6. Accessibility-First Insertion
Insert text into focused app via Accessibility APIs.  
Enables system-wide dictation behavior.
Expose insertion success/failure state and retry for recoverable errors.

### 7. Fallback Insertion Path
If direct insertion fails, preserve text and allow fallback insert/copy behavior.  
Prevents transcript loss.
Expose explicit fallback state and one-click retry/copy actions in the insertion surface.

### 8. Permission Onboarding + Recovery
Guide users through microphone, speech, and accessibility permissions.  
Provide direct recovery actions when blocked.

### 9. Error Event Pipeline
Emit structured error events with actionable recovery hints.  
Supports clearer UI states and debugging.

### 10. Configurable Settings
Persist language preference, recognition preference, and trigger behavior.  
Include final transcript auto-commit behavior.
Settings apply without restart where possible and show save-state feedback (`saving`, `saved`, `failed`).

### 11. Local Diagnostics
Keep diagnostics local by default.  
No remote telemetry required in v1.
Support in-app refresh/export/clear controls with explicit operation status.

### 12. Privacy and Retention Baseline
Do not store raw audio by default.  
Store at most 3 recent snippets with 24-hour expiry; rotate diagnostics at 7 days.
Expose in-app privacy check and snippet-clear controls with explicit pass/fail status.

### 13. Performance Baseline
Target p50 first partial `<300ms`, p95 `<500ms`, low idle overhead, and stable long sessions.
Include local runtime sampling for CPU/memory and expose budget status (`idle`, `evaluating`, `healthy`, `warning`, `critical`).
Provide persisted performance profiles (`balanced`, `lowLatency`, `efficiency`) with settings controls and explicit recovery guidance when budgets drift.

### 14. Menu Bar Recent Snippets
Show recent local snippets for quick reuse in repeated workflows.
Allow one-click snippet copy from the menu bar with explicit success/failure feedback.

## v1.1 (Planned Enhancements)

### 15. Quick Entry Panel
Add a compact, keyboard-first quick entry surface for manual open/edit/insert flow.
Support dictation into editable draft text and manual insert with auto-dismiss on success.

### 16. Post-Insert Undo
Allow undo of most recent insertion for a short window (3-5 seconds).
Ship enabled by default with explicit states (`available`, `success`, `expired`, `failed`) and retry support for recoverable undo errors.
Persist user preference in settings and keep transcript history unchanged if undo fails.

### 17. Recovery Keyboard Shortcuts
Support keyboard actions in failure states (`Retry`, `Copy`, `Open Settings`).
Default mappings in the permissions/error recovery panel:
- `Retry Recovery`: `cmd+shift+e`
- `Copy Transcript`: `cmd+shift+c`
- `Open Settings`: `cmd+shift+o`

### 18. Confidence-Based Highlighting
Visually mark low-confidence words for fast correction in live partial and final transcript previews.
Enabled by default with persisted user preference, clear active/success/failure UI states, and protocol metadata (`lowConfidenceSpans`) when available.

### 19. Adaptive Trigger Coaching
Offer contextual tips when users repeatedly trigger short failed sessions.
Enabled by default with persisted settings, explicit coaching states (`monitoring`, `tipAvailable`, `resolved`, `failed`), and dismissible in-product guidance.

### 20. Optional Hands-Free Mode
Provide non-default hands-free dictation mode using trigger toggle start/stop behavior.
Ship disabled by default with explicit states (`disabled`, `ready`, `listening`, `success`, `failed`) and retain hold-to-talk as the default interaction model.

### 21. Text Expander (Local Snippets)
Expand typed triggers (example: `:sig`) into replacement text using local snippet rules.
Feature is disabled by default and requires Input Monitoring permission.
Support snippet CRUD, per-snippet enable/disable, app allow/deny filters, and a rolling in-memory matcher buffer.
Expansion reuses Accessibility-first insertion with fallback, plus the existing short post-insert undo window.
Diagnostics track monitor events, matches, expansions, skips, and last expansion latency.

### 22. Spoken Snippets (Final Transcript Expansion)
Expand spoken trigger phrases (example: `my flow referral`) into longer saved text at final transcript commit time.
Feature is enabled by default, local-only, and runs before insertion in the final transcript pipeline.
Support snippet CRUD, per-snippet enable/disable, duplicate trigger prevention, and preview testing in settings.
Matching is case-insensitive with whitespace normalization, boundary-aware matching, and longest-trigger-wins overlap handling.
Expanded output continues through the existing Accessibility-first insertion and fallback recovery paths.

## Later (Exploratory)

## Non-Goals
- Electron or any cross-platform shell
- Whisper/bundled open-source ASR runtime
- Cloud-first transcription architecture
