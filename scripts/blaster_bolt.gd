extends Area3D

@export var speed: float = 55.0
@export var damage: float = 15.0
var shooter: Node3D = null

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	await get_tree().create_timer(3.0).timeout
	queue_free()

func _physics_process(delta: float) -> void:
	position -= transform.basis.z * speed * delta

func _on_body_entered(body: Node3D) -> void:
	if body == shooter:
		return
		
	if body.has_method("take_damage"):
		body.take_damage(damage)
		
	queue_free()
