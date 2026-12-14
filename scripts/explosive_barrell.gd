extends RigidBody3D

@export var max_health: float = 30.0
@export var explosion_damage: float = 80.0
@export var explosion_force: float = 12.0

@onready var explosion_area: Area3D = $ExplosionArea
@onready var explosion_sound: AudioStreamPlayer3D = $ExplosionSound
@onready var mesh_node: Node3D = $barrel
@onready var collision_shape: CollisionShape3D = $CollisionShape3D
@onready var explosion_particles: GPUParticles3D = $ExplosionParticles
@onready var explosion_light: OmniLight3D = $ExplosionLight

var health: float
var is_exploded: bool = false

func _ready() -> void:
	health = max_health
	mass = 12.0

func take_damage(amount: float) -> void:
	if is_exploded:
		return
		
	health -= amount
	
	var impulse_dir = Vector3(randf_range(-1.0, 1.0), 0.5, randf_range(-1.0, 1.0)).normalized() * 30.0
	apply_impulse(impulse_dir, Vector3(0, 0.45, 0))

	
	if health <= 0.0:
		explode()

func explode() -> void:
	if is_exploded:
		return
	is_exploded = true
	
	# Esconde o barril e desativa colisao enquanto o som toca
	mesh_node.visible = false
	collision_shape.set_deferred("disabled", true)
	freeze = true
	explosion_particles.emitting = true
	explosion_light.visible = true
	var light_tween = create_tween()
	light_tween.tween_property(explosion_light, "light_energy", 0.0, 0.35)

	if explosion_sound.stream != null:
		explosion_sound.play()
		
	
	for body in explosion_area.get_overlapping_bodies():
		if body == self:
			continue
			
		if body.has_method("take_damage"):
			body.take_damage(explosion_damage)
			
		if body is RigidBody3D:
			var push_dir = global_position.direction_to(body.global_position)
			body.apply_central_impulse((push_dir + Vector3.UP * 0.5) * explosion_force)
			
	if explosion_sound.stream != null:
		await explosion_sound.finished
	queue_free()
