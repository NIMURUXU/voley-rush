extends Node2D

signal sorteo_terminado(quien_saca: String, posicion_saque: Vector2)

@export var duracion_sorteo: float = 1.8
@export var intervalo_cambio: float = 0.09
@export var tiempo_resultado: float = 0.7
@export var tiempo_sprite_final: float = 0.35


@export var offset_saque_izq: Vector2 = Vector2(259, 300)
@export var offset_saque_der: Vector2 = Vector2(1006, 300)

@export_group("Animacion / Sprites")
@export var usar_frames_en_animacion: bool = true
@export var animacion_frames: String = "default"
@export var frame_p1: int = 0
@export var frame_p2: int = 1
@export var anim_p1: String = "p1"
@export var anim_p2: String = "p2"

@onready var sprite_final: CanvasItem = get_node_or_null("SpriteFinal")
@onready var sprite_saca: CanvasItem = get_node_or_null("Saca")
@onready var anim_sprite: AnimatedSprite2D = _buscar_animated_sprite()
@onready var sprite_p1: CanvasItem = get_node_or_null("SpriteP1")
@onready var sprite_p2: CanvasItem = get_node_or_null("SpriteP2")

var saqueizq: Marker2D
var saqueder: Marker2D
var ultima_posicion_saque: Vector2 = Vector2.ZERO
var _en_curso: bool = false

func _ready() -> void:
	_asegurar_markers()
	visible = false
	_ocultar_todo_menos_final()

func _asegurar_markers() -> void:
	saqueizq = find_child("saqueizq", true, false) as Marker2D
	if saqueizq == null:
		saqueizq = Marker2D.new()
		saqueizq.name = "saqueizq"
		add_child(saqueizq)
	saqueizq.position = offset_saque_izq

	saqueder = find_child("saqueder", true, false) as Marker2D
	if saqueder == null:
		saqueder = Marker2D.new()
		saqueder.name = "saqueder"
		add_child(saqueder)
	saqueder.position = offset_saque_der

func obtener_marker_saque(quien_saca: String) -> Marker2D:
	_asegurar_markers()
	return saqueizq if quien_saca == "p1" else saqueder

func obtener_posicion_saque(quien_saca: String) -> Vector2:
	var marker := obtener_marker_saque(quien_saca)
	return marker.global_position if marker != null else global_position

func _buscar_animated_sprite() -> AnimatedSprite2D:
	var directo := get_node_or_null("P1-2") as AnimatedSprite2D
	if directo != null:
		return directo
	directo = get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if directo != null:
		return directo
	return find_child("*", true, false) as AnimatedSprite2D

func ejecutar_sorteo() -> String:
	if _en_curso:
		return "p1"
	_en_curso = true
	_asegurar_markers()
	_ocultar_todo_menos_final()
	visible = true

	if sprite_saca != null:
		sprite_saca.visible = true

	var toca_p1: bool = randf() < 0.5
	var resultado: String = "p1" if toca_p1 else "p2"

	var tiempo: float = 0.0
	var mostrar_p1: bool = true
	while tiempo < duracion_sorteo:
		_aplicar_visual(mostrar_p1)
		mostrar_p1 = not mostrar_p1
		await get_tree().create_timer(intervalo_cambio).timeout
		tiempo += intervalo_cambio

	_aplicar_visual(toca_p1)
	ultima_posicion_saque = obtener_posicion_saque(resultado)

	if tiempo_resultado > 0.0:
		await get_tree().create_timer(tiempo_resultado).timeout


	_ocultar_todo_menos_final()
	if sprite_final != null:
		sprite_final.visible = true
		if tiempo_sprite_final > 0.0:
			await get_tree().create_timer(tiempo_sprite_final).timeout
		sprite_final.visible = false

	visible = false
	_en_curso = false
	sorteo_terminado.emit(resultado, ultima_posicion_saque)
	return resultado

func _aplicar_visual(es_p1: bool) -> void:
	if sprite_saca != null:
		sprite_saca.visible = true
	if sprite_p1 != null:
		sprite_p1.visible = es_p1
	if sprite_p2 != null:
		sprite_p2.visible = not es_p1

	if anim_sprite == null or anim_sprite.sprite_frames == null:
		return

	anim_sprite.visible = true
	if usar_frames_en_animacion:
		if anim_sprite.sprite_frames.has_animation(animacion_frames):
			anim_sprite.animation = animacion_frames
			anim_sprite.stop()
			var total_frames := anim_sprite.sprite_frames.get_frame_count(animacion_frames)
			var indice := frame_p1 if es_p1 else frame_p2
			if total_frames > 0:
				anim_sprite.frame = clampi(indice, 0, total_frames - 1)
	else:
		var nombre: String = anim_p1 if es_p1 else anim_p2
		if anim_sprite.sprite_frames.has_animation(nombre):
			anim_sprite.play(nombre)

func _ocultar_todo_menos_final() -> void:
	if sprite_saca != null:
		sprite_saca.visible = false
	if anim_sprite != null:
		anim_sprite.stop()
		anim_sprite.visible = false
	if sprite_p1 != null:
		sprite_p1.visible = false
	if sprite_p2 != null:
		sprite_p2.visible = false
	if sprite_final != null:
		sprite_final.visible = false
