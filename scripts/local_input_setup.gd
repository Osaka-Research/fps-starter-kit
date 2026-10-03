extends Node

# Registers the second local player's input actions (used for local split-screen)
# at runtime, so we don't have to hand-edit project.godot's input map syntax.

func _ready() -> void:
	_add_key_action("p2_forward", KEY_UP)
	_add_key_action("p2_back", KEY_DOWN)
	_add_key_action("p2_left", KEY_LEFT)
	_add_key_action("p2_right", KEY_RIGHT)
	_add_key_action("p2_look_up", KEY_I)
	_add_key_action("p2_look_down", KEY_K)
	_add_key_action("p2_look_left", KEY_J)
	_add_key_action("p2_look_right", KEY_L)
	_add_key_action("p2_shoot", KEY_M)
	_add_key_action("p2_jump", KEY_N)

func _add_key_action(action_name: String, keycode: Key) -> void:
	if InputMap.has_action(action_name):
		return
	InputMap.add_action(action_name)
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	InputMap.action_add_event(action_name, event)
