extends Node2D

@export var puntos_para_ganar: int = 3
@export var pausa_entre_puntos: float = 1.5
@export var sprites_numeros: Array[Texture2D] = []

@export_group("Pantallas de Victoria")
@export_file("*.tscn") var escena_victoria_p1: String = ""
@export_file("*.tscn") var escena_victoria_p2: String = ""
@export var tiempo_antes_de_victoria: float = 2.0

@onready var zona_izq: Area2D = $ZonaIzq
@onready var zona_der: Area2D = $ZonaDer
@onready var saque_izq: Marker2D = $SaqueIzq
@onready var saque_der: Marker2D = $SaqueDer
@onready var visual_puntos_izq: AnimatedSprite2D = $Interfaz/PuntosIzq
@onready var visual_puntos_der: AnimatedSprite2D = $Interfaz/PuntosDer
@onready var etiqueta_mensaje: Sprite2D = $Interfaz/Punto
@onready var sprite_punto: CanvasItem = get_node_or_null("Interfaz/SpritePunto")

var pelota: RigidBody2D
var jugador1: CharacterBody2D
var jugador2: CharacterBody2D

var puntos_izq: int = 0
var puntos_der: int = 0
var en_pausa: bool = false
var pos_inicial_j1: Vector2
var pos_inicial_j2: Vector2

func _ready() -> void:
	pelota = get_tree().get_first_node_in_group("pelota") as RigidBody2D
	jugador1 = get_tree().get_first_node_in_group("jugador1") as CharacterBody2D
	jugador2 = get_tree().get_first_node_in_group("jugador2") as CharacterBody2D

	if pelota == null or jugador1 == null or jugador2 == null:
		push_error("Marcador: faltan nodos en los grupos 'pelota', 'jugador1' o 'jugador2'")
		return

	pos_inicial_j1 = jugador1.global_position
	pos_inicial_j2 = jugador2.global_position

	zona_izq.body_entered.connect(_on_zona_tocada.bind("der"))
	zona_der.body_entered.connect(_on_zona_tocada.bind("izq"))

	if etiqueta_mensaje != null:
		etiqueta_mensaje.visible = false
	if sprite_punto != null:
		sprite_punto.visible = false
	_actualizar_marcador()

func _on_zona_tocada(body: Node2D, ganador: String) -> void:
	if en_pausa or body != pelota:
		return
	en_pausa = true
	_bloquear_jugadores(true)

	if ganador == "izq":
		puntos_izq += 1
	else:
		puntos_der += 1
	_actualizar_marcador()

	if puntos_izq >= puntos_para_ganar or puntos_der >= puntos_para_ganar:
		await _terminar_partido(ganador)
	else:
		if etiqueta_mensaje != null:
			etiqueta_mensaje.visible = true
		if sprite_punto != null:
			if sprite_punto is AnimatedSprite2D:
				(sprite_punto as AnimatedSprite2D).play()
			sprite_punto.visible = true
		await _reiniciar_jugada(ganador)

func _reiniciar_jugada(saca: String) -> void:
	await get_tree().create_timer(pausa_entre_puntos).timeout
	if etiqueta_mensaje != null:
		etiqueta_mensaje.visible = false
	if sprite_punto != null:
		sprite_punto.visible = false
		if sprite_punto is AnimatedSprite2D:
			(sprite_punto as AnimatedSprite2D).stop()

	var destino := (saque_izq if saca == "izq" else saque_der).global_position

	pelota.call("teletransportar", destino)
	await get_tree().physics_frame
	await get_tree().physics_frame

	pelota.freeze = true

	jugador1.global_position = pos_inicial_j1
	jugador1.velocity = Vector2.ZERO
	jugador2.global_position = pos_inicial_j2
	jugador2.velocity = Vector2.ZERO

	await get_tree().create_timer(0.6).timeout
	pelota.freeze = false
	pelota.sleeping = false
	_bloquear_jugadores(false)
	en_pausa = false

func _terminar_partido(ganador: String) -> void:
	var es_p1 := ganador == "izq"
	var nombre := "Jugador 1" if es_p1 else "Jugador 2"
	if etiqueta_mensaje != null:
		etiqueta_mensaje.visible = true

	await get_tree().create_timer(tiempo_antes_de_victoria).timeout

	var destino_victoria := escena_victoria_p1 if es_p1 else escena_victoria_p2
	if destino_victoria.is_empty():
		push_warning("Marcador: falta asignar la escena de victoria para '%s'." % nombre)
		return

	if has_node("/root/Transicion") and Transicion.has_method("cambiar_escena"):
		Transicion.cambiar_escena(destino_victoria)
	else:
		get_tree().change_scene_to_file(destino_victoria)

func _bloquear_jugadores(bloquear: bool) -> void:
	jugador1.set("controles_activos", not bloquear)
	jugador2.set("controles_activos", not bloquear)

func _actualizar_marcador() -> void:
	_aplicar_sprite_numero(visual_puntos_izq, puntos_izq)
	_aplicar_sprite_numero(visual_puntos_der, puntos_der)

func _aplicar_sprite_numero(nodo: AnimatedSprite2D, valor: int) -> void:
	if nodo == null:
		return
	var idx := clampi(valor, 0, 5)
	if nodo.sprite_frames != null and nodo.sprite_frames.has_animation(nodo.animation):
		var total := nodo.sprite_frames.get_frame_count(nodo.animation)
		if total > 0:
			nodo.stop()
			nodo.frame = clampi(idx, 0, total - 1)
