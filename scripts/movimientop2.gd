extends CharacterBody2D

const VELOCIDAD = 400.0
const FUERZA_SALTO = -450.0
const SCRIPT_CPU: Script = preload("res://scripts/cpu_2p.gd")

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var mirando := -1.0   # 1 = derecha, -1 = izquierda
var controles_activos := true

func _ready() -> void:
	if Partida.modo == Partida.Modo.UNO_VS_CPU:
		set_script(SCRIPT_CPU)
		if has_method("iniciar_cpu"):
			call("iniciar_cpu")
		return

func _physics_process(delta: float) -> void:

	if not is_on_floor():
		velocity += get_gravity() * delta


	if Input.is_action_just_pressed("KEY_UP") and is_on_floor() and controles_activos:
		velocity.y = FUERZA_SALTO


	var direccion := Input.get_axis("KEY_IZQ", "KEY_DER") if controles_activos else 0.0

	if direccion != 0:
		velocity.x = direccion * VELOCIDAD
		sprite.flip_h = direccion > 0
		mirando = signf(direccion)

		if is_on_floor():
			if sprite.animation != "caminatablanco" or not sprite.is_playing():
				sprite.play("caminatablanco")
		else:
			if sprite.animation != "saltob" or not sprite.is_playing():
				sprite.play("saltob")
	else:
		velocity.x = move_toward(velocity.x, 0, VELOCIDAD)
		if is_on_floor():
			sprite.animation = "caminatablanco"
			sprite.stop()
			sprite.frame = 0
		elif sprite.animation != "saltob" or not sprite.is_playing():
			sprite.play("saltob")

	move_and_slide()
