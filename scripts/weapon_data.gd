class_name WeaponData
extends Resource

@export_group("Basic Info")
@export var weapon_name: String = "Blaster"
@export var model_glb: PackedScene
#@export var hud_icon: Texture2D
@export var pickup_model: PackedScene

@export_group("Combat")
@export var damage: float = 15.0
@export var fire_rate: float = 0.4
@export var is_automatic: bool = false
@export var projectile_scene: PackedScene
@export var fire_sound: AudioStream

@export_group("Ammo")
@export var infinite_ammo: bool = false
@export var current_ammo: int = 50
@export var max_ammo: int = 200


@export_group("Camera Transform")
@export var model_scale: Vector3 = Vector3(0.04, 0.04, 0.04)
@export var rotation_degrees: Vector3 = Vector3(0, 90, 0)
@export var position_offset: Vector3 = Vector3(0.15, -0.2, -0.35)
@export var muzzle_offset: Vector3 = Vector3(0.15, -0.15, -0.6)

@export_group("Animation")
@export var anim_name: String = "v_blastAction"
@export var anim_equip_start: float = 0.0
@export var anim_equip_end: float = 0.20
@export var anim_fire_start: float = 0.20
@export var anim_fire_end: float = 0.45
@export var anim_idle_start: float = 0.45
@export var anim_idle_end: float = 2.60
