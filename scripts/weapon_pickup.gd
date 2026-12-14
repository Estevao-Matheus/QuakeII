extends Area3D

@export var weapon_data: WeaponData
@export var rotate_speed: float = 2.0

@onready var model_anchor: Node3D = $ModelAnchor
@onready var pickup_sound: AudioStreamPlayer3D = $PickupSound
@onready var collision_shape: CollisionShape3D = $CollisionShape3D

var is_collected: bool = false

func _ready() -> void:
	if weapon_data and weapon_data.pickup_model:
		var visual = weapon_data.pickup_model.instantiate()
		model_anchor.add_child(visual)
		visual.scale = Vector3(0.035, 0.035, 0.035)

func _process(delta: float) -> void:
	if not is_collected and model_anchor:
		model_anchor.rotate_y(rotate_speed * delta)

func _on_body_entered(body: Node3D) -> void:
	if is_collected or not body.is_in_group("player") or weapon_data == null:
		return
		
	var weapons_manager = body.get_node_or_null("Camera3D/Weapons")
	if weapons_manager and weapons_manager.has_method("add_weapon"):
		is_collected = true
		weapons_manager.add_weapon(weapon_data)
		model_anchor.visible = false
		collision_shape.set_deferred("disabled", true)
		
		if pickup_sound.stream != null:
			pickup_sound.play()
			await pickup_sound.finished
		queue_free()
