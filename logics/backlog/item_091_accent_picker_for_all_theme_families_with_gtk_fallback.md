## item_091_accent_picker_for_all_theme_families_with_gtk_fallback - Accent picker for all theme families with GTK fallback
> From version: 1.0.0
> Schema version: 1.0
> Status: Done
> Understanding: 70
> Confidence: 70
> Progress: 100%
> Complexity: Medium
> Theme: Theming
> Reminder: Update status/understanding/confidence/progress and linked request/task references when you edit this doc.
> Indicators reviewed: 2026-09-28 15:27:46

# AI Context
- Summary: Expose the accent picker for ALL theme families (not just Catppuccin), with graceful GTK fallback. QML/terminal/rofi/mango accent already works for any palette colour; only GTK needs per-accent packages. Migrated from ROADMAP.archived (core->plugin / "super-customizable" candidates).
- Keywords: accent, picker, theme, families, gtk, fallback, catppuccin
- Use when: extending the accent picker beyond Catppuccin; theme-switch accent application.
- Skip when: family/flavor selection (already works); shipping per-accent GTK packages for every family.

# Problem
- The accent picker is Catppuccin-only, yet accent already applies for ANY palette colour across QML/terminal/rofi/mango — only GTK needs per-accent packages. This artificially limits accent selection to one family.

# Scope
- In:
  - Expose accent selection for all accent-capable families in the picker.
  - Graceful GTK fallback when no per-accent GTK package exists (fall back to a computed/base accent rather than breaking).
- Out:
  - Shipping per-accent GTK packages for every family (fallback covers the gap).

# Acceptance criteria
- AC1: Accent is selectable for non-Catppuccin families across QML/terminal/rofi/mango targets.
- AC2: GTK degrades gracefully (documented fallback, no breakage) when a per-accent package is absent.

# AC Traceability
- request-AC1 -> This backlog slice. Proof: broadens accent theming coherency (req_000 AC1) to all families with a GTK fallback.

# Decision framing
- Product framing: Not needed
- Architecture framing: relates adr_004 (token singleton + Python applier) and adr_003 (Catppuccin default + accent) — this generalises accent beyond the default family.

# Links
- Product brief(s): (none yet)
- Architecture decision(s): relates adr_004 (theme applier), adr_003 (palette + accent)
- Request: `req_005_2026_09_28_audit_upgrade_program`
- Primary task(s): `task_031_orchestrate_2026_09_28_audit_upgrade_program`

# Priority
- Priority: Medium
- Rationale: Accent must work across all families before 1.0 (2026-09-28 audit)

# Notes
- Closed 2026-12-16 by the project driver: delivered by task_068, shell bd23c91, all on shell main since the 2026-10-27 merge train; the item stayed open only because the audit orchestrator is open.
- Generated locally by logics-manager.
- Task `task_068_accent_picker_for_all_theme_families_with_gtk_fallback` was finished via `logics-manager flow finish task` on 2026-10-21.

# Tasks
- `task_031_orchestrate_2026_09_28_audit_upgrade_program`
- `task_068_accent_picker_for_all_theme_families_with_gtk_fallback`
