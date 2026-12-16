## item_164_screensaver_settings_source_picker_shuffle_live_preview_timeout - Screensaver settings: source picker, shuffle, live preview, timeout
> From version: 1.0.0
> Schema version: 1.0
> Status: Ready
> Understanding: 90%
> Confidence: 85%
> Progress: 0%
> Complexity: Medium
> Theme: Ambient
> Reminder: Update status/understanding/confidence/progress and linked request/task references when you edit this doc.

# AI Context
- Summary: (unfilled: replace before this doc is used)
- Keywords: screensaver, settings, source, picker, shuffle, live, preview, timeout
- Use when: (unfilled: replace before this doc is used)
- Skip when: (unfilled: replace before this doc is used)

# Problem
- The owner needs to pick, preview and time the screensaver next to the existing idle settings.

# Scope
- In:
  - Power pane section in the layout picked in the mockup item: source or shuffle (ButtonGroupRow / list per design rules), live preview, timeout before lock, card mode (overlay / take over / off) when a card plugin is installed.
  - Values persisted with the idle settings (~/.cache/swayidle.conf gains SCREENSAVER_* keys) and in settings search.
- Out:
  - The swayidle script change (dotfiles item).

# Acceptance criteria
- AC3: Choosing a source updates the preview live, shuffle rotates sources between runs, and the timeout is written where the idle hook reads it.

# AC Traceability
- request-AC3 -> This backlog slice. Proof: AC3: Choosing a source updates the preview live, shuffle rotates sources between runs, and the timeout is written where the idle hook reads it.

# Decision framing
- Product framing: Not needed
- Architecture framing: Not needed

# Links
- Product brief(s): `prod_005_screensaver_engine`
- Architecture decision(s): (none yet)
- Request: `req_012_screensaver_engine_pluggable_sources_settings_picker_and_idle_hook`
- Primary task(s): `task_077_orchestrate_the_screensaver_engine`

# Priority
- Priority: Medium
- Rationale: Set by scaffold input or defaulted for grooming.

# Notes
- 2026-12-15 autopilot run (branch `item164-screensaver-settings`): nothing built. Blocked on three prerequisites, all still Ready at 0%:
  - The mockup pick (item_161, request AC6): the owner picks the picker, preview and card layout before the UI is built. No pick is recorded in Logics, the vault or the shot folders.
  - The engine core (item_162): no `screensaver` IPC target or fullscreen host exists in archeotech-shell, so there is nothing to preview live or to start.
  - The source plugins (item_163): no source manifest exists, so the picker has no sources to list or shuffle.
- Next: render the item_161 options and get the owner's pick, build item_162 and item_163, then this item.

# Executions
| When | Runner | Run id | Title | State | PR | Notes |
| --- | --- | --- | --- | --- | --- | --- |
| 2026-12-15T15:28:17.629614+00:00 | cdx | 43dec31022b645368295b99cbabdf939 | autopilot-item_164_screensaver_settings_source_picker_shuffle_live_preview_timeout | succeeded |  |  |

