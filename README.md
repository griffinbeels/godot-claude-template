# Godot Boilerplate — copy-and-go template for Claude Code

A Godot 4.7 (GDScript, GL Compatibility) template pre-wired for rapid
prototyping with Claude Code: GUT tests, the godot-mcp live-debugging bridge,
design doctrine baked into `CLAUDE.md`, and a boot-verified skeleton.

## Start a new game (three steps)

1. **Copy this folder** to a new location and rename it after your game.
2. **Open Claude Code** in the copy.
3. **Describe your game** ("let's build a game where…"). Claude notices the
   template markers (project still named `NEW-GAME`, or the FIRST RUN section
   still present in CLAUDE.md), bootstraps — names the project, fresh
   `git init`, verifies import + tests + boot — and then goes straight into
   designing your idea.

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
