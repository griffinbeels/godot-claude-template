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
