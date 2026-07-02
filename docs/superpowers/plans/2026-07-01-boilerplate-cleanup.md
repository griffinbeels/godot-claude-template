# Boilerplate Cleanup & Self-Bootstrapping Template — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Turn this folder into a generic, copy-and-go Godot 4.7 template: copy → open Claude Code → describe your game → Claude bootstraps and starts designing.

**Architecture:** Purge MAXWIN residue, make `NEW-GAME` the placeholder/first-run detector, ship a self-bootstrapping CLAUDE.md (FIRST RUN section + About-this-game stub + genericized doctrine), a minimal boot skeleton (`main.tscn`/`main.gd`/`common.gd` + GUT smoke test), a genericized MCP tool doc, and a human-facing README. The template is its own git repo (already initialized; spec committed at root commit `28bdc95`).

**Tech Stack:** Godot 4.7 (GDScript, GL Compatibility), GUT 9.7, godot-mcp addon, git.

**Spec:** `docs/superpowers/specs/2026-07-01-boilerplate-cleanup-design.md`

## Global Constraints

- Godot 4.7, GL Compatibility renderer — do not touch renderer/physics settings in `project.godot`.
- Placeholder project name is exactly `NEW-GAME` (it is the first-run detector).
- GUT 9.7 is the only test framework; tests extend `GutTest`, live in `tests/`, run via `mcp__godot__godot_run_tests`; judge runs by the `---- All tests passed! ----` banner, not exit code.
- MCP-first: use `mcp__godot__*` tools for import/tests/boot checks, not raw Godot shell commands.
- GDScript uses tab indentation; files are `snake_case`; every `##` doc-comment style per existing files.
- Do not modify anything under `addons/` (third-party).
- Commit messages: imperative mood, ending with `Co-Authored-By: Claude Fable 5 <noreply@anthropic.com>`.
- Wave note: Tasks 2, 3, 4 touch disjoint files and could fan out in parallel, but each is minutes of work — sequential execution in one session is recommended; skip worktree isolation.

---

### Task 1: Purge MAXWIN residue

**Files:**
- Delete: `.claude/worktrees/core-game-design/` (entire directory), then the empty `.claude/` directory
- Delete: `test_results.xml`

**Interfaces:**
- Consumes: nothing.
- Produces: a clean tree for later tasks; the residue grep in Task 5 depends on this.

Background: the worktree copy is dead residue — its `.git` file points at `C:/Users/griff/Desktop/gamedev/maxwin/.git/worktrees/core-game-design`, and its research docs are committed in the real `maxwin` repo (commit `a34b61b` on `feature/core-game-design`). Deleting the copy loses nothing, and the `maxwin` repo's worktree record points at its own path, so no `git worktree prune` is needed anywhere. `test_results.xml` is a GUT run artifact, already gitignored.

- [ ] **Step 1: Delete the residue**

```powershell
Remove-Item -Recurse -Force ".claude\worktrees"
Remove-Item -Force ".claude" -Confirm:$false   # now empty
Remove-Item -Force "test_results.xml"
```

- [ ] **Step 2: Verify deletion**

Run: `Get-ChildItem -Force .` — expect NO `.claude` directory and NO `test_results.xml` in the listing.

- [ ] **Step 3: Commit the template baseline**

The repo currently contains only the spec commit (`28bdc95`) — every pre-existing template file (addons, config, docs, tests, icon) is still untracked. Now that the residue is gone, commit the baseline so later tasks produce meaningful diffs:

```bash
git add -A
git status --short   # review: expect addons/, docs/, tests/, config files; NO .claude/, NO test_results.xml (deleted/ignored)
git commit -m "Import template baseline: GUT, godot-mcp, config, docs

Co-Authored-By: Claude Fable 5 <noreply@anthropic.com>"
```

---

### Task 2: Boot skeleton + generic identity (TDD)

