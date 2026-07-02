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
