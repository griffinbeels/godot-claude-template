# Godot MCP — the MCP-first toolbox for this project

**The rule: reach for an `mcp__godot__*` tool before writing any Godot shell command.**
The MCP tools **auto-target the current worktree** via `CLAUDE_PROJECT_DIR` (pass **no**
`projectPath`), work on `main` or any worktree, and return structured/visual results. A
non-blocking hook nudges you if you shell out to Godot anyway. Shell out only when no MCP tool
covers the case. (Once `docs/ARCHITECTURE.md` exists, its "Godot MCP (dev tooling)" section explains the architecture.)
The server is [griffinbeels/godot-mcp](https://github.com/griffinbeels/godot-mcp);
`addons/godot_mcp/` in this project is its in-game TCP half.

---

## Three principles the field learned the hard way

1. **Verification is the gate, not the edit.** Never call a feature done off a clean
   `--import`/compile — only off *observed runtime state or a screenshot obtained through the MCP*.
   "A chain of edits without verification is fast autocomplete with extra steps." So after a change:
   `godot_check` (does it still boot?) → `run_project` + inspect the live thing you changed.

2. **Cheap observation before expensive observation.** For routine "is it where/what I expect"
   checks, query **structured state** (`game_get_node_info`, `game_get_property`,
   `game_get_scene_tree`, `game_get_nodes_in_group`) — it's JSON, it's cheap, and it usually tells
   you the answer. Reserve **`game_screenshot`** for the class of bug structured state can't
   represent: visual layering/occlusion, actual pixel position, art/animation glitches, particles.
   A screenshot is the *human-eye, last-resort* tool, not the default channel.

3. **Live tweaks don't persist — write them back.** `game_set_property` / `game_eval` change the
   node in the *running process only*; they do **not** save to the `.tscn`/script. Once you've
   dialed a value in live, write it into the scene/script, then **re-run cold** (`run_project` or
   `godot_check`) to confirm it reproduces on `_ready()` (catches anchor/margin math that only bites
   on load). Skipping the write-back is the #1 way this loop wastes its own gains.

---

## Tool catalog (curated for 2D games)

> The server exposes ~158 tools; the 3D family (CSG, gridmap, nav-3d, light-3d, sky, GI…) exists but
> is rarely needed for 2D work. Below is the set that matters for a typical 2D game. Call with **no
> `projectPath`** unless you deliberately want another checkout.

### Dev loop — headless, no window needed
| Tool | Reach for it when… |
|---|---|
| `godot_import` | Compile-check after editing GDScript/scenes. Surfaces `SCRIPT ERROR`/`Parse Error`. Replaces `--headless --path . --import`. |
| `godot_run_tests` | Run the GUT suite. **Judged by the `---- All tests passed! ----` banner**, so a teardown crash after a pass still reads PASSED. Optional `testFile` (one file) / `unitName` (substring). Replaces `-s gut_cmdln.gd`. |
| `godot_check` | Fast smoke gate: `--import` + a brief headless boot of the main scene; reports script/runtime errors. Use as the "did I break loading?" check before deeper work. |

### Launch / attach / lifecycle
| Tool | Reach for it when… |
|---|---|
| `run_project` | You need a **live windowed instance** to see/drive. Claude spawns it, discovers its port, connects. This is the one whose stdout/stderr the server captures (see log tools). |
| `launch_editor` | Open the project in the Godot editor (for a human to poke). Replaces `-e --path`. |
| `game_attach` | Introspect an instance **you** already opened in the editor (F5). Enables the `game_*` tools against *your* session. Note: does NOT capture host stdout (see log tools). |
| `stop_project` | Stop the `run_project` instance; returns its final captured output. |
| `get_debug_output` | The captured stdout/stderr of the **`run_project`-spawned** instance since a cursor. |

### See & inspect — cheap → expensive (prefer top of this list)
| Tool | Reach for it when… |
|---|---|
| `game_get_scene_tree` | You need the live runtime hierarchy (incl. dynamically-mounted nodes). Can be large — scope with the group/class tools when you can. |
| `game_get_node_info` | **The workhorse for UI/layout.** Full detail on one node: `position`, `size`, `anchor_*`, `offset_*`, `grow_*`, parent container/`CanvasLayer`, methods, signals. In Godot, "position" alone is often *not* the bug — anchors/containers override it. |
| `game_get_ui` | Cheap structured pass over every visible `Control` (position, type, text, disabled) — the fast first look for a HUD/menu issue, no screenshot. |
| `game_get_property` | Sample one property of one node (e.g. `velocity`, `frame`, `modulate`). Cheapest possible check. |
| `game_get_nodes_in_group` / `game_find_nodes_by_class` | "Give me all the enemies / all `Area2D`s" — set/iteration queries by group or class. |
| `game_performance` | FPS, frame time, memory, object/node counts, **orphan count**, draw calls. Profiling + leak checks. |
| `game_get_errors` / `game_get_logs` | Runtime `push_error`/`push_warning`/print since last check — **only for `run_project` instances** (attach has no host pipe). Kills manual stack-trace copy-paste. |
| `game_screenshot` | **Last resort / human-eye:** visual layering, real pixel position, off-screen clipping, art/particle glitches. Not the default check. |

### Drive & mutate the live game (remember: live-only, write back)
| Tool | Reach for it when… |
|---|---|
| `game_set_property` | Nudge one property on the running node (e.g. an anchor/offset) to test a value without recompiling. |
| `game_eval` | Run arbitrary GDScript against the live instance — set up a state, probe anything. The Swiss-army knife. |
| `game_call_method` | Invoke a method on a live node. |
| `game_tween_property` / `game_play_animation` | Preview a tween/animation live. |
| `game_pause` | Freeze the clock to inspect a moment (pair with `game_eval` to set exact state, then step). |
| `game_spawn_node` / `game_instantiate_scene` / `game_remove_node` / `game_reparent_node` | Add/remove/move nodes in the running tree (e.g. spawn an enemy to reproduce a bug). |
| `game_change_scene` | Jump the running game to another scene. |
| `game_emit_signal` / `game_connect_signal` | Fire or wire a signal on the live tree. |

### Simulate input (reproduce bugs deterministically)
`game_key_press`, `game_key_hold` / `game_key_release`, `game_click`, `game_mouse_move` /
`game_mouse_drag`, `game_scroll`, `game_gamepad`, `game_input_action`. Drive the player through a
behavior exactly, rather than describing it — pair with `game_pause` for a frozen, steppable clock.

### Camera / 2D helpers
`game_get_camera` / `game_set_camera`, `game_raycast`, `game_physics_2d`, `game_light_2d`,
`game_parallax`, `game_canvas` — for camera-relative checks (screen-wrap, bounds), collision probes,
and 2D rendering questions.

### Edit files / scenes / project (no window)
`read_file` / `write_file`, `read_scene` / `modify_scene_node` / `add_node` / `remove_scene_node`,
`create_scene`, `manage_autoloads`, `read_project_settings` / `modify_project_settings`,
`list_project_files`, `get_uid` / `update_project_uids`. **Prefer these engine-level tools over
hand-writing `.tscn` diffs** — they follow the editor's own code path, so they can't produce the
subtle node-path/resource-reference errors a text edit can.

---

## Recipes (the sequences worth memorizing)

### Debug a HUD/UI element's position (the canonical live-iteration loop)
1. `run_project` — run the **real scene at real resolution** (HUD anchoring is viewport-dependent; a headless/bare test scene hides the bug).
2. `game_get_ui` — cheap structured pass; find the node and its *actual runtime rect*. Often the numbers already tell you it's wrong — no screenshot yet.
3. `game_screenshot` — **one** shot to see what "wrong" looks like (overlap/clipping/off-screen).
4. `game_get_node_info <hud node>` — read `anchor_*`, `offset_*`, `position`, `size`, `grow_*`, and the parent container/`CanvasLayer`. The bug is frequently an anchor/container, not `position`.
5. `game_set_property` — nudge **one** anchor/offset on the running node.
6. Re-check: `game_get_node_info` (numbers) or `game_screenshot` (visual). Repeat 5–6 until right.
7. **Write the converged value back** to the `.tscn` (`modify_scene_node`) or the script.
8. `run_project` (cold) — confirm the persisted value reproduces the fixed position on `_ready()`.

### Verify a new feature actually works
`godot_check` → `run_project` → `game_key_hold`/`game_click` to drive the new behavior →
`game_get_scene_tree`/`game_get_property` to confirm expected state → `game_get_errors` for silent
failures → `game_screenshot` only for the final visual confirm.

### Reproduce a physics/collision bug deterministically
`run_project` → `game_pause` → `game_eval` to set up the exact repro state → `game_set_property`/
input sim to execute the precise action → `game_raycast`/`game_physics_2d`/`game_get_node_info` on
the colliding bodies → `game_screenshot` last (only if a visual check is needed).

### Check an animation
`game_get_node_info <AnimatedSprite2D/AnimationPlayer>` (current anim/state) → `game_play_animation`
→ `game_get_property … frame/animation_position` to sample without a screenshot → `game_screenshot`
only for a visual glitch (spritesheet bleed, wrong frame).

### Profile / leak-check
`run_project` → `game_performance` sampled during the suspected-slow scenario. Watch
`object_orphan_node_count` (leaks) and `render_total_draw_calls`.

---

## Gotchas & limits (know these)
- **Game feel is the ceiling — the human validates.** MCP screenshots/state verify *mechanical*
  correctness (a jump reaches the right height, a HUD sits at the right pixel). They never tell you
  the jump *feels* floaty or the hit-stop is too long. Acceleration, coyote time, screen shake,
  hit-stop are taste — surface the knob, propose a value, let the human feel it. (See
  `game-feel-claude-cannot-play` memory + the `human-audit` skill.)
- **Structured state is cheaper than screenshots** — see Principle 2. Big `game_get_scene_tree`
  dumps and screenshots cost real tokens; scope queries (`game_get_nodes_in_group`,
  `game_get_node_info` on one node) when you can.
- **Live tweaks don't persist** — see Principle 3. Write back to the `.tscn`, then re-run cold.
- **Log/error tailing is `run_project`-only.** `game_get_logs`/`game_get_errors`/`get_debug_output`
  read the pipe of the instance *the server spawned*. An **attached** editor instance has no host
  pipe — you'll see nothing there (use its on-screen state / `game_eval` instead).
- **One Godot instance ↔ one MCP client.** In parallel worktrees, each session gets its **own**
  instance on its **own** free port (the autoload scans up from 9090) — they don't collide. Don't
  point two clients at one editor instance.
- **The runtime tools are debug/windowed-only** by design — they no-op under `--headless`/release,
  so `game_*` is unavailable during `godot_run_tests`/`godot_import` (that's intentional; those are
  headless).

## When shelling out to Godot is still fine
The nudge is a reminder, not a wall. If a Godot invocation genuinely has no MCP tool (an engine flag
we don't expose, a one-off), run it — just prefer the tool whenever one exists.
