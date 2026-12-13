extends RigidBody2D

func _ready() -> void:
	var material := PhysicsMaterial.new()
	material.bounce = 0.8
	material.friction = 0.3
	physics_material_override = material

var _destino: Variant = null 

func teletransportar(pos: Vector2) -> void:
	_destino = pos
	sleeping = false

func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	if _destino != null:
		state.transform = Transform2D(0.0, _destino)
		state.linear_velocity = Vector2.ZERO
		state.angular_velocity = 0.0
		_destino = null
