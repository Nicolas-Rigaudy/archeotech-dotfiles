## task_084_per_monitor_wallpapers - Per-monitor wallpapers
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
> Indicators reviewed: 2026-12-16 15:11:47

# AI Context
- Summary: Deliver item_148 in three waves: (1) per-output fit modes in wallpaper-set.sh with a Fit selector applied to all outputs, Fill by default; (2) per-screen images and the arrangement editor; (3) Span.
- Keywords: per, monitor, wallpapers
- Use when: Changing how wallpaper-set fits or routes images per output.
- Skip when: Per-workspace wallpapers (item_033) or wallpaper sources (item_146).

# Definition of Done (DoD)
- [x] The backlog scope is implemented.
- [x] Acceptance criteria are covered.
- [x] Validation passes.
- [x] Meaningful waves followed ADR 009: affected docs updated and the repo left commit-ready without automatic commits.

# Backlog
- `item_148_per_monitor_wallpapers`

# Acceptance criteria
- AC1: Each connected output can show its own wallpaper set from the picker, and it survives a restart.
- AC2: Each output has a Fit selector (Fill, Fill + anchor, Fit + blur, Fit + edges); a landscape image on the portrait output fills it by default, and the logo overlay follows the chosen fit.
- AC3: Span shows one image across all outputs, each output showing its part of the arrangement.
- AC4: An output that is not configured shows the "all" wallpaper and fit; light/dark follow and pack wallpapers keep working in every layout mode.

# AC Traceability
- request-AC3 -> This task. Proof: per-screen sets and Span from the picker, restored after restart via the screens/last-span markers (test_wallpaper_span, tst_wallpaperslogic, shot.sh --outputs 3 renders).

# Plan
- [x] Wave 1: wallpaper-set.sh reads `wallpaper.fit` / `wallpaper.anchor` from shell-config.json (fill | fill-anchor | blur | edges; left | centre | right), one fit function used by the plain and logo paths, logo cache keyed by fit/anchor/size; Fit selector (+ Anchor) in Settings > Appearance > Wallpaper re-applies the current wallpaper. A/B renders at 1080x1920.
- [x] Wave 2: per-output images and slots, arrangement editor.
- [x] Wave 3: Span.
- [x] Use `python3 -m logics_manager flow progress task task_084_per_monitor_wallpapers.md --progress <n>%` during multi-wave work.
- [x] Run `python3 -m logics_manager flow finish task task_084_per_monitor_wallpapers.md` after implementation.

# Validation
- Wave 1 (archeotech-shell e701891): python3 -m unittest discover tests/py -> 72 OK (tests/py/test_wallpaper_fit.py: 7 tests, fake awww + temp HOME; fit crops, logo cache per fit/anchor/size, --warm-all, failure fallback to raw image). tests/run.sh -> 128 passed, 0 failed. scripts/golden.sh --root <wt>: settings-cyberdeck-netrunner changed by intent (new Fit card) and regenerated; wallpaper-dark/light/flat FLAKY (colour chip timing, 0 px on re-render); dashboard-cyberdeck-* fail on main too (pre-existing). qml-reviewer should-fixes applied.
- Wave 2 (2026-11-19, archeotech-shell 24b34f1): tests/run.sh 136 passed (new tst_wallpaperslogic.qml); python3 -m unittest discover -s tests/py 82 OK (test_wallpaper_fit.py 17: --screen routing, restore/logo replay, missing per-screen file applies then exits 3, bad output names exit 2, per-screen fit inherit); bash -n ok; qmllint no new real warnings; scripts/golden.sh --root <wt> all pass except dashboard-cyberdeck-{netrunner,megacorp,deck} (fail on main too), settings-cyberdeck-netrunner regenerated (new Wallpaper on card). shot.sh 1920x1200 three-output review sheet: Same on all and Each screen (DP-3 mandelbrot + Fit Edges, HDMI-A-1 mountain, eDP-1 trees) correct. qml-reviewer: no blockers; should-fixes applied (apply-loop guard exit 3, spacing token, clear icon keyboard path + FocusRing).
- Wave 3 (Span): python3 -m unittest discover -s tests/py 122 OK (test_wallpaper_span: side by side, seam continuity, rotated portrait, scale 1.25, gap, disabled output, marker restore/clear, screen images dropped, wlr-randr failure fallback, logo toggle); tests/run.sh 154/154; qmllint no new warnings; golden.sh 26/30 ok, the 4 failures (editmode-dark/light/flat, settings-cyberdeck-netrunner) fail the same on main ba58e0e; shot.sh --outputs 3 render of Settings > Appearance in Span plus the three built parts appended (continuous across the seams, one logo per screen); qml-reviewer: no blocking, should-fixes applied (hotplug seed, span failure exit codes).
- command: `python3 -m unittest discover -s tests/py; tests/run.sh; scripts/golden.sh` | result: passed | date: 2026-12-16
- Finish workflow executed on 2026-12-16.
- Linked backlog/request close verification passed.

