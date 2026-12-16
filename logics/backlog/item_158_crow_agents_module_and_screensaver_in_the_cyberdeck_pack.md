## item_158_crow_agents_module_and_screensaver_in_the_cyberdeck_pack - crow agents module and screensaver in the cyberdeck pack
> From version: 1.0.0
> Schema version: 1.0
> Status: In progress
> Understanding: 90%
> Confidence: 85%
> Progress: 50%
> Complexity: Medium
> Theme: Identity packs
> Reminder: Update status/understanding/confidence/progress and linked request/task references when you edit this doc.
> Indicators reviewed: 2026-12-15 16:45:24

# AI Context
- Summary: (unfilled: replace before this doc is used)
- Keywords: crow, agents, module, screensaver, cyberdeck, pack
- Use when: (unfilled: replace before this doc is used)
- Skip when: (unfilled: replace before this doc is used)

# Problem
- crow surfaces on the desk (agents pill and panel, the planned screensaver) must look native in the pack without pack-specific code.

# Scope
- In:
  - crow-agents module: check it reads Appearance tokens only (accent, display font, surfaces); slot gauge as a segmented HUD bar (FiraCode-safe glyphs), attention badge in the register's warning colour.
  - Screensaver (item_085 engine, cr-0w req_015): terminal sources (ascii-magic MIT pieces, cmatrix-style rain) run in kitty and take the register's ANSI colours; the CR-0W working card overlay uses the pack panel style; optional scanline layer.
  - Render each register with the module panel open and a screensaver mock.
- Out:
  - Building the screensaver engine (item_085) or the crow plugin itself (cr-0w).

# Acceptance criteria
- AC1: Renders of the agents pill, panel and screensaver card in each register read as one identity with the shell.

# AC Traceability
- request-AC4 -> This backlog slice. Proof: AC1: Renders of the agents pill, panel and screensaver card in each register read as one identity with the shell.

# Decision framing
- Product framing: Not needed
- Architecture framing: Not needed

# Links
- Product brief(s): `prod_004_cyberdeck_identity_pack`
- Architecture decision(s): (none yet)
- Request: `req_011_cyberdeck_theme_pack_droid_console_identity_for_the_shell_and_terminal`
- Primary task(s): `task_076_orchestrate_the_cyberdeck_theme_pack`

# Priority
- Priority: Low
- Rationale: Set by scaffold input or defaulted for grooming.

# Notes
- 2026-12-15 autopilot run, not on main yet. Branches:
  - `item-158-cyberdeck-native` in cr-0w-archeotech (commit cd439e8): crow-agents slot gauge as a segmented HUD bar (sheared under `list.slantBullets`), needs-you badge in the warning colour, display-font caps title and section heads, CR-0W name. The module already read Appearance tokens only. `test/render.sh` renders the three cyberdeck registers.
  - `item-158-crow-cyberdeck` in archeotech-shell (commit bc66c43): `shot.sh --module DIR` so a module checkout renders without touching the live module symlink. tests/run.sh pass; bar goldens 0 px.
- Renders: vault `CR-0W/Research/crow-agents-cyberdeck/` (panels-3-registers.png, pills-zoom.png, per-register busy shots).
- Skipped: the screensaver part (terminal sources in register ANSI colours, CR-0W working card in pack panel style, scanline layer, screensaver mock). It needs the screensaver engine (item_085, items 161-165, unbuilt) and the item_161 mockup pick. AC1 is met for the pill and panel only.

- 2026-12-16 driver: shell side landed on main (591083a, `shot.sh --module DIR`, tested once with the cr-0w-archeotech crow-agents checkout; branch and worktree removed). The module commit cd439e8 (segmented slot gauge) is in no repo or worktree any more: cr-0w-archeotech main (206509a) has the warning-colour badge and display-font title but not the segmented HUD gauge. Redo it in cr-0w-archeotech together with the screensaver card, once the screensaver layout is picked (item_161). Item stays In progress.

# Executions
| When | Runner | Run id | Title | State | PR | Notes |
| --- | --- | --- | --- | --- | --- | --- |
| 2026-12-15T15:45:56.633923+00:00 | cdx | 1d538d55142b40d29b84574f51de3d9c | autopilot-item_158_crow_agents_module_and_screensaver_in_the_cyberdeck_pack | succeeded |  |  |

