extends Area3D

func _on_body_entered(body: Node3D) -> void:
	if not body.is_in_group("player"):
		return
		
	var remaining_enemies = get_tree().get_nodes_in_group("enemy").size()
	
	if remaining_enemies == 0:
		get_tree().set_meta("is_victory", true)
		get_tree().change_scene_to_file("res://scenes/end_screen.tscn")
	else:
		print("Saida trancada! Ainda restam ", remaining_enemies, " inimigos.")