**Files:**
- Create: `tests/test_boot.gd`
- Create: `main.gd`
- Create: `main.tscn`
- Create: `common.gd`
- Modify: `project.godot` (rename to `NEW-GAME`, set main scene)

**Interfaces:**
- Consumes: nothing.
- Produces: `res://main.tscn` (root `Label` named `Main`, script `res://main.gd`, `_ready()` sets `text` to `"<project name> — booted"`); `class_name Common` with inner `class Group` (empty registry). CLAUDE.md (Task 3) and README (Task 4) reference these by these exact names.

- [ ] **Step 1: Write the failing test**

Create `tests/test_boot.gd` with exactly:

```gdscript
extends GutTest
## Boot smoke suite for the template skeleton: the main scene must instantiate
## cleanly and announce which project booted; Common must be referenceable.

const MAIN_SCENE := preload("res://main.tscn")

func test_main_scene_shows_project_name_on_ready() -> void:
	var boot_label: Label = add_child_autofree(MAIN_SCENE.instantiate())
	var project_name: String = str(ProjectSettings.get_setting("application/config/name", ""))
	assert_ne(project_name, "", "project has a name configured")
	assert_true(boot_label.text.contains(project_name),
		"boot label text ('%s') shows the project name" % boot_label.text)

func test_common_group_registry_is_referenceable() -> void:
	assert_not_null(Common.Group, "Common.Group registry resolves")
```

- [ ] **Step 2: Run the test to verify it fails**

Run: `mcp__godot__godot_run_tests` with `testFile: "res://tests/test_boot.gd"`.
Expected: FAILURE — the script cannot load because `res://main.tscn` does not exist (GUT reports a script/parse error for the test file, or the run errors on the missing preload). This is the RED state.

- [ ] **Step 3: Create `common.gd`**

Create `common.gd` (project root) with exactly:

```gdscript
class_name Common
## Shared vocabulary for cross-system contracts (group names, shared enums).
## Deliberately NOT an autoload — reference it statically as `Common.Group.X`.
## Keep every registry in here append-only so parallel features never fight
## over this file.


## Group-name registry: systems join and find each other through these
## constants, never bare strings. Add one `const` per group as systems appear,
## e.g. `const DAMAGEABLE := "damageable"`.
class Group:
	pass
```

- [ ] **Step 4: Create `main.gd`**

Create `main.gd` (project root) with exactly:

```gdscript
extends Label
## Template boot screen: proves a fresh copy runs end-to-end by showing the
## project name straight from ProjectSettings. Replace with the real main
## scene once the game has one.

func _ready() -> void:
	text = "%s — booted" % ProjectSettings.get_setting("application/config/name", "unnamed project")
```

- [ ] **Step 5: Create `main.tscn`**

Create `main.tscn` (project root) with exactly:

```
[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="res://main.gd" id="1_main"]

[node name="Main" type="Label"]
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
text = "booted"
horizontal_alignment = 1
vertical_alignment = 1
script = ExtResource("1_main")
```

(A hand-written file is fine here — this is a brand-new single-node scene with no existing references to break. The UID is assigned in Step 7.)

- [ ] **Step 6: Update `project.godot`**

Use `mcp__godot__modify_project_settings` to set `application/config/name` to `NEW-GAME`, and `mcp__godot__set_main_scene` to set the main scene to `res://main.tscn`. Fallback if the MCP tools reject the call: edit `project.godot` directly so the `[application]` section reads:

```
[application]

config/name="NEW-GAME"
run/main_scene="res://main.tscn"
config/features=PackedStringArray("4.7", "GL Compatibility")
config/icon="res://icon.svg"
```

- [ ] **Step 7: Assign UIDs and import**

Run: `mcp__godot__update_project_uids`, then `mcp__godot__godot_import`.
Expected: clean import, no `SCRIPT ERROR`/`Parse Error`. This also generates `.uid` sidecar files for the new scripts — keep them.

