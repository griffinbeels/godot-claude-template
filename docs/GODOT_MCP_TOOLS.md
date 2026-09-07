# Godot AI tools for this project

The maintained setup and full operating rules live in
`~/.claude/harness/instructions/godot.md`. Godot AI is the editor/runtime MCP
provider. The former Node server, runtime bridge and bridge-only tests are retired.

## Always target the checkout

The harness adapter requires the current worktree's absolute `projectPath` on
every engine call. It finds that exact editor and supplies `session_id` to Godot
AI. It rejects absent or ambiguous editors; it never falls back to another
agent's active editor. `session_manage(op="list")` lists sessions. An optional
explicit `session_id` disambiguates two editors open on the same checkout.

Use separate worktrees and editor processes for parallel writers. Five editors
can share a compatible backend. Keep its version/ports stable during a wave.
Game state belongs to its editor; a main-checkout path is wrong in a worktree.

## Everyday operations

All engine calls below also receive `projectPath`:

- `editor_state`: identify the project, editor readiness and game liveness.
- `scene_get_hierarchy`, `node_get_properties`: inspect the scene being edited.
- `scene_open(path="res://...")`, `node_create`, `node_set_property`, `scene_save`:
  manipulate the real editor scene. Supported mutations participate in Godot undo.
- `script_create` / `script_patch`: persist GDScript and inspect returned diagnostics.
- `logs_read(source="editor", include_details=true)`: parse errors, editor warnings
  and Debugger Errors details. Game-only logs can miss startup parse errors.
- `project_run`: run the project and inspect its reported liveness, then
  `game_manage(op="get_scene_tree"|"get_node_info"|"get_ui_elements")`.
- `game_manage(op="input_sequence", params=...)`: frame-scheduled action inputs.
  Keep input and state assertions tied to the same run; a death invalidates a
  movement reproduction. Human playtesting judges feel.
- `editor_manage(op="game_eval", params=...)`: targeted runtime GDScript when a
  structured query cannot answer the question. Persist chosen changes separately.
- `editor_screenshot`: inspect appearance using the appropriate viewport/game
  source. Read structured state first for ownership, bounds, anchors and properties.
- `project_manage(op="stop")`: stop the game in the targeted editor.

For a misplaced HUD element: inspect the edited/runtime tree and Control
properties, identify its layout owner and container, then capture the relevant
viewport. Fix source through the owning scene/script, rerun and inspect again.

## Import and GUT remain independent of the editor

Resolve `<harness>` to the primary harness checkout, and `<checkout>` to this
task's absolute worktree path:

```text
python <harness>/tools/godot.py import --project <checkout>
python <harness>/tools/godot.py check --project <checkout>
python <harness>/tools/godot.py test --project <checkout> --test-file res://tests/test_<name>.gd
```

These run the pinned engine without visible console windows, bound hangs, and
preserve our GUT pass-banner handling. `check` imports then briefly boots.
Targeted GUT avoids the full-suite hang during iteration. Godot AI's `test_run`
uses `McpTestSuite`; it is not our gameplay test runner. Do not convert tests.

## Setup and upgrades

`tools/godot.py setup --project <checkout> --migrate` installs the pinned addon,
enables `res://addons/godot_ai/plugin.cfg`, registers `_mcp_game_helper`, and writes
both readers' adapter configuration. Use `--dry-run` first. Existing addon edits
are preserved and version conflicts reported. Keep the addon and Python backend
at the same release. Configuration edits may require a Codex refresh; an editor
opened before plugin installation may require reopening the project.

Keep `.godot/`, local MCP config and test outputs out of Git. The addon strips its
runtime helper from exports via its export plugin. Headless imports normally
leave editor MCP inactive; explicit headless editor probes use
`GODOT_AI_ALLOW_HEADLESS=1` and must clean up only their own processes.

Upstream release reference:
https://github.com/hi-godot/godot-ai/blob/v3.2.5/docs/TOOLS.md
