# Project Instructions

## FIRST RUN — bootstrap a new game (delete this section when done)

**Trigger:** `config/name` in `project.godot` is still `NEW-GAME`, **or** this
folder has no `.git`. Exception — template maintenance: if the user is
improving the boilerplate template itself rather than starting a game (they'll
say so, or the folder is still named like the template), skip this section
entirely and do NOT touch `.git`. If neither trigger marker is true but this
section still exists, do not assume bootstrap already ran — check `git log`
for template commits (spec/plan/baseline subjects) and ask the user whether
this is a fresh copy before deleting this section.

This folder was just copied from the Godot boilerplate template. Run this
bootstrap as a preamble to the user's first request — then continue straight
into that request (brainstorming, etc.). Do not treat bootstrap as its own
session.

1. **Get the game's name and a one-paragraph pitch** from the user's first
   message. If either is missing, ask ONE question covering both — not two.
2. **Set the name:** `application/config/name` in `project.godot` (using
   Godot AI project settings tools with the current `projectPath`), and retitle this file's H1 to
   `# <Name> — Project Instructions`.
3. **Fill "About this game"** (next section) with the pitch.
4. **Fresh git:** the shared scaffolder excludes template history. If `.git`
   is absent, use `git init -b main`. Preserve any existing repository and remote;
   never delete Git history as an automatic bootstrap step. Remove only copied
   test output if present.
5. **Verify the pipeline:** `python <harness>/tools/godot.py import --project <checkout>` (clean import),
   `python <harness>/tools/godot.py test --project <checkout>` (`---- All tests passed! ----` banner),
   `python <harness>/tools/godot.py check --project <checkout>` (boots). If anything fails, STOP and report — a
   broken copy must surface at minute one, not at the first feature.
6. **Delete this FIRST RUN section** from CLAUDE.md.
7. **Initial commit** of the whole project.

## About this game

_Filled in at first run — see FIRST RUN above._

---

Godot 4.7 (GDScript, GL Compatibility) game, developed through Claude Code and Codex. The rules below are lessons already paid for in previous projects —
follow them from the first feature instead of rediscovering them.

**The human does not write code.** The coding agent writes the code; the human playtests
and tunes. Every design choice optimizes for (a) fast agent iteration and (b) a
rich inspector surface the human can dial in without touching GDScript.

## System independence — the first design priority

The game is a set of **independent systems** — the player controller, each enemy
or obstacle type, upgrades, save/load, each HUD readout. Before adding anything,
ask *"is this its own system that can stand alone?"*, never *"where do I bolt
this onto what already exists?"* A system is independent when you can understand
it, change it, test it, and **throw it out and rewrite it** without touching the
others. That buys: no file collisions across parallel Claude windows, systems
small enough to hold in context, and "this mechanic isn't fun" becoming a
one-system rewrite.

- **Systems talk through thin contracts**, never by reaching into each other's
  internals: a Godot **group + a few agreed method names**, a **signal**, or a
  pluggable **`Resource` strategy**. New behavior plugs in by joining a group /
  implementing the method / assigning a Resource — not by editing the consumer.
- **Depend on capability, not identity** — ask "can you take damage?" via
  group/`has_method`, never "are you a Bat?" `is ClassName` only for
  type-narrowing where you immediately need that concrete API.
- **Dependency direction is one-way.** Shared vocabulary lives in `common.gd`
  (`class_name Common`, **no autoload**) at the bottom; every system depends
  only on it and on contracts, never sideways on a peer. *Signal up, call down.*
  Resist routing gameplay through an autoload just to avoid passing a reference —
  that couples every system to one mutable hub. Reserve autoloads for genuinely
  ambient edge services (save, audio, scene changes).
- **The god-file smell:** when one intended change forces edits across many
  files, or a single file becomes what *every* feature must touch, that's a
  system waiting to be extracted into its own composed component with its own
  contract. One intent → one file. The counterweight: independence is between
  *systems*, not a mandate to shatter one actor into a dozen micro-nodes — one
  readable, sectioned script per actor is the goal; split only when the smell
  appears.
- Extending the game should produce a **new pluggable piece** (a `.tres`, a
  scene, a group member), not a wider core loop.

## Data-driven — Resources are the content pipeline

- **Behavior that will grow in variants is a `Resource` strategy** you
  subclass — upgrade effects, enemy behaviors, weapon stats, level events.
  Adding a variant = a new script/`.tres` assigned in the inspector; zero edits
  to the consuming loop.
- **One authoritative registry per growing set** (upgrades, item types, enemy
  variants), kept **append-only** so shared files never become the merge
  bottleneck. Group/name registries live in `Common` (e.g. `Common.Group`) —
  never bare strings (`add_to_group("enemy")` is a bug;
  `add_to_group(Common.Group.X)` is the pattern).
- **All balance data — costs, damage tables, spawn rates, growth curves — lives
  in `Resource`s and `@export`s, not code.** Use `: Curve` / `: Gradient`
  exports for anything shaped over progression (cost curves, difficulty ramps).

