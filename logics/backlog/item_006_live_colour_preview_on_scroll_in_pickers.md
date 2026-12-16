## item_006_live_colour_preview_on_scroll_in_pickers - Live colour preview on scroll in pickers
> From version: 1.0.0
> Schema version: 1.0
> Status: Done
> Understanding: 90%
> Confidence: 85%
> Progress: 100%
> Complexity: Medium
> Theme: Picker feel
> Reminder: Update status/understanding/confidence/progress and linked request/task references when you edit this doc.
> Indicators reviewed: 2026-09-28 15:27:45

# AI Context
- Summary: (unfilled: replace before this doc is used)
- Keywords: live, colour, preview, scroll, pickers
- Use when: (unfilled: replace before this doc is used)
- Skip when: (unfilled: replace before this doc is used)

# Problem
- No live palette preview while scrolling the wallpaper carousel; wallpaper-set.sh is heavy so live-apply-on-scroll is avoided

# Scope
- In:
  - Add --print-color to wallpaper-set.sh (extract accent, print, don't apply) + in-shell preview palette
- Out:
  - Applying the wallpaper live on every scroll tick

# Acceptance criteria
- AC5: Scrolling the wallpaper picker previews the extracted palette without applying

# AC Traceability
- request-AC5 -> This backlog slice. Proof: AC5: Scrolling the wallpaper picker previews the extracted palette without applying
- request-AC1 -> This backlog slice. Proof: AC5: Scrolling the wallpaper picker previews the extracted palette without applying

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
- Rationale: Picker feel polish; group with 007/009 (2026-09-28 audit)

# Tasks
- `task_031_orchestrate_2026_09_28_audit_upgrade_program`
- `task_066_live_colour_preview_on_scroll_in_pickers`

# Notes
- Closed 2026-12-16 by the project driver: delivered by task_066, shell fc69883/f686663, all on shell main since the 2026-10-27 merge train; the item stayed open only because the audit orchestrator is open.
- Task `task_066_live_colour_preview_on_scroll_in_pickers` was finished via `logics-manager flow finish task` on 2026-10-21.
