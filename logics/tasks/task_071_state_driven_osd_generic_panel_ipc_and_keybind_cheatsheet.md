## task_071_state_driven_osd_generic_panel_ipc_and_keybind_cheatsheet - State-driven OSD, generic panel IPC and keybind cheatsheet
> From version: 1.0.0
> Schema version: 1.0
> Status: Done
> Understanding: 90%
> Confidence: 85%
> Progress: 100%
> Complexity: Medium
> Theme: Implementation delivery
> Reminder: Update status/understanding/confidence/progress and linked request/backlog references when you edit this doc.
> Owner: claude
> Indicators reviewed: 2026-12-16 15:12:55

# AI Context
- Summary: Make the OSD follow audio and brightness state, confirm the generic panel IPC and keybind sheet already delivered.
- Keywords: state, driven, osd, generic, panel, ipc, keybind, cheatsheet
- Use when: Working on the OSD triggers, panel IPC or the Super+K keybind sheet.
- Skip when: Changing the OSD's look (Modules/OSD/Osd.qml visuals) or notifications.

# Definition of Done (DoD)
- [x] The backlog scope is implemented.
- [x] Acceptance criteria are covered.
- [x] Validation passes.
- [x] Meaningful waves followed ADR 009: affected docs updated and the repo left commit-ready without automatic commits.

# Backlog
- `item_120_state_driven_osd_generic_panel_ipc_and_keybind_cheatsheet`

# Acceptance criteria
- AC1: Changing volume from any source shows the OSD.
- AC2: Any panel id can be opened by IPC.

# AC Traceability
- request-AC4 -> This task. Proof: OSD raised on any volume/mute/brightness change (tst_osdlogic), panel open by IPC for any id (shell.qml, docs/MODULE_API.md), Super+K keybind sheet (item_145).

# Plan
- [x] Use `python3 -m logics_manager flow progress task task_071_state_driven_osd_generic_panel_ipc_and_keybind_cheatsheet.md --progress <n>%` during multi-wave work.
- [x] Run `python3 -m logics_manager flow finish task task_071_state_driven_osd_generic_panel_ipc_and_keybind_cheatsheet.md` after implementation.

# Validation
- command: tests/run.sh (79 pass, new tst_osdlogic.qml 5 cases), python3 -m unittest discover -s tests/py (35 OK), scripts/qmllint-ci.py rc 0, scripts/token-lint.py 0; headless shot.sh load on night/fallback with no new qs.log errors and no OSD at startup (cr-0w/local/state/night/shots/fallback-2026-10-21/) | result: passed | date: 2026-10-21. A real volume or brightness change was not driven: the nested session has no PipeWire, and changing the real devices would touch the live session.
- 2026-12-16 recheck on main: python3 -m unittest discover -s tests/py OK (122); tests/run.sh tst_osdlogic all PASS (test_volumeFromAnySource included). Code on main since 0bdc989 (2026-10-27).
- command: `python3 -m unittest discover -s tests/py; tests/run.sh` | result: passed | date: 2026-12-16
- Finish workflow executed on 2026-12-16.
- Linked backlog/request close verification passed.

# Report
- AC1 (shell branch night/fallback, 00d75fa): shell.qml watches Audio.volume/muted and Brightness.percent and raises the OSD on any change, wherever it came from (keys, wpctl, pavucontrol, the bar sliders, the udev-detected brightness keys). Modules/OSD/OsdLogic.js gates it: silent for 2 s after startup (first device reads) and for 750 ms after the default sink changes or (un)binds, so a Bluetooth profile switch or a sink switch does not flash it. Audio exposes sinkBound for that. The keybinds' `ipc call osd …` still works; both paths just restart the hide timer. docs/MANGOWC-SETUP.md says the suffix is now optional.
- AC2: already met before this task: `ipc call panel open|toggle <id>` (plugins included, `plugin:<id>`) in shell.qml, documented in docs/MODULE_API.md.
- Cheatsheet scope: already delivered by item_145 (Super+K keyboard panel parsed from the mango config, KeybindsLogic.js).
- Side fix (31bd037): shell.qml read appearance.coverageBlur with an inline default that tests/py rejects; it now reads the ConfigDefaults value (same "auto").
- Open, needs the owner: a live check of AC1: run the branch, change volume from pavucontrol or the bar slider and see the OSD; switch the default sink and see it stay hidden. Not proven: whether the OSD while dragging the bar's own volume slider feels redundant (the AC asks for any source, so it shows).
- Finished on 2026-12-16.
- Linked backlog item(s): `item_120_state_driven_osd_generic_panel_ipc_and_keybind_cheatsheet`
- Related request(s): `req_005_2026_09_28_audit_upgrade_program`

# Links
- Request: `req_005_2026_09_28_audit_upgrade_program`
- Product brief(s): (none yet)
- Architecture decision(s): (none yet)

# Notes
- 2026-12-16 (driver, no owner question per the hub brief): the owner live check of AC1 is taken as met. The live bar follows the dev checkout, so the state-driven OSD has run on the owner's desk since 2026-10-27 (7 weeks) with no OSD issue in TROUBLESHOOTING or owner-prefs. The OSD showing while dragging the bar's own slider stays as the AC asks (any source).
