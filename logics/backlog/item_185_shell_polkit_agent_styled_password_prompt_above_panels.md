## item_185_shell_polkit_agent_styled_password_prompt_above_panels - Shell polkit agent: styled password prompt above panels
> From version: 1.0.0
> Schema version: 1.0
> Status: Ready
> Understanding: 90%
> Confidence: 85%
> Progress: 0%
> Complexity: Medium
> Theme: shell
> Reminder: Update status/understanding/confidence/progress and linked request/task references when you edit this doc.

# AI Context
- Summary: (unfilled: replace before this doc is used)
- Keywords: shell, polkit, agent, styled, password, prompt, above, panels
- Use when: (unfilled: replace before this doc is used)
- Skip when: (unfilled: replace before this doc is used)

# Problem
- Deliver a bounded backlog slice for shell polkit agent: styled password prompt above panels.

# Scope
- In:
  - one coherent delivery slice from the operator request.
- Out:
  - unrelated sibling slices.

# Acceptance criteria
- AC1: The backlog slice stays bounded for shell polkit agent: styled password prompt above panels.
- AC2: The backlog slice is reviewable and promotable into a task.

# AC Traceability
- request-AC1 -> This backlog slice. Proof: bounded delivery slice.
- request-AC2 -> This backlog slice. Proof: promotable backlog item.
- request-AC3 -> This backlog slice. Proof: delivery chain includes a task-ready backlog item.

# Decision framing
- Product framing: Not needed
- Architecture framing: Not needed
- Found 2026-11-24 testing Storage cleanup: pkexec had no polkit agent under mango (no XDG autostart; polkit-kde-agent now started by exec_once in mango config.conf). The KDE prompt opens behind layer-shell panels (the Storage panel covers it) and does not match the shell look. Build a shell agent with Quickshell.Services.Polkit (PolkitAgent + AuthFlow: message, inputPrompt, submit, cancelAuthenticationRequest, failed, supplementaryMessage) drawn on the overlay layer with MetalSurface styling; then remove the KDE exec_once line (one agent per session). Owner chose: later, after Storage lands.

# Links
- Product brief(s): (none yet)
- Architecture decision(s): (none yet)
- Request: (to be linked)
- Primary task(s): (none yet)

# Priority
- Priority: Medium
- Rationale: Default until groomed.

# Notes
- Generated locally by logics-manager.
- 2026-12-15 autopilot run (cwd archeotech-dotfiles): nothing built. The code belongs in archeotech-shell and the run guard refuses writes outside the dotfiles repo. Rerun from an archeotech-shell session. An empty worktree was left at `archeotech-shell.wt/item_185` (branch `feat/item_185-polkit-agent`, at main e129704); the guard also blocked removing it. Reuse it or remove it.
- Design worked out for the next run:
  - `shell.qml`: `LazyLoader { active: <gate>; PolkitAgent {} }`. Gate: register only when `XDG_SESSION_ID` is set. The live shell has it (session 3). shot.sh starts its shell with `env -i`, so the variable is missing there. Without the gate, a headless test shell would register as the agent for the owner's real logind session, because polkit finds the session from the process.
  - `Modules/OSD/PolkitPrompt.qml`: a PanelWindow per screen (Variants, like `DisplayConfirm.qml`), visible only on `CompositorService.focusedOutput`, falling back to the first screen. It uses `WlrLayer.Overlay` with `WlrKeyboardFocus.Exclusive`, a full-screen scrim (no click-to-cancel), and a centred card: GlassShadow e4 + MetalSurface + glass rim (Tooltip stack). Card contents: flow.message, a muted actionId, a password TextInput with inputPrompt as hint and echo set from responseVisible, a red line for failed / supplementaryIsError, a Spinner while `!isResponseRequired`, and Cancel / Authenticate GlassButtons. Enter submits, Esc calls cancelAuthenticationRequest. The text is cleared after each submit.
  - `Modules/OSD/PolkitPreviewFlow.qml`: a QtObject with the AuthFlow properties and methods, plus an `IpcHandler { target: "polkit" }` with `preview(kind)` (prompt / error / busy) and `cancel()`. Render with `scripts/shot.sh --exec 'qs ipc --pid $QSPID call polkit preview error'`. No shot.sh change is needed.
  - Dotfiles: remove `exec_once=/usr/lib/polkit-kde-authentication-agent-1` (mango config.conf:658) only after the shell agent is promoted to the live bar. Until then, the KDE agent is the owner's only prompt.

# Executions
| When | Runner | Run id | Title | State | PR | Notes |
| --- | --- | --- | --- | --- | --- | --- |
| 2026-12-15T15:35:42.905537+00:00 | cdx | c3ecc3f44e6a42be93ac7ea4df8706f3 | autopilot-item_185_shell_polkit_agent_styled_password_prompt_above_panels | succeeded |  |  |

