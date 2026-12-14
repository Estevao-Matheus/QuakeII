extends CanvasLayer

@onready var health_label: Label = $Control/HealthLabel
@onready var weapon_icon: TextureRect = $Control/WeaponIcon
@onready var ammo_label: Label = $Control/AmmoLabel

const ICON_BLASTER = preload("res://assets/hud/w_blaster.png")
const ICON_MACHINEGUN = preload("res://assets/hud/w_machinegun.png")

func update_health(new_health: float) -> void:
	health_label.text = str(int(max(new_health, 0)))
	if new_health <= 30.0:
		health_label.modulate = Color(1.0, 0.2, 0.2) # Vermelho quando vida baixa
	else:
		health_label.modulate = Color(1.0, 0.85, 0.2) # Amarelo padrao Quake

func update_weapon(weapon_index: int) -> void:
	var weapon_icon = get_node_or_null("Control/WeaponIcon")
	if not weapon_icon:
		return
	if weapon_index == 0:
		weapon_icon.texture = ICON_BLASTER
	elif weapon_index == 1:
		weapon_icon.texture = ICON_MACHINEGUN

func update_ammo(ammo: int, is_infinite: bool) -> void:
	var ammo_label = get_node_or_null("Control/AmmoLabel")
	if not ammo_label:
		return
	if is_infinite:
		ammo_label.text = "INF"
	else:
		ammo_label.text = str(ammo)
