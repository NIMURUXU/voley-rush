extends Node2D

@export var escena_ave: PackedScene
@export var escena_cangrejo: PackedScene

@export_group("Aves")
@export var aves_intervalo: Vector2 = Vector2(3.0, 7.0)         # segundos entre una y otra
@export var aves_altura: Vector2 = Vector2(40.0, 240.0)         # rango de Y

@export_group("Cangrejos")
@export var cangrejos_intervalo: Vector2 = Vector2(4.0, 9.0)
@export var cangrejos_altura: Vector2 = Vector2(570.0, 630.0)

func _ready() -> void:
	_crear_generador(escena_ave, aves_intervalo, aves_altura)
	_crear_generador(escena_cangrejo, cangrejos_intervalo, cangrejos_altura)

func _crear_generador(escena: PackedScene, intervalo: Vector2, altura: Vector2) -> void:
	if escena == null:
		return

	# Se usa un Timer hijo para que se detenga solo al cambiar de escena
	var temporizador := Timer.new()
	temporizador.one_shot = true
	add_child(temporizador)

	temporizador.timeout.connect(func() -> void:
		var criatura := escena.instantiate() as Node2D
		criatura.position.y = randf_range(altura.x, altura.y)
		add_child(criatura)
		temporizador.start(randf_range(intervalo.x, intervalo.y))
	)

	temporizador.start(randf_range(0.5, 1.5))   # el primero aparece enseguida
