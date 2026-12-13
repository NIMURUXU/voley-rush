extends Area2D

@export var fuerza_horizontal: float = 630.0
@export var fuerza_vertical: float = 1100.0
@export var herencia_velocidad: float = 0.4
@export var cooldown_golpe: float = 0.15

@onready var jugador = get_parent()  

var _cooldown := 0.0

func _ready() -> void:
	var pelota := get_tree().get_first_node_in_group("pelota") as PhysicsBody2D
	if pelota:
		jugador.add_collision_exception_with(pelota)
	else:
		push_warning("w vincula el nodo pelota")

func _physics_process(delta: float) -> void:
	_cooldown = max(_cooldown - delta, 0.0)
	if _cooldown > 0.0:
		return

	for cuerpo in get_overlapping_bodies():
		var pelota := cuerpo as RigidBody2D
		if pelota == null:
			continue

		var velocidad := Vector2(jugador.mirando * fuerza_horizontal, -fuerza_vertical)
		velocidad += jugador.velocity * herencia_velocidad

		pelota.sleeping = false
		pelota.linear_velocity = velocidad

		_cooldown = cooldown_golpe
		return
