extends CharacterBody3D

signal state_changed(new_state)

enum State {
	PATROL,
	ENGAGE,
	FOLLOW
}

@export_group("Stats")
@export var max_health: float = 40.0
@export var patrol_speed: float = 3.0
@export var chase_speed: float = 5.5
@export var patrol_radius: float = 8.0

@export_group("Combat")
@export var fire_rate: float = 0.8
@export var damage: float = 10.0
@export var projectile_scene: PackedScene
@export var shoot_sound_stream: AudioStream

@onready var collision_shape: CollisionShape3D = $CollisionShape3D
@onready var anim_player: AnimationPlayer = $soldier/AnimationPlayer
@onready var navigation_agent: NavigationAgent3D = $NavigationAgent3D
@onready var end_of_gun: Marker3D = $EndOfGun
@onready var raycast: RayCast3D = $RayCast3D
@onready var shoot_sound: AudioStreamPlayer3D = $ShootSound
@onready var player_detection: Area3D = $PlayerDetection
@onready var cooldown: Timer = $Cooldown
@onready var patrol_timer: Timer = $PatrolTimer
@onready var navigation_timer: Timer = $NavigationTimer

var health: float
var is_dead: bool = false
var current_state: State = State.PATROL: set = set_state
var player: Node3D = null

var origin: Vector3 = Vector3.ZERO
var patrol_location: Vector3 = Vector3.ZERO
var patrol_location_reached: bool = false

const ANIM_NAME = "soldierAction"
const IDLE_START = 14.6
const IDLE_END = 17.5
const WALK_START = 21.5
const WALK_END = 22.6
const RUN_START = 10.9
const RUN_END = 11.4
const SHOOT_START = 0.0
const SHOOT_END = 1.1
const PAIN_START = 5.1
const PAIN_END = 5.5
const DEATH_START = 30.8
const DEATH_END = 34.0

var is_in_pain: bool = false

func _ready() -> void:
	add_to_group("enemy")
	health = max_health
	raycast.add_exception(self)
	cooldown.wait_time = fire_rate
	set_state(State.PATROL)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	if is_in_pain:
		velocity.x = 0
		velocity.z = 0
		move_and_slide()
		return

	if is_dead:
		velocity.x = 0.0
		velocity.z = 0.0
		move_and_slide()
		return

	match current_state:
		State.PATROL:
			if player != null and can_see_player():
				set_state(State.ENGAGE)
				move_and_slide()
				return
				
			if not patrol_location_reached:
				if navigation_agent.is_navigation_finished():
					patrol_location_reached = true
					velocity.x = 0.0
					velocity.z = 0.0
					play_anim_loop(IDLE_START, IDLE_END)
					patrol_timer.start()
				else:
					var next_path_pos = navigation_agent.get_next_path_position()
					var direction = global_position.direction_to(next_path_pos)
					direction.y = 0.0
					direction = direction.normalized()
					
					velocity.x = direction.x * patrol_speed
					velocity.z = direction.z * patrol_speed
					
					if direction.length() > 0.01:
						var target_angle = atan2(-direction.x, -direction.z)
						rotation.y = lerp_angle(rotation.y, target_angle, 8.0 * delta)
						
					play_anim_loop(WALK_START, WALK_END)
				
		State.ENGAGE:
			if player != null:
				if not can_see_player():
					set_state(State.FOLLOW)
					move_and_slide()
					return
					
				velocity.x = 0.0
				velocity.z = 0.0
				
				var dir_to_player = global_position.direction_to(player.global_position)
				var target_angle = atan2(-dir_to_player.x, -dir_to_player.z)
				rotation.y = lerp_angle(rotation.y, target_angle, 10.0 * delta)
				
				if abs(angle_difference(rotation.y, target_angle)) < 0.15:
					shoot()
				else:
					play_anim_loop(IDLE_START, IDLE_END)
			else:
				set_state(State.PATROL)
				
		State.FOLLOW:
			if player != null:
				if can_see_player() and player_detection.overlaps_body(player):
					navigation_timer.stop()
					set_state(State.ENGAGE)
					move_and_slide()
					return
					
				navigation_agent.target_position = player.global_position
				
				if not navigation_agent.is_navigation_finished():
					var next_path_pos = navigation_agent.get_next_path_position()
					var direction = global_position.direction_to(next_path_pos)
					direction.y = 0.0
					direction = direction.normalized()
					
					velocity.x = direction.x * chase_speed
					velocity.z = direction.z * chase_speed
					
					if direction.length() > 0.01:
						var target_angle = atan2(-direction.x, -direction.z)
						rotation.y = lerp_angle(rotation.y, target_angle, 10.0 * delta)
						
					play_anim_loop(RUN_START, RUN_END)

	move_and_slide()

