extends CharacterBody3D
@onready var camera_3d: Camera3D = $Camera3D

const SPEED = 5.5
const RUN_SPEED = 10.0
const JUMP_VELOCITY = 5.5

@export var mouse_sensibility = 0.002
@export var camera_pitch_limit = 1.2
@export var max_health: float = 100.0
@onready var hud: CanvasLayer = $HUD

var health: float

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	add_to_group("player")
	health = max_health
	if hud:
		hud.update_health(health)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * mouse_sensibility)
		var change = event.relative.y * mouse_sensibility
		camera_3d.rotation.x = clamp(camera_3d.rotation.x - change, -camera_pitch_limit, camera_pitch_limit)

func _physics_process(delta: float) -> void:
	# Add the gravity.
	
	
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY


	var input_dir := Input.get_vector("move_left", "move_right", "move_foward", "move_backward")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	var current_speed = RUN_SPEED if Input.is_action_pressed("run") else SPEED
	if direction:
		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed
	else:
		velocity.x = move_toward(velocity.x, 0, current_speed)
		velocity.z = move_toward(velocity.z, 0, current_speed)

	move_and_slide()

func take_damage(amount: float) -> void:
	health -= amount
	if hud:
		hud.update_health(health)
	if health <= 0.0:
		die()

func die() -> void:
	get_tree().set_meta("is_victory", false)
	get_tree().change_scene_to_file("res://scenes/end_screen.tscn")
