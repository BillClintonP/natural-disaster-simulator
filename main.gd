extends Node3D
const KEYS = {"forward":KEY_W,"left":KEY_A,"back":KEY_S,"right":KEY_D,"jump":KEY_SPACE,"duck":KEY_CTRL,"sprint":KEY_SHIFT,"reset":KEY_R,"fps":KEY_F3}
var player = preload("res://player.gd").new()
var course = preload("res://course.gd").new()

func _ready():
	for action in KEYS:
		InputMap.add_action(action)
		var key = InputEventKey.new()
		key.physical_keycode = KEYS[action]
		InputMap.action_add_event(action,key)
	add_child(course)
	player.name="Player"
	add_child(player)
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
