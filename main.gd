extends Label
## Template boot screen: proves a fresh copy runs end-to-end by showing the
## project name straight from ProjectSettings. Replace with the real main
## scene once the game has one.

func _ready() -> void:
	text = "%s — booted" % ProjectSettings.get_setting("application/config/name", "unnamed project")
