extends Control

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
		_on_start_button_pressed()

func _on_start_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/level_01.tscn")