- [ ] **Step 8: Run the test to verify it passes**

Run: `mcp__godot__godot_run_tests` with `testFile: "res://tests/test_boot.gd"`.
Expected: `---- All tests passed! ----` (2 passing tests).

- [ ] **Step 9: Boot smoke**

Run: `mcp__godot__godot_check`.
Expected: import + headless boot of `main.tscn` with no script/runtime errors.

- [ ] **Step 10: Commit**

```bash
git add main.gd main.tscn common.gd tests/test_boot.gd project.godot *.uid tests/*.uid
git commit -m "Add boot skeleton and NEW-GAME placeholder identity

Co-Authored-By: Claude Fable 5 <noreply@anthropic.com>"
```

(If `git add *.uid` matches nothing, drop that glob — UID sidecars may land under different names; `git status` is the source of truth for what the import generated.)

---

### Task 3: Rewrite CLAUDE.md (self-bootstrapping + genericized doctrine)

**Files:**
- Modify: `CLAUDE.md` (full replacement)

**Interfaces:**
- Consumes: `NEW-GAME` placeholder and `main.tscn`/`common.gd` names from Task 2.
- Produces: the FIRST RUN contract that every copied project executes.

- [ ] **Step 1: Replace CLAUDE.md**

Replace the entire contents of `CLAUDE.md` with exactly:

````markdown
# Project Instructions

## FIRST RUN — bootstrap a new game (delete this section when done)

**Trigger:** `config/name` in `project.godot` is still `NEW-GAME`, **or** this
folder has no `.git`. If neither is true, this section should already have been
deleted — delete it now and carry on.

This folder was just copied from the Godot boilerplate template. Run this
bootstrap as a preamble to the user's first request — then continue straight
into that request (brainstorming, etc.). Do not treat bootstrap as its own
session.

1. **Get the game's name and a one-paragraph pitch** from the user's first
   message. If either is missing, ask ONE question covering both — not two.
2. **Set the name:** `application/config/name` in `project.godot` (via
   `mcp__godot__modify_project_settings`), and retitle this file's H1 to
   `# <Name> — Project Instructions`.
3. **Fill "About this game"** (next section) with the pitch.
4. **Fresh git:** if a `.git` folder was copied along from the template, delete
   it — template history must not leak into the game. Then `git init -b main`.
5. **Verify the pipeline:** `mcp__godot__godot_import` (clean import),
   `mcp__godot__godot_run_tests` (`---- All tests passed! ----` banner),
   `mcp__godot__godot_check` (boots). If anything fails, STOP and report — a
   broken copy must surface at minute one, not at the first feature.
6. **Delete this FIRST RUN section** from CLAUDE.md.
7. **Initial commit** of the whole project.

## About this game

_Filled in at first run — see FIRST RUN above._

---

Godot 4.7 (GDScript, GL Compatibility) game, developed exclusively through
Claude Code. The rules below are lessons already paid for in previous projects —
follow them from the first feature instead of rediscovering them.

**The human does not write code.** Claude writes everything; the human playtests
and tunes. Every design choice optimizes for (a) fast Claude iteration and (b) a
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

## Godot interaction — MCP-FIRST

**For ALL Godot interaction — import, tests, running the game, the editor, and
live inspection/debugging — use the `mcp__godot__*` tools before writing any
terminal command that invokes the Godot binary or reads/edits scenes/project
files.** They auto-target the current worktree (pass no path) and return
structured/visual results. Everyday map:

- Compile-check → `godot_import`
- Run tests → `godot_run_tests`
- Import + boot smoke → `godot_check`
- Run the game → `run_project` (then `game_screenshot` / `game_get_scene_tree`
  / `game_get_node_info` to see and drive it)
- Open the editor → `launch_editor`; introspect a game opened in the editor →
  `game_attach`

