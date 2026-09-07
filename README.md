# Godot game starter

Godot 4.7, GDScript, GL Compatibility, GUT 9.7 and Godot AI 3.2.5, ready for
Claude Code and Codex through the shared harness.

Create a game using the current harness so its machine paths, reader config,
skills and tooling are generated locally:

```text
python <harness>/tools/new_project.py <folder> --name "<Name>" --kind godot --setup
```

The scaffolder copies game content without template Git history or caches,
installs the pinned Godot AI runtime, and configures both readers. Open that
checkout in Godot. Each parallel worktree needs its own editor; all agent calls
include the exact `projectPath`. The shared adapter prevents another worker's
active editor from receiving a call.

A raw clone also needs `python <harness>/tools/godot.py setup --project <checkout>`
before MCP use. Use `--migrate` when adopting a project with the retired Node
Godot MCP bridge. See the harness's `instructions/godot.md` for machine setup.

| Content | Purpose |
|---|---|
| `addons/godot_ai/` | Pinned upstream editor/runtime plugin, with its license |
| `addons/gut/`, `tests/` | GUT behavior sanity checks |
| `CLAUDE.md`, `AGENTS.md` | Shared defaults and initial game bootstrap |
| `docs/GODOT_MCP_TOOLS.md` | Targeting, daily operations and verification |

Run `python <harness>/tools/godot.py check --project <checkout>` for import/boot,
then `test --project <checkout>` for GUT. Visual changes still need a rendered
check; the designer judges game feel.

When maintaining this template, skip CLAUDE.md's FIRST RUN game customization.
Update engine/addon pins through the shared harness and verify a fresh copy.

Upstream: [Godot AI v3.2.5](https://github.com/hi-godot/godot-ai/releases/tag/v3.2.5).
