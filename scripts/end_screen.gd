extends Control

@onready var status_label: Label = $VBoxContainer/StatusLabel

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	
	var is_victory: bool = get_tree().get_meta("is_victory", false)
	if is_victory:
		status_label.text = "FASE CONCLUIDA!"
		status_label.modulate = Color(0.2, 1.0, 0.3)
	else:
		status_label.text = "VOCE MORREU"
		status_label.modulate = Color(1.0, 0.2, 0.2)

func _on_restart_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/level_01.tscn")

func _on_menu_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