## Designer-tunable inspector surface — part of every feature's deliverable

Every feature must be **fully tunable from the inspector the moment it's
implemented**. Err toward *more* knobs: if trying a value would require a code
edit, it should have been an export.

- **Default to `@export`, not `const`,** for anything a designer would feel
  out — rates, odds, costs, timings, counts, colors, curves. Reserve `const`
  for genuine invariants (protocol constants, structural math).
- **No magic numbers — ever.** A tunable literal becomes an `@export` with a
  sensible default; a fixed one becomes a named `const` (top of the owning
  file, or `Common` if shared). A bare unexplained number in a script is
  treated as a bug.
- **Group the inspector** (`@export_group` / `@export_subgroup`), ordered
  coarse feel first, fine trims after. Many exports with no groups =
  unfinished.
- **Pick the hint that gives the right widget**: `@export_range` (slider),
  `@export_enum`, `@export_flags`, colors, `Curve`/`Gradient`, `: Resource`
  for a pluggable strategy. Never a bare text field for a bounded choice.
- **`##` doc-comment every export** (renders as the inspector tooltip): name
  the feel/behavior it controls and a sane range.
- **Ship working defaults**; put a feature's knobs in one place (scene root or
  one `Resource`), not scattered across child nodes.
- **Plan the export surface during design** (brainstorming/writing-plans), and
  at playtest handoff **list the knobs the human can now turn** — Claude can't
  playtest.

## Code conventions (enforced)

- **`%` unique names over `$` paths** — `%Foo` with *Access as Unique Name*
  enabled; `$Path` breaks silently on re-nesting. `%` is owner-scoped:
  cross-scene access stays `get_node`. A `%` typo only surfaces at runtime —
  boot the scene, not just import.
- **Timer nodes over delta accumulators** for event timing (cooldowns, ticks,
  spawn windows) — never `_x -= delta` and never `get_tree().create_timer()`
  (we want instances we can reset/pause/inspect). `delta` is only for
  continuous integration. Prefer **signals** for cross-script communication
  (UI, feedback, animation hooks).
- **Always `queue_free()`, never `free()`** — a bare `.free()` is a bug
  (mid-signal / mid-iteration use-after-free). If a node must also leave the
  tree *this frame* (e.g. rebuilding a container), use `remove_child(child)`
  then `child.queue_free()`.
- **`GPUParticles2D` only, never `CPUParticles2D`** (GL Compatibility supports
  GPU particles). One-shot effects free themselves on `finished`. Particles
  don't run in headless tests — verify their *behavior* (spawn/trigger) at the
  strategy boundary.
- **Naming:** scripts/scenes/art are `snake_case`; `Resource` `.tres` files
  are `PascalCase` (they name a configured *thing*). Never a space in a
  `res://` path.
- **UI readouts self-mount and subscribe to signals** (find their source by
  group, listen, update). Game logic never reaches into UI nodes; UI never
  mutates game state directly.

## Hard-won gotchas (generic — paid for in previous projects)

- **Terminal states must halt every timer the object owns** (a `stop_timers`
  sweep) — a still-running timer callback firing after "death" can revive the
  object. Also `match` the state in timeout handlers as belt-and-suspenders
  against late timers.
- **One-shot transitions need an idempotent latch** (an `_upgraded`-style
  flag) so a double trigger can't run the effect twice.
- **Defer/coalesce aggregate condition checks** (win/unlock/completion) so a
  transient mid-frame state can't false-trigger them; re-verify inside the
  handler before acting on an expensive consequence.
- **`Area2D` overlap lists are a frame-stale snapshot** — when the same-frame
  answer matters, query the physics space directly instead of reading
  overlaps.

## Documentation practice

- Once the core loop exists, start `docs/ARCHITECTURE.md` — the **why** and
  **how-to-extend**, anchored by a **contracts table** (contract → shape → who
  implements → who consumes) — and `docs/MAP.md` (intent → first file to open,
  one screen). Each new system/contract adds a row; the tables grow, the core
  doesn't. Don't create them speculatively before there are systems to map.
- `##` doc-comments on classes and members (inspector tooltips + F1) carry the
  per-member detail; the docs carry the cross-file why.

## Capturing preferences (meta-rule)

When the user states a Godot/GDScript style, design, or workflow preference,
**record it in this file** (and in Claude memory) so future sessions follow it
automatically. Don't wait to be asked twice.

## Godot interaction — Godot AI

Read `~/.claude/harness/instructions/godot.md` for shared setup and
[`docs/GODOT_MCP_TOOLS.md`](docs/GODOT_MCP_TOOLS.md) for this project's tool map.
Use the native `godot_ai` MCP tools for editor and runtime work. Every engine
call requires the current checkout's absolute `projectPath`; the shared adapter
resolves its editor session without an active-editor fallback. Parallel writers
own separate worktrees and editors on the shared backend.

