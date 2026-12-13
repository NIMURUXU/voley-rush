extends CharacterBody2D

const VELOCIDAD := 420.0
const FUERZA_SALTO := -450.0
const ESCALA_CAMINATA := Vector2(1.0, 1.0)
const ESCALA_SALTO := Vector2(0.8, 0.8)

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var mirando := -1.0 
var controles_activos := true

func _physics_process(delta: float) -> void:

	if not is_on_floor():
		velocity += get_gravity() * delta

	# 2. Saltar
	if Input.is_action_just_pressed("KEY_W") and is_on_floor() and controles_activos:
		velocity.y = FUERZA_SALTO


	var direccion := Input.get_axis("KEY_A", "KEY_D") if controles_activos else 0.0

	if direccion != 0.0:
		velocity.x = direccion * VELOCIDAD
		sprite.flip_h = direccion > 0.0
		mirando = signf(direccion)

		if is_on_floor():
			if sprite.animation != "caminatanegro" or not sprite.is_playing():
				sprite.play("caminatanegro")
		else:
			if sprite.animation != "salton" or not sprite.is_playing():
				sprite.play("salton")
	else:
		velocity.x = move_toward(velocity.x, 0.0, VELOCIDAD)
		if is_on_floor():
			sprite.stop()
			sprite.animation = "caminatanegro"
			sprite.frame = 0
		elif sprite.animation != "salton" or not sprite.is_playing():
			sprite.play("salton")

	if not is_on_floor() and velocity.y > 0.0 and sprite.animation == "salton":
		sprite.scale = ESCALA_CAMINATA
	elif not is_on_floor():
		sprite.scale = ESCALA_SALTO
	else:
		sprite.scale = ESCALA_CAMINATA

	move_and_slide()


	if is_on_floor():
		sprite.scale = ESCALA_CAMINATA
