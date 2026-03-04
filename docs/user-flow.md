# User Flow

## 1. Purpose
Describe how users move through Flow from first launch to daily dictation, including failure recovery and upgrade paths.  
Goal: dictation should feel faster than typing and never lose user text.

## 2. Release Scope
- `v1`: onboarding, hold-to-talk loop, insertion fallback, settings, recovery.
- `v1.1`: quick entry panel, post-insert undo, confidence highlighting, adaptive trigger coaching, optional hands-free mode, and shortcut-based recovery actions.

## 3. North-Star Experience
- Start dictation from any app in one action.
- See live transcript feedback almost immediately.
- Insert reliably with explicit success/failure status.
- Recover from errors in 1-2 actions with transcript preserved.

## 4. Primary Flow Map (`v1`)
`Install -> Onboard Permissions -> Practice Dictation -> Daily Hold-to-Talk -> Insert -> Confirm -> Continue Working`

## 5. Flow A: First Launch and Setup (`v1`)

### A1. Open App
User launches Flow and sees welcome + “Start Setup”.

### A2. Permission Wizard
User completes:
1. Microphone permission
2. Speech recognition permission
3. Accessibility permission

Each step displays current state and one primary next action.

### A3. Trigger Validation
User tests trigger and sees listening state feedback.

### A4. First Successful Dictation
User speaks one sentence, sees insertion success, then lands in menu bar mode.

## 6. Flow B: Daily Dictation Loop (`v1`)
1. User focuses a text field in any app.
2. User holds trigger key.
3. Floating bar shows listening + partial transcript.
4. User releases trigger.
5. Final transcript inserts into focused target.
6. Success state appears briefly; UI dismisses automatically.

## 7. Flow C: Long Session Usage (`v1`)
1. User repeats short dictation bursts across apps.
2. Each burst creates one final insertable segment.
3. Menu bar shows up to 3 recent snippets for quick reuse.
4. User can copy a snippet directly from menu bar when needed.
5. Snippet history auto-expires after 24 hours.

## 8. Flow D: Error and Recovery (`v1`)

### D1. Permission Blocked
- System shows exact missing permission and deep-link action.
- User grants access and retries.

### D2. Insertion Failed
- System preserves transcript and offers `Retry` or `Copy Transcript`.
- User can still paste manually; text is never lost.

### D3. Recognizer/Audio Interrupted
- System explains failure and provides retry.
- If retry fails, session returns to clean idle state.

## 9. Flow E: Settings and Personalization (`v1`)
User opens menu bar -> Settings and adjusts:
- language preference
- on-device recognition preference
- trigger behavior
- insertion fallback behavior
- diagnostics export
- privacy retention check and snippet clearing

Changes persist across launches.

## 10. Flow F: Enhanced Productivity (`v1.1`)
1. User opens quick entry panel from keyboard.
2. User dictates, optionally edits, and inserts.
3. User can undo most recent insert within 3-5 seconds.
4. User may optionally enable hands-free mode to press trigger once to start and once to stop.
5. If repeated short failed trigger sessions are detected, user sees contextual coaching tips and can dismiss them.
6. Error states support keyboard shortcuts:
   `cmd+shift+e` (`Retry`), `cmd+shift+c` (`Copy`), `cmd+shift+o` (`Open Settings`).

## 11. Improvement Backlog (Prioritized)
1. Smart permission re-prompting only when blocked capability is requested.
2. Progressive reveal of advanced controls for power users.

## 12. UX Success Metrics
- Setup-to-first-successful-dictation: `<2 minutes`.
- Trigger-to-first-partial: p50 `<300ms`, p95 `<500ms`.
- Successful insertion rate: `>=98%` in supported text fields.
- Recovery completion after error prompt: `>=90%` within 2 actions.
