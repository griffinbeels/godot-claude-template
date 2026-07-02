# godot-claude-template

A Godot 4.7 (GDScript, GL Compatibility) template pre-wired for rapid
prototyping with Claude Code: GUT tests, the godot-mcp live-debugging bridge,
design doctrine baked into `CLAUDE.md`, and a boot-verified skeleton.

**The template bootstraps itself — there is no setup script.** The first time
you open Claude Code in a fresh copy and describe your game, Claude notices
the template markers (project still named `NEW-GAME`, or the FIRST RUN section
still present in `CLAUDE.md`), names the project, replaces the template's git
history with a fresh one, verifies import + tests + boot, and goes straight
into designing your idea.

## Fastest path to prototyping

Clone into a folder named after your game, open Claude Code, describe the
game. That's the whole ritual:

```bash
git clone https://github.com/griffinbeels/godot-claude-template.git my-game
cd my-game
claude
```

> Let's build a game where you play a lighthouse keeper who…

Claude runs the bootstrap (rename, fresh git, pipeline verification) as a
preamble to that first request, then starts the design conversation. Nothing
to remember, no checklist to follow.

**Don't fork.** A fork permanently ties your game's repo to the template and
is the wrong tool — forks are for contributing template improvements back.

### Other ways in

| Path | When to use it | Notes |
|---|---|---|
| `git clone … my-game` (above) | Default — fastest | Bootstrap wipes the template history and re-inits; your game starts as a clean local repo. Publish later with `gh repo create` if you want a remote. |
| GitHub **Use this template** | You want the game on GitHub from minute one | Creates your own repo with clean history; clone it and open Claude. Bootstrap keeps your history and remote — it only wipes *template* history. |
| Download ZIP / copy a local checkout | No network, or you keep a local copy of the template | Same bootstrap; it git-inits from scratch. |

## Prerequisites

- [Claude Code](https://claude.com/claude-code)
- **Godot 4.7** — `CLAUDE.md` carries the binary path used as a shell
  fallback; adjust it if yours differs.
- **The godot MCP server** — [griffinbeels/godot-mcp](https://github.com/griffinbeels/godot-mcp),
  the fork this template is built against — wired into Claude Code (the
  `mcp__godot__*` tools). The in-game half ships in `addons/godot_mcp/`;
  without the server, Claude falls back to shelling out to the Godot binary.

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

Clone this repo (keep the template folder name), tell Claude you're improving
the template — the FIRST RUN section has a maintenance exception and stays
put — then commit and push. Every future game inherits the improvement.