# Report
- Wave 1 landed: wallpaper-set.sh renders each output with awww --outputs; fit modes fill (centre crop, Keep left/centre/right), blur (previous look), edges (image edge rows stretched into the bars); config keys wallpaper.fit (default fill) and wallpaper.anchor (default centre), passed by env so a click applies before the debounced config write; Settings > Appearance > Wallpaper gets a Fit selector + Keep row; logo composites cached as <hash>-<logo>-<fit>-<anchor>-<WxH>.png and built in a private scratch dir. The fit applies only when screen and image orientation differ; same-orientation screens always crop from the centre. Old *-l.png/*-p.png/plain-portrait.png caches in ~/.cache/wallpaper are orphaned. Pending: owner check on the live bar; wave 2 (per-screen images + arrangement editor) and wave 3 (Span).
- Wave 2 landed: wallpaper-set.sh <image> [--screen NAME IMAGE]... writes last-screens and replays it on restore/logo toggle; config wallpaper.layout (same|screens) + wallpaper.screens.<output>.{light,dark,fit,anchor} with inheritance to the all-screens values; Wallpapers.qml per-screen light/dark slots, merged applies (_launched + watchdog so quick picks are not lost); Settings > Appearance > Wallpaper gets a Wallpaper on selector (All screens | Each screen), a DisplayArrangement showing each screen's wallpaper (click to target), per-screen Fit/Keep rows, and slots/picker targeting the chosen screen. Pending: owner check on the live bar (follows main); wave 3 Span.
- Wave 3 landed (archeotech-shell 8fe11bf): wallpaper-set.sh <image> --span reads wlr-randr --json, cover-fits the image to the bounding box of the logical output rects at the max scale (Keep slides the crop), crops each output's part to its pixel size and sends it with awww --outputs; logo once per screen; last-span marker replays Span on restore and logo toggle; no arrangement falls back to per screen; a failed part exits non-zero. Wallpapers.qml: layout span, currentSpan from the marker, re-applies 1 s after the arrangement changes. Settings > Appearance: Wallpaper on gains Span; the arrangement draws the one image across the tiles, the rotated-screen Fit row hides, Keep always shows. Live bar follows the dev checkout, so it is live after SUPER+SHIFT+R is not needed (hot-reload).
- Finished on 2026-12-16.
- Linked backlog item(s): `item_148_per_monitor_wallpapers`
- Related request(s): `req_006_wallpaper_modes`

# Links
- Request: `req_006_wallpaper_modes`
- Product brief(s): (none yet)
- Architecture decision(s): (none yet)

# Executions
| When | Runner | Run id | Title | State | PR | Notes |
| --- | --- | --- | --- | --- | --- | --- |

# Notes
- 2026-11-19 owner approved wave 1 (review sheet): keep all four fit options as built: Fill centre (default), Fill with Keep left/centre/right, Blur, Edges. Next: wave 2 (per-screen images + arrangement editor).
- 2026-11-20 owner OK'd wave 2 and asked to plan wave 3 (Span) without starting it. Wave 3 plan, part 1: (1) Geometry: wallpaper-set.sh --span reads wlr-randr --json (enabled outputs: position, mode, scale, transform; same source as Services/Hardware/Displays.qml), since awww query gives sizes only. Logical rect = mode size / scale, swapped for 90/270 transforms. (2) Canvas: bounding box of the logical rects, image cover-fitted to it (Fill; Keep left/centre/right slides the crop along the long axis); each output crops its rect, scaled to its own pixel size, sent via awww img --outputs. Arrangement gaps stay gaps (no bezel compensation). Per-screen fit and images are ignored in Span. (3) Logo composited per output, centred on each screen as in the other modes; cache key adds an arrangement hash. (4) A last-span marker in ~/.cache/wallpaper so restore and logo toggle replay Span; a plain set or --screen run clears it.
- Wave 3 plan, part 2: (5) Config: wallpaper.layout gains span; Span uses the all-screens light/dark slots, so mode follow and pack wallpapers work unchanged. (6) Hotplug: Wallpapers.qml re-applies (debounced ~1 s) when Hardware.Displays.outputs geometry changes and layout is span (dock/undock, rotation, moving a screen in the Display pane). (7) Editor: Wallpaper on becomes All screens | Each screen | Span; in Span the arrangement draws the one image across the tiles, the Fit row hides, Keep applies to the canvas, slots and picker target all screens. (8) Proof: py tests with a fake wlr-randr (side by side, portrait + landscape, scale 1.25, a gap, a rotated output: crop sizes and pixel continuity across the seam), canvas maths in tst_wallpaperslogic if it lives in JS, shot.sh three-output renders at the desk sizes, golden.sh, qml-reviewer, owner check on the live bar. To confirm with the owner before building: logo once per screen (planned) or once across the canvas; bezel compensation later or never.
- 2026-12-16 (driver, no owner question per the hub brief): logo once per screen, as planned and as in the other modes; no bezel compensation (gaps stay gaps; can come later as a setting).
