extends Node3D
class_name Weapon

@export var fire_rate: float = 0.15
var next_fire: float = 0.0
@export var audio_player: AudioStreamPlayer3D
@export var shoot_sound: AudioStream
@export var reload_sound: AudioStream
var bullets_count: int = 30
var ammunition_count: int = 120
var reload_delay: float = 1.0
var is_reloading: bool = false

var initial_bullets_count: int = 0
var initial_ammunition: int = 0

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("reload") and can_reload():
		_reload()

func can_reload () -> bool:
	return ammunition_count > 0 and bullets_count < initial_bullets_count

func _reload() -> void:
	is_reloading = true
	audio_player.stream = reload_sound
	audio_player.play()
	await get_tree().create_timer(reload_delay).timeout
	if ammunition_count >= bullets_count:
		ammunition_count -= initial_bullets_count - bullets_count
		bullets_count = initial_bullets_count
	else:
		bullets_count = ammunition_count
		ammunition_count = 0
	is_reloading = false
	
func _ready() -> void:
	initial_bullets_count = bullets_count
	initial_ammunition = ammunition_count

func _process(delta: float) -> void:
	next_fire += delta
	if Input.is_action_pressed("fire") and next_fire >= fire_rate and not is_reloading:
		next_fire = 0.0
		_fire()
				
func _fire() -> void:
	print("teste", bullets_count)
	if bullets_count > 0 :
		bullets_count -= 1
		audio_player.stream = shoot_sound
		audio_player.play()
