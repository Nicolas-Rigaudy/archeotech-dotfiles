## item_007_async_fade_in_on_wallpaper_thumbnails - Async fade-in on wallpaper thumbnails
> From version: 1.0.0
> Schema version: 1.0
> Status: Done
> Understanding: 90%
> Confidence: 85%
> Progress: 100%
> Complexity: Low
> Theme: Picker feel
> Reminder: Update status/understanding/confidence/progress and linked request/task references when you edit this doc.
> Indicators reviewed: 2026-09-28 15:27:45

# AI Context
- Summary: (unfilled: replace before this doc is used)
- Keywords: async, fade, wallpaper, thumbnails
- Use when: (unfilled: replace before this doc is used)
- Skip when: (unfilled: replace before this doc is used)

# Problem
- Thumbnails pop in rather than blooming

# Scope
- In:
  - 200ms opacity fade-in on thumbnail load
- Out:
  - Reworking the thumbnail cache

# Acceptance criteria
- AC5: Thumbnails fade in smoothly instead of popping

# AC Traceability
- request-AC5 -> This backlog slice. Proof: AC5: Thumbnails fade in smoothly instead of popping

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
- Rationale: Picker feel polish; group with 006/009 (2026-09-28 audit)

# Tasks
- `task_031_orchestrate_2026_09_28_audit_upgrade_program`
- `task_064_async_fade_in_on_wallpaper_thumbnails`

# Notes
- Closed 2026-12-16 by the project driver: delivered by task_064, shell 44dc4d2, all on shell main since the 2026-10-27 merge train; the item stayed open only because the audit orchestrator is open.
- Task `task_064_async_fade_in_on_wallpaper_thumbnails` was finished via `logics-manager flow finish task` on 2026-10-21.
