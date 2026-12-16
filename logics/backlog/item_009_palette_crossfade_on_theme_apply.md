## item_009_palette_crossfade_on_theme_apply - Palette crossfade on theme apply
> From version: 1.0.0
> Schema version: 1.0
> Status: Done
> Understanding: 90%
> Confidence: 85%
> Progress: 100%
> Complexity: Medium
> Theme: Theming polish
> Reminder: Update status/understanding/confidence/progress and linked request/task references when you edit this doc.
> Indicators reviewed: 2026-09-28 15:27:45

# AI Context
- Summary: (unfilled: replace before this doc is used)
- Keywords: palette, crossfade, theme, apply
- Use when: (unfilled: replace before this doc is used)
- Skip when: (unfilled: replace before this doc is used)

# Problem
- Theme apply snaps rather than transitioning

# Scope
- In:
  - Per-frame lerp palette crossfade (Noctalia pattern), interruption-safe
- Out:
  - Animating external-app color changes

# Acceptance criteria
- AC5: Applying a theme crossfades the palette instead of snapping

# AC Traceability
- request-AC5 -> This backlog slice. Proof: AC5: Applying a theme crossfades the palette instead of snapping
- request-AC1 -> This backlog slice. Proof: AC5: Applying a theme crossfades the palette instead of snapping

# Decision framing
- Product framing: Not needed
- Architecture framing: Not needed

# Links
- Product brief(s): `prod_001_archeotech_shell`
- Architecture decision(s): (none yet)
- Request: `req_005_2026_09_28_audit_upgrade_program`
- Primary task(s): `task_031_orchestrate_2026_09_28_audit_upgrade_program`

# Priority
- Priority: Low
- Rationale: Picker feel polish; group with 006/007 (2026-09-28 audit)

# Tasks
- `task_031_orchestrate_2026_09_28_audit_upgrade_program`
- `task_065_palette_crossfade_on_theme_apply`

# Notes
- Closed 2026-12-16 by the project driver: delivered by task_065, shell 90dc5c7, all on shell main since the 2026-10-27 merge train; the item stayed open only because the audit orchestrator is open.
- Task `task_065_palette_crossfade_on_theme_apply` was finished via `logics-manager flow finish task` on 2026-10-21.
