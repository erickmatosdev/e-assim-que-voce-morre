extends SpotLight3D

func _ready():
	if not InputMap.has_action("lanterna"):
		InputMap.add_action("lanterna")
		var ev = InputEventKey.new()
		ev.physical_keycode = KEY_F
		InputMap.action_add_event("lanterna", ev)

func _input(event):
	if event.is_action_pressed("lanterna"):
		visible = not visible
