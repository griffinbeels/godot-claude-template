# Godot Boilerplate Cleanup & Self-Bootstrapping Template — Design

**Date:** 2026-07-01
**Status:** Approved
**Goal:** Turn `BOILER_PLATE_GODOT_PROJECT` into a generic, copy-and-go Godot 4.7
template for rapid prototyping with Claude Code. Copy the folder, open Claude,
describe your game — Claude bootstraps the rest.

## Problem

The folder is a copy of the MAXWIN project with its identity still attached:

1. `project.godot` is named `MAXWIN`.
2. `CLAUDE.md` is the full MAXWIN doc ("incremental gambling game", gambling
   examples woven through otherwise-generic doctrine).
3. A leftover broken worktree at `.claude/worktrees/core-game-design/` points at
   the old `maxwin` repo and contains slot-machine research docs. (Verified: that
   research is committed in the real `maxwin` repo at `a34b61b` on
   `feature/core-game-design` — the copy here is pure residue.)
4. `test_results.xml` artifact at root.
5. `docs/GODOT_MCP_TOOLS.md` says it is "curated for this 2D platformer"
   (residue from `grime-to-five`) and references a nonexistent
   `docs/ARCHITECTURE.md`.
6. The folder is not a git repository, but the Superpowers/worktree workflow
   assumes git.

## Decisions made (with user)

| Question | Decision |
|---|---|
| Git strategy | Boilerplate is its own git repo; each copy deletes `.git` and re-inits fresh |
| Bootstrap trigger | Auto-detect via first-run markers in CLAUDE.md — no command to remember |
| CLAUDE.md shape | Keep all generic doctrine, genericize examples, add "About this game" stub filled at bootstrap |
| Starter skeleton | Minimal boot skeleton (main scene + Common stub + smoke test) — chosen by recommendation while user was away; revisitable |
| Overall approach | A: self-bootstrapping template (script-based B and GitHub-template C rejected) |

## Design

### 1. Purge residue

- Delete `.claude/worktrees/core-game-design/` entirely (and the then-empty
  `.claude/` directory).
- Delete `test_results.xml` (regenerated on every GUT run; already gitignored).
- Nothing else is deleted.

### 2. Generic identity

- `project.godot` → `config/name="NEW-GAME"`. The placeholder doubles as the
  first-run detector.
- Everything else in `project.godot` stays: Godot 4.7 features, GL
  Compatibility, canvas_items stretch/expand, Jolt 3D physics, GUT editor
  plugin, `McpInteractionServer` autoload.
- `application/run/main_scene` is added, pointing at the new `main.tscn`.

### 3. CLAUDE.md rewrite

New structure, top to bottom:

1. **`## FIRST RUN — bootstrap a new game (delete this section when done)`**
   - **Trigger:** project name in `project.godot` is still `NEW-GAME`, **or**
     the folder has no `.git`.
   - **Steps:**
     1. Get the game's name and a one-paragraph pitch from the user's first
        message; ask only for whatever is missing.
     2. Set `config/name` in `project.godot`.
     3. Fill the "About this game" section with the pitch.
     4. If a stale `.git` was copied along, delete it; then `git init -b main`.
     5. Verify the pipeline: `mcp__godot__godot_import` (clean),
        `mcp__godot__godot_run_tests` (green banner),
        `mcp__godot__godot_check` (boots).
     6. Delete this FIRST RUN section from CLAUDE.md.
     7. Initial commit of the whole project.
   - After bootstrap, proceed directly into the user's actual request
     (brainstorming etc.) — bootstrap is a preamble, not a session.
2. **`## About this game`** — one-paragraph stub:
   `_Filled in at first run — see FIRST RUN above._`
3. **All existing doctrine, genericized.** Every section of the MAXWIN
   CLAUDE.md survives with gambling-specific examples swapped for
   genre-neutral ones (player abilities, enemy variants, upgrade effects,
   level events, HUD readouts):
   - System independence as first design priority
   - Data-driven / Resources as the content pipeline
   - Designer-tunable inspector surface as a deliverable
   - Code conventions (unique names, Timers, queue_free, GPUParticles2D,
     naming, signal-driven UI)
   - Hard-won gotchas (timer sweeps, idempotent latches, deferred aggregate
     checks, stale Area2D overlaps)
   - Documentation practice (ARCHITECTURE.md / MAP.md once the core loop
     exists)
   - Capturing preferences meta-rule
   - Godot interaction — MCP-first (tool map, fallback binary path)
   - Testing — GUT (run commands, idiomatic patterns, 9.7 gotchas)
   - Verify before committing
   - Parallel features / worktrees
   - "The human does not write code" framing stays — it is the point of the
     template.

### 4. Minimal boot skeleton

- **`main.tscn` + `main.gd`** — a centered label that reads the project name
  from `ProjectSettings` (`application/config/name`) and displays
  `<name> — booted`. Proves visually (and via `game_screenshot`) that the
  copy runs. Set as the main scene.
- **`common.gd`** — `class_name Common`, holding the (empty) `Group` name
  registry the doctrine references. No autoload.
- **`tests/test_boot.gd`** — GUT smoke test: `main.tscn` instantiates and its
  label is non-empty after `_ready`.
- **`tests/test_mcp_interaction_server.gd`** — kept as-is; it validates the
  MCP discovery-file machinery every copy depends on.

### 5. Docs pass

- `docs/GODOT_MCP_TOOLS.md`: replace "curated for this 2D platformer" /
  "2D action-platformer" wording with generic phrasing; make the
  `ARCHITECTURE.md` reference conditional ("once it exists").
- New `README.md` (for the human): what this template is, what's inside, and
  the three-step start — copy folder → open Claude Code → describe your game.

### 6. Boilerplate's own git repo

- `git init -b main` in the template folder; single initial commit once all
  changes land. The existing `.gitignore` already covers `.godot/`, worktrees,
  `test_results.xml`, and `.godot_mcp_instance.json`.

## Error handling

- **Bootstrap with no pitch given:** Claude asks one question (name + pitch
  together) rather than stalling on two.
- **Copy that accidentally includes `.git`:** bootstrap step 4 explicitly
  deletes it before re-init, so template history never leaks into a game.
- **Verification failure at bootstrap:** stop and report — a broken copy must
  be visible at minute one, not at first feature.

## Testing / acceptance

After implementation, all of the following must pass in the template itself:

1. `mcp__godot__godot_import` — clean import.
2. `mcp__godot__godot_run_tests` — `---- All tests passed! ----` banner
   (boot smoke + MCP server tests).
3. `mcp__godot__godot_check` — boots without errors.
4. Screenshot of the running project shows the `NEW-GAME — booted` label.
5. `git log` shows the spec commit + implementation commit(s).
6. Grep for `MAXWIN|maxwin|gambl|slot|platformer|grime` (case-insensitive)
   over tracked files — excluding third-party `addons/` and this spec, which
   documents the history — returns nothing.

## Out of scope (YAGNI)

- No pre-made folder tree (`scenes/`, `scripts/`, …) — features create their
  own structure.
- No debug overlay, save-system stub, or audio bus layout.
- No `docs/ARCHITECTURE.md` / `docs/MAP.md` — doctrine says create them once
  a core loop exists.
- No bootstrap shell script; no GitHub template repo.

## Amendments (post-review)

**2026-07-01**

1. Task 1 also committed the template baseline (plan-level fix).
2. `.superpowers/` added to `.gitignore` (execution scratch).
3. FIRST RUN hardened per final review: template-maintenance exception,
   stale-scratch cleanup in the fresh-git step, confirm-don't-assume
   else-branch.
