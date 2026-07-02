extends GutTest

## Unit tests for the McpInteractionServer discovery-file helpers. The script is
## instantiated WITHOUT being added to the tree, so _ready() never fires and no
## real TCP port/socket is opened during the suite.

const MCP_SCRIPT := preload("res://addons/godot_mcp/mcp_interaction_server.gd")
const TEST_DISCOVERY_PATH := "user://test_godot_mcp_instance.json"

var _server  # untyped: the script has no class_name

func before_each() -> void:
	_server = Node.new()
	_server.set_script(MCP_SCRIPT)
	autofree(_server)  # freed without ever entering the tree

func after_each() -> void:
	if FileAccess.file_exists(TEST_DISCOVERY_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_DISCOVERY_PATH))

func test_discovery_payload_has_expected_fields() -> void:
	var payload: Dictionary = _server._build_discovery_payload(12345)
	assert_eq(int(payload["port"]), 12345, "port carried through")
	assert_gt(int(payload["pid"]), 0, "pid is a real process id")
	assert_ne(str(payload["project"]), "", "project path is populated")
	assert_gt(int(payload["started"]), 0, "started timestamp populated")

func test_write_discovery_file_round_trips() -> void:
	_server._write_discovery_file(TEST_DISCOVERY_PATH, 9099)
	assert_true(FileAccess.file_exists(TEST_DISCOVERY_PATH), "file written")
	var handle: FileAccess = FileAccess.open(TEST_DISCOVERY_PATH, FileAccess.READ)
	var parsed = JSON.parse_string(handle.get_as_text())
	handle.close()
	assert_eq(int(parsed["port"]), 9099, "written JSON carries the port")

func test_delete_discovery_file_removes_it() -> void:
	_server._write_discovery_file(TEST_DISCOVERY_PATH, 9099)
	_server._delete_discovery_file(TEST_DISCOVERY_PATH)
	assert_false(FileAccess.file_exists(TEST_DISCOVERY_PATH), "file deleted")