The full tool catalog, field principles (structured-state-before-screenshots;
verify-don't-just-compile), gotchas, and debugging recipes live in
[`docs/GODOT_MCP_TOOLS.md`](docs/GODOT_MCP_TOOLS.md); read it.

The raw Godot commands below are the **fallback** (what the MCP tools run under
the hood) for the rare case no tool covers:

- Godot binary: `"C:\Users\griff\Desktop\gamedev\godot\Godot_v4.7-stable_win64.exe"`
- Import: `"…Godot…exe" --headless --path <proj> --import`

The `McpInteractionServer` autoload (`addons/godot_mcp/`) is the in-game TCP
half of the MCP's `game_*` tools. It only runs in debug, windowed sessions; it
writes a `.godot_mcp_instance.json` discovery file at the project root
(gitignored).

## Testing — GUT

**GUT 9.7.0 (`addons/gut/`) is the project's ONLY test framework.** Every test
is a `GutTest` (`extends GutTest`, `test_*` methods, GUT asserts —
`assert_eq`/`assert_true`/`assert_not_null`/`assert_almost_eq`/…) living in
`tests/`. TDD's RED step is "write a failing `GutTest`." Do NOT add
`extends SceneTree` test scripts or any bespoke runner.

- **Run tests — MCP-first: `mcp__godot__godot_run_tests`** (no args = whole
  suite; `testFile` = one file; `unitName` = substring).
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

## Verify before committing — MCP-first

Compile-check with `mcp__godot__godot_import` (or `godot_check` for import +
boot smoke). A `%` unique-name mistake only surfaces at runtime, so also
`mcp__godot__run_project` and inspect the live tree, or `godot_check`. Then run
the full suite with `mcp__godot__godot_run_tests`.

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
````

- [ ] **Step 2: Verify no residue remains**

Run: `Select-String -Path CLAUDE.md -Pattern "MAXWIN|gambl|slot|prestige|grime|payout|autospin" -CaseSensitive:$false`
Expected: no matches.

- [ ] **Step 3: Commit**

```bash
git add CLAUDE.md
git commit -m "Genericize CLAUDE.md with first-run bootstrap contract

Co-Authored-By: Claude Fable 5 <noreply@anthropic.com>"
```

---

### Task 4: Docs pass — genericize MCP tool doc, add README

**Files:**
- Modify: `docs/GODOT_MCP_TOOLS.md:7` (ARCHITECTURE.md reference) and `docs/GODOT_MCP_TOOLS.md:33-36` (platformer wording)
- Create: `README.md`

**Interfaces:**
- Consumes: `NEW-GAME` placeholder, `main.tscn`/`common.gd` names from Task 2, FIRST RUN contract from Task 3 (README describes the three-step start).
- Produces: nothing later tasks rely on.

- [ ] **Step 1: Genericize `docs/GODOT_MCP_TOOLS.md`**

Edit 1 — old string:

```
covers the case. (Architecture + how it works: `docs/ARCHITECTURE.md` → "Godot MCP (dev tooling)".)
```

new string:

```
covers the case. (Once `docs/ARCHITECTURE.md` exists, its "Godot MCP (dev tooling)" section explains the architecture.)
```

Edit 2 — old string:

```
## Tool catalog (curated for this 2D platformer)

> The server exposes ~158 tools; the 3D family (CSG, gridmap, nav-3d, light-3d, sky, GI…) exists but
> is irrelevant here. Below is the set that matters for a 2D action-platformer. Call with **no
> `projectPath`** unless you deliberately want another checkout.
```

new string:

```
## Tool catalog (curated for 2D games)

> The server exposes ~158 tools; the 3D family (CSG, gridmap, nav-3d, light-3d, sky, GI…) exists but
> is rarely needed for 2D work. Below is the set that matters for a typical 2D game. Call with **no
> `projectPath`** unless you deliberately want another checkout.
```

- [ ] **Step 2: Create `README.md`**

Create `README.md` (project root) with exactly:

```markdown
# Godot Boilerplate — copy-and-go template for Claude Code

A Godot 4.7 (GDScript, GL Compatibility) template pre-wired for rapid
prototyping with Claude Code: GUT tests, the godot-mcp live-debugging bridge,
design doctrine baked into `CLAUDE.md`, and a boot-verified skeleton.

## Start a new game (three steps)

1. **Copy this folder** to a new location and rename it after your game.
2. **Open Claude Code** in the copy.
3. **Describe your game** ("let's build a game where…"). Claude notices the
   template markers (project still named `NEW-GAME`), bootstraps — names the
   project, fresh `git init`, verifies import + tests + boot — and then goes
   straight into designing your idea.

## What's inside

| Piece | What it gives you |
|---|---|
| `CLAUDE.md` | First-run bootstrap contract + the design doctrine Claude follows |
| `addons/gut/` | GUT 9.7 test framework (suite in `tests/`, config in `.gutconfig.json`) |
| `addons/godot_mcp/` | Live game inspection/driving bridge for Claude (MCP autoload) |
| `main.tscn` / `main.gd` | Minimal boot scene proving a fresh copy runs |
| `common.gd` | `Common` shared-vocabulary stub (append-only group registry) |
| `docs/GODOT_MCP_TOOLS.md` | Claude's field guide to the Godot MCP tools |

## Maintaining the template itself

This folder is its own git repo. Improve the template here, commit, and future
copies inherit it. (Copies delete `.git` and re-init fresh at bootstrap, so
template history never leaks into a game.)
```

- [ ] **Step 3: Verify no residue remains in docs**

Run: `Select-String -Path docs\GODOT_MCP_TOOLS.md,README.md -Pattern "MAXWIN|gambl|slot|platformer|grime" -CaseSensitive:$false`
Expected: no matches.

- [ ] **Step 4: Commit**

```bash
git add docs/GODOT_MCP_TOOLS.md README.md
git commit -m "Genericize MCP tool doc and add template README

Co-Authored-By: Claude Fable 5 <noreply@anthropic.com>"
```

---

### Task 5: Final acceptance sweep

**Files:**
- Modify: none expected (commit strays only if verification surfaces them)

**Interfaces:**
- Consumes: everything above.
- Produces: the accepted template.

- [ ] **Step 1: Residue grep over the whole template**

Run (from project root):
`Get-ChildItem -Recurse -File | Where-Object { $_.FullName -notmatch '\\(\.godot|\.git|addons)\\' -and $_.Name -ne '2026-07-01-boilerplate-cleanup-design.md' -and $_.Name -ne '2026-07-01-boilerplate-cleanup.md' } | Select-String -Pattern "MAXWIN|gambl|slot|platformer|grime" -CaseSensitive:$false`
Expected: no matches. (The spec and this plan document the history and are exempt.)

- [ ] **Step 2: Full pipeline verification**

Run in order:
1. `mcp__godot__godot_import` — expected: clean.
2. `mcp__godot__godot_run_tests` (no args, whole suite) — expected:
   `---- All tests passed! ----` (boot smoke + MCP interaction server tests).
3. `mcp__godot__godot_check` — expected: boots without errors.
4. `mcp__godot__run_project` then `mcp__godot__game_screenshot` — expected: a
   window showing the centered text `NEW-GAME — booted`. Then
   `mcp__godot__stop_project`.

- [ ] **Step 3: Confirm clean tree and history**

Run: `git status --short` — expected: empty (untracked `.godot/`, `test_results.xml`, `.godot_mcp_instance.json` are ignored).
Run: `git log --oneline` — expected: spec commit, baseline commit (Task 1), then one commit each for Tasks 2–4 (5 total).

- [ ] **Step 4: Report to the human**

Summarize: what the template now contains, the copy-and-go ritual, and that the whole pipeline was verified green (with the screenshot as evidence).