Use `editor_state`, `scene_get_hierarchy` and `node_get_properties` for editor
state; `project_run`, `game_manage` and `editor_screenshot` for a running game.
Import and GUT use the shared `python <harness>/tools/godot.py` CLI and do not
require an editor. Godot AI's `test_run` is not the GUT runner.

The pinned `addons/godot_ai` plugin and `_mcp_game_helper` autoload supply the
editor/runtime integration. Update them with the shared setup tool, keeping the
addon/backend release matched. Do not reinstall the retired Node MCP bridge.

## Testing — GUT

**GUT 9.7.0 (`addons/gut/`) is the project's ONLY test framework.** Every test
is a `GutTest` (`extends GutTest`, `test_*` methods, GUT asserts —
`assert_eq`/`assert_true`/`assert_not_null`/`assert_almost_eq`/…) living in
`tests/`. TDD's RED step is "write a failing `GutTest`." Do NOT add
`extends SceneTree` test scripts or any bespoke runner.

- **Run tests: `python <harness>/tools/godot.py test --project <checkout>`** (omit
  `--test-file` for the suite; use `--test-file res://tests/test_<name>.gd` to narrow).
- *Fallback* (config in `.gutconfig.json`, what it runs under the hood):
  `"…Godot…exe" --headless -s res://addons/gut/gut_cmdln.gd`; one file:
  `… gut_cmdln.gd -gdir= -gtest=res://tests/test_<name>.gd` — the empty
  `-gdir=` is REQUIRED (`-gtest=` is *additive* to the config's `dirs`);
  substring: `-gunit_test_name=<substr>`.
- **Judge a run by GUT's printed `---- All tests passed! ----` banner (+ the
  JUnit XML `test_results.xml`), NOT the process exit code.** Headless Godot
  can occasionally `SIGSEGV` during `quit()` teardown AFTER GUT has printed
  its summary and written the XML — an engine teardown flake, not a test
  failure.

### Writing tests — idiomatic GUT

- `watch_signals` + `assert_signal_emitted[_with_parameters]`/
  `assert_signal_emit_count`; `double`/`stub`/`assert_called` (but KEEP
  pluggable `Resource`-strategy seams over `double()`);
  `use_parameters(CASES)` for case tables; the most specific `assert_*`
  (`assert_gt`/`assert_lt`/`assert_almost_eq`).
- Add nodes with `add_child_autofree(node)` (TYPE-annotate it — its return is
  untyped, `:=` won't infer) and bare objects with `autofree(obj)`; never
  manual `free()` (`queue_free()` only when asserting on post-free state).
- **`GutTest` is a `Node`, not a `SceneTree`** — SceneTree idioms become
  `get_tree().X`: `get_tree().root`, `get_tree().paused`,
  `get_tree().call_group(...)`. To stage a `current_scene` (must be a direct
  child of root): `get_tree().root.add_child(world)` + set
  `get_tree().current_scene = world` + `autofree(world)` + reset to `null` in
  `after_each()`.

### GUT-9.7 gotchas

- Idle frames: `await wait_process_frames(n)`. Physics:
  `await wait_physics_frames(n)`. NEVER the deprecated `wait_frames`.
- **Per-tick SAMPLING loops** (counting/measuring something EACH tick against
  a tuned threshold) must use `await get_tree().physics_frame` —
  `wait_physics_frames(1)` over-waits ~2× per call and silently doubles
  simulated time. (`wait_physics_frames(N)` is fine for a one-shot wait.)
- A `watch_signals` emitter that frees ITSELF the same beat it emits →
  query-on-freed-object error; use a manual connected counter for that one
  assertion.
- A test that deliberately triggers `push_error` auto-FAILS unless you consume
  it with `assert_push_error("<text>")`.
- `assert_almost_eq` is float-scalar only (`Color`/`Vector`/`Rect` →
  `assert_true(a.is_equal_approx(b), m)`).
  `assert_signal_emitted_with_parameters` takes no message arg.

## Verify before committing

Run `python <harness>/tools/godot.py check --project <checkout>` for import and
a brief boot, then targeted GUT files through `test --test-file`. For visual
changes, run that checkout through Godot AI and inspect its actual screenshot.
Human playtesting remains the gate for feel.

## Parallel features (worktrees)

When building alongside other in-progress features (multiple Claude windows),
use the worktree flow (`/start-feature` … `/wrap-feature`). Sequential solo
work can commit to `main` directly.

- Branch from **local `main` HEAD** (origin is usually stale).
- **Risky-merge files: `*.tscn`, `*.tres`, `project.godot`** — Godot corrupts
  these on a bad merge. Two parallel features must never edit the same one; if
  they would, sequence or partition them. `.gd`/text conflicts may be
  auto-resolved; scene/resource conflicts stop for the human.
- Keep shared registries (`Common.*`, `project.godot`) **append-only** so they
  never become the merge bottleneck.
- Each worktree is a full, runnable game — playtest it without merging first.
- At "ready to playtest": surface the worktree path, the launch command, a
  playtest checklist, and the **newly exposed inspector knobs**.
