extends CharacterBody2D

const VELOCIDAD = 490.0
const FUERZA_SALTO = -450.0
const MARGEN_X := 18.0
const ALCANCE_SALTO_X := 95.0
const ALTURA_SALTO_MIN := 40.0
const CENTRO_CANCHA_X := 360.0
const IMPULSO_CPU_X: float = 340.0
const IMPULSO_CPU_Y: float = -520.0

var sprite: AnimatedSprite2D

var mirando := -1.0  
var controles_activos := true
var pelota: RigidBody2D

func _ready() -> void:
	iniciar_cpu()

func iniciar_cpu() -> void:
	sprite = get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if sprite == null:
		sprite = find_child("*", true, false) as AnimatedSprite2D
	pelota = get_tree().get_first_node_in_group("pelota") as RigidBody2D

func _physics_process(delta: float) -> void:
	if sprite == null:
		sprite = get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if pelota == null:
		pelota = get_tree().get_first_node_in_group("pelota") as RigidBody2D


	if not is_on_floor():
		velocity += get_gravity() * delta

	var direccion := 0.0
	var quiere_saltar := false

	if controles_activos and pelota != null:
		var objetivo_x := pelota.global_position.x if pelota.global_position.x >= CENTRO_CANCHA_X - 40.0 else CENTRO_CANCHA_X + 180.0
		var diff_x := objetivo_x - global_position.x
		if absf(diff_x) > MARGEN_X:
			direccion = clampf(diff_x / 40.0, -1.0, 1.0)

		var cerca_x := absf(pelota.global_position.x - global_position.x) <= ALCANCE_SALTO_X
		var arriba := pelota.global_position.y < global_position.y - ALTURA_SALTO_MIN
		var cayendo := pelota.linear_velocity.y > -120.0
		quiere_saltar = cerca_x and arriba and cayendo


	if quiere_saltar and is_on_floor() and controles_activos:
		velocity.y = FUERZA_SALTO


	if direccion != 0:
		velocity.x = direccion * VELOCIDAD
		if sprite != null:
			sprite.flip_h = direccion > 0
		mirando = signf(direccion)

		if sprite != null:
			if is_on_floor():
				if not sprite.is_playing():
					sprite.play("caminatablanco")
			else:
				sprite.stop()
				sprite.frame = 0
	else:
		velocity.x = move_toward(velocity.x, 0, VELOCIDAD)
		if sprite != null:
			sprite.stop()
			sprite.frame = 0

	move_and_slide()
