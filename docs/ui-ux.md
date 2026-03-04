# UI & UX Specification

## 1. Vision
Build a native macOS dictation experience that feels instant, invisible, and reliable.  
Design direction combines:
- Wispr Flow-style system-wide dictation with lightweight floating feedback.
- Claude Desktop-style keyboard-first quick access and minimal context switching.

## 2. UX Principles
1. Stay out of the way: no large persistent window during normal dictation.
2. Keyboard-first control: start/stop from any app without focus switching.
3. Explicit state clarity: idle, listening, processing, inserted, error.
4. Fast recovery: failures should be recoverable in 1-2 actions.
5. Native-first UI: SwiftUI components and macOS interaction conventions.

## 3. Release Scope
- `v1`: menu bar app (including recent snippets), floating dictation bar, settings window, onboarding/recovery UX.
- `v1.1`: quick entry panel, post-insert undo, confidence-based transcript decoration, adaptive trigger coaching, and optional hands-free mode.

## 4. Core UI Surfaces

### 4.1 Menu Bar App (`v1`)
- Status icon reflects `idle`, `listening`, or `error`.
- Popover actions: Start Dictation, Stop, Settings, Diagnostics.
- Shows up to 3 recent snippets (local-only, 24-hour expiry).
- Each snippet supports quick copy for immediate reuse.

### 4.2 Floating Dictation Bar (`v1`)
- Appears only during active dictation.
- Contains microphone state, input activity, elapsed time, and stop action.
- Uses restrained motion and high-contrast status cues.

### 4.3 Quick Entry Panel (`v1.1`)
- Compact keyboard-triggered overlay for fast open/speak/review/insert flow.
- Displays live transcript and insertion result.
- Supports keyboard actions for dictation toggle, insert, and close.
- Auto-dismisses on success; stays visible on actionable failure.

### 4.4 Settings Window (`v1`)
Tabs:
- `General`: startup behavior, trigger settings.
- `Dictation`: language and recognition preference.
  Includes performance profile picker (`Balanced`, `Low Latency`, `Efficiency`) and baseline status card.
- `Insertion`: Accessibility mode and fallback behavior.
- `Permissions`: status + deep links to System Settings.
- `Diagnostics`: local logs, performance summary, export.
  Includes privacy baseline check status and snippet-clear controls.

## 5. Key Flows (UX View)
1. First run: onboarding -> permissions -> trigger test -> first successful insertion.
2. Daily loop: hold trigger -> speak -> see partials -> release -> final insert -> auto-dismiss.
3. Recovery: show exact failure reason -> one primary action -> preserve transcript.

## 6. Interaction Rules
- Default input model is hold-to-talk.
- Optional hands-free mode remains off by default and must be explicitly enabled by user.
- Low-confidence words should be visually distinct (high-contrast accent + optional underline) without obscuring readability.
- Show success only after `insertion.result` confirms success.
- Never silently overwrite selected content.
- Preserve transcript text on all insertion failures.
- Adaptive trigger coaching tips should appear only after repeated short failed sessions and remain dismissible.
- Recovery shortcuts in error surfaces should remain discoverable and consistent:
  - `cmd+shift+e` (`Retry`)
  - `cmd+shift+c` (`Copy Transcript`)
  - `cmd+shift+o` (`Open Settings`)

## 7. SwiftUI Design System
- Typography: SF Pro Text/Display with macOS-native scaling behavior.
- Core components: status pill, icon button, inline banner, transcript card, permission row.
- Color roles: neutral surfaces, active accent, success green, warning amber, blocking red.
- Prefer reusable components from `macos/UI` over feature-local one-off controls.

## 8. Accessibility
- Full keyboard navigation in all visible surfaces.
- VoiceOver labels for every control and state indicator.
- Text contrast minimum 4.5:1; support Reduce Motion.
- All icon-only controls require visible tooltip or spoken label.

## 9. Motion, Sound, and Timing
- Motion maps state transitions only: idle -> listening -> processing -> inserted.
- Micro-animation timing target: 120-180ms.
- Optional start/stop sound cues; disabled by default in quiet environments.
- Perceived transcript responsiveness aligns with latency SLOs from architecture doc.

## 10. Copy and Tone
- Keep copy short and action-first.
- Permission guidance should be concrete and path-based.
- Error copy must include cause, effect, and next action.

## 11. UX Acceptance Criteria (`v1`)
- Setup-to-first-successful-dictation in under 2 minutes.
- No settings-window dependency during normal dictation.
- Permission/insertion failures recoverable in 1-2 actions.
- UI remains responsive during long dictation sessions.
