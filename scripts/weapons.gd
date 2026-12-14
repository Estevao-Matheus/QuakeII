extends Node3D

@export var available_weapons: Array[WeaponData] = []

@onready var raycast: RayCast3D = $"../RayCast3D"
@onready var audio_player: AudioStreamPlayer3D = $AudioStreamPlayer3D
@onready var muzzle_point: Marker3D = $MuzzlePoint
@onready var muzzle_light: OmniLight3D = $MuzzlePoint/MuzzleLight
@onready var muzzle_particles: GPUParticles3D = $MuzzlePoint/MuzzleParticles
@onready var hud: CanvasLayer = $"../../HUD"


var current_index: int = 0
var current_weapon: WeaponData
var visual_instance: Node3D
var anim_player: AnimationPlayer
var can_shoot: bool = true
var flash_timer: float = 0.0

func _ready() -> void:
	if available_weapons.size() > 0:
		equip_weapon(0)


func equip_weapon(index: int) -> void:
	current_index = index
	current_weapon = available_weapons[index]
	if hud:
		hud.update_weapon(index)
		hud.update_ammo(current_weapon.current_ammo, current_weapon.infinite_ammo)
		
	if visual_instance:
		visual_instance.queue_free()
	
	visual_instance = current_weapon.model_glb.instantiate()
	add_child(visual_instance)
	visual_instance.scale = current_weapon.model_scale
	visual_instance.rotation_degrees = current_weapon.rotation_degrees
	visual_instance.position = current_weapon.position_offset
	
	muzzle_point.position = current_weapon.muzzle_offset
	
	anim_player = visual_instance.get_node_or_null("AnimationPlayer")
	
	if anim_player and anim_player.has_animation(current_weapon.anim_name):
		anim_player.play_section(current_weapon.anim_name, current_weapon.anim_equip_start, current_weapon.anim_equip_end)
	print("ARMA CRIADA: ", visual_instance.name, " | POSICAO: ", visual_instance.global_position, " | VISIVEL: ", visual_instance.visible)

func _process(_delta: float) -> void:
	if not current_weapon:
		return
	
	if flash_timer > 0.0:
		flash_timer -= _delta
		if flash_timer <= 0.0 and muzzle_light :
			muzzle_light.visible = false
			
		
	if anim_player and not anim_player.is_playing() and anim_player.has_animation(current_weapon.anim_name):
		anim_player.play_section(current_weapon.anim_name, current_weapon.anim_idle_start, current_weapon.anim_idle_end)
	if Input.is_key_pressed(KEY_1) and current_index != 0 and available_weapons.size() > 0:
		equip_weapon(0)
	elif Input.is_key_pressed(KEY_2) and current_index != 1 and available_weapons.size() > 1:
		equip_weapon(1)
		
	if not can_shoot:
		return
		
	var is_firing = Input.is_action_pressed("fire") if current_weapon.is_automatic else Input.is_action_just_pressed("fire")
	
	if is_firing:
		shoot()

func shoot() -> void:
	if not current_weapon.infinite_ammo:
		if current_weapon.current_ammo <= 0:
			return
		current_weapon.current_ammo -= 1
		if hud:
			hud.update_ammo(current_weapon.current_ammo, false)
	can_shoot = false
	if anim_player and anim_player.has_animation(current_weapon.anim_name):
		anim_player.play_section(current_weapon.anim_name, current_weapon.anim_fire_start, current_weapon.anim_fire_end)
	
	if current_weapon.fire_sound and audio_player:
		audio_player.stream = current_weapon.fire_sound
		audio_player.play()
	
	
	if current_weapon.projectile_scene != null:
		var projectile = current_weapon.projectile_scene.instantiate()
		projectile.damage = current_weapon.damage
		get_tree().current_scene.add_child(projectile)
		projectile.global_transform = muzzle_point.global_transform
		
		if raycast and raycast.is_colliding():
			projectile.look_at(raycast.get_collision_point())
	else:
		trigger_muzzle_flash()
		if raycast and raycast.is_colliding():
			var target = raycast.get_collider()
			if target.has_method("take_damage"):
				target.take_damage(current_weapon.damage)
				
	await get_tree().create_timer(current_weapon.fire_rate).timeout
	can_shoot = true

func trigger_muzzle_flash() -> void:
	if muzzle_light :
		muzzle_light.visible = true
		flash_timer = 0.05
	if muzzle_particles:
		muzzle_particles.restart()

func add_weapon(new_weapon: WeaponData) -> void:
	if not available_weapons.has(new_weapon):
		available_weapons.append(new_weapon)
		equip_weapon(available_weapons.size() - 1)
	else:
		new_weapon.current_ammo = min(new_weapon.current_ammo + 100, new_weapon.max_ammo)
		if current_weapon == new_weapon and hud:
			hud.update_ammo(current_weapon.current_ammo, current_weapon.infinite_ammo)