func play_anim_loop(start_sec: float, end_sec: float) -> void:
	if not anim_player or not anim_player.has_animation(ANIM_NAME):
		return
	if not anim_player.is_playing() or anim_player.current_animation_position < start_sec or anim_player.current_animation_position > end_sec:
		anim_player.play_section(ANIM_NAME, start_sec, end_sec)


func set_state(new_state: int) -> void:
	if new_state == State.PATROL:
		origin = global_position
		patrol_location_reached = true
		patrol_timer.start()
	elif new_state == State.FOLLOW:
		navigation_timer.start()
		
	current_state = new_state
	state_changed.emit(current_state)

func shoot() -> void:
	if projectile_scene == null:
		return
		
	if cooldown.is_stopped():
		if anim_player and anim_player.has_animation(ANIM_NAME):
			anim_player.play_section(ANIM_NAME, SHOOT_START, SHOOT_END)
			
		var projectile = projectile_scene.instantiate()
		projectile.shooter = self
		projectile.damage = damage
		get_tree().current_scene.add_child(projectile)
		projectile.global_position = end_of_gun.global_position
		
		var aim_target = player.global_position + Vector3(0, 1.0, 0)
		projectile.look_at(aim_target)
		
		if shoot_sound_stream != null:
			shoot_sound.stream = shoot_sound_stream
			shoot_sound.play()
			
		cooldown.wait_time = fire_rate
		cooldown.start()

func can_see_player() -> bool:
	if player == null:
		return false
	var target_chest = player.global_position + Vector3(0, 1.0, 0)
	raycast.target_position = raycast.to_local(target_chest)
	raycast.force_raycast_update()
	return raycast.is_colliding() and raycast.get_collider() == player

func take_damage(amount: float) -> void:
	if is_dead:
		return
		
	health -= amount
	
	if current_state == State.PATROL:
		var p = get_tree().get_first_node_in_group("player")
		if p:
			player = p
			set_state(State.FOLLOW)
			
	if health <= 0.0:
		die()
	else:
		is_in_pain = true
		if anim_player and anim_player.has_animation(ANIM_NAME):
			anim_player.stop()
			anim_player.play_section(ANIM_NAME, PAIN_START, PAIN_END)
		await get_tree().create_timer(0.4).timeout
		is_in_pain = false

func die() -> void:
	is_dead = true
	is_in_pain = false
	if anim_player and anim_player.has_animation(ANIM_NAME):
		anim_player.stop()
		anim_player.play_section(ANIM_NAME, DEATH_START, DEATH_END)
		anim_player.seek(DEATH_START, true)
		await anim_player.animation_finished
	queue_free()


func _on_player_detection_body_entered(body: Node3D) -> void:
	if body.is_in_group("player") and not is_dead:
		player = body
		if current_state == State.FOLLOW and can_see_player():
			navigation_timer.stop()
			set_state(State.ENGAGE)

func _on_player_detection_body_exited(body: Node3D) -> void:
	if player and body == player and not is_dead:
		if current_state == State.ENGAGE:
			set_state(State.FOLLOW)
		elif current_state == State.PATROL:
			player = null

func _on_patrol_timer_timeout() -> void:
	var random_x = randf_range(-patrol_radius, patrol_radius)
	var random_z = randf_range(-patrol_radius, patrol_radius)
	patrol_location = origin + Vector3(random_x, 0.0, random_z)
	navigation_agent.target_position = patrol_location
	patrol_location_reached = false

func _on_navigation_timer_timeout() -> void:
	if current_state == State.FOLLOW and not is_dead:
		if not player_detection.overlaps_body(player):
			player = null
		set_state(State.PATROL)
