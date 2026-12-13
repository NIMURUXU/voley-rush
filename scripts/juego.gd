extends Node2D

@export var nombre_nodo_musica: String = "MusicaJuego"
@export var volumen_menu_db: float = -22.0
@export var volumen_pausa_db: float = -16.0
@export var duracion_atenuacion: float = 0.35
@export var ruta_menu_pausa: NodePath
@export var espera_antes_de_soltar: float = 0.6

@onready var recuadro_saque: Node2D = get_node_or_null("RecuadroSaque") as Node2D
@onready var pelota: RigidBody2D = get_tree().get_first_node_in_group("pelota") as RigidBody2D

var _musica: AudioStreamPlayer
var _volumen_original_db: float = 0.0
var _tween_volumen: Tween
var _menu_pausa: CanvasItem
var _sorteo_en_curso: bool = false

func _ready() -> void:
	randomize()
	_configurar_musica()
	_configurar_menu_pausa()
	_conectar_sorteo()
	_iniciar_partida()

func _configurar_musica() -> void:
	_musica = _obtener_reproductor_musica()
	if _musica == null:
		return

	_volumen_original_db = _musica.volume_db

	if not _musica.finished.is_connected(_on_musica_finished):
		_musica.finished.connect(_on_musica_finished)

	if _musica.stream != null and not _musica.playing:
		_musica.play()

func _configurar_menu_pausa() -> void:
	if ruta_menu_pausa == NodePath():
		return

	_menu_pausa = get_node_or_null(ruta_menu_pausa) as CanvasItem
	if _menu_pausa != null and _menu_pausa.has_signal("reanudar_solicitado"):
		if not _menu_pausa.reanudar_solicitado.is_connected(al_reanudar_juego):
			_menu_pausa.reanudar_solicitado.connect(al_reanudar_juego)

func _conectar_sorteo() -> void:
	if recuadro_saque != null and recuadro_saque.has_signal("sorteo_terminado"):
		if not recuadro_saque.sorteo_terminado.is_connected(_on_sorteo_terminado):
			recuadro_saque.sorteo_terminado.connect(_on_sorteo_terminado)

func _iniciar_partida() -> void:
	if pelota == null:
		pelota = get_tree().get_first_node_in_group("pelota") as RigidBody2D

	if pelota != null:
		pelota.visible = true
		pelota.freeze = true
		pelota.linear_velocity = Vector2.ZERO
		pelota.angular_velocity = 0.0

	if recuadro_saque != null and recuadro_saque.has_method("ejecutar_sorteo"):
		_sorteo_en_curso = true
		var quien_saca: String = await recuadro_saque.ejecutar_sorteo()
		_sorteo_en_curso = false
		print("Resultado sorteo: ", quien_saca)
	else:
		push_warning("No se encontró el nodo RecuadroSaque o no tiene ejecutar_sorteo().")
		if pelota != null:
			pelota.freeze = false
			pelota.sleeping = false

func _on_sorteo_terminado(quien_saca: String, posicion_saque: Vector2) -> void:
	if pelota == null:
		pelota = get_tree().get_first_node_in_group("pelota") as RigidBody2D
	if pelota == null:
		return

	var destino: Vector2 = posicion_saque
	if recuadro_saque != null and recuadro_saque.has_method("obtener_posicion_saque"):
		destino = recuadro_saque.call("obtener_posicion_saque", quien_saca)

	print("Saque asignado a: ", quien_saca, " -> posicion: ", destino)

	pelota.visible = true
	pelota.freeze = true
	pelota.linear_velocity = Vector2.ZERO
	pelota.angular_velocity = 0.0

	PhysicsServer2D.body_set_state(
		pelota.get_rid(),
		PhysicsServer2D.BODY_STATE_TRANSFORM,
		Transform2D(0.0, destino)
	)
	pelota.global_position = destino

	await get_tree().physics_frame
	await get_tree().physics_frame

	if espera_antes_de_soltar > 0.0:
		await get_tree().create_timer(espera_antes_de_soltar).timeout

	if pelota != null and not _sorteo_en_curso:
		pelota.freeze = false
		pelota.sleeping = false

func bajar_musica_para_pausa(db_objetivo: float = volumen_pausa_db, duracion: float = duracion_atenuacion) -> void:
	_animar_volumen_musica(db_objetivo, duracion)

func bajar_musica_para_menu(db_objetivo: float = volumen_menu_db, duracion: float = duracion_atenuacion) -> void:
	_animar_volumen_musica(db_objetivo, duracion)

func restaurar_musica(duracion: float = duracion_atenuacion) -> void:
	if _musica == null:
		return
	_animar_volumen_musica(_volumen_original_db, duracion)

func al_pausar_juego() -> void:
	get_tree().paused = true
	bajar_musica_para_pausa()
	if _menu_pausa != null:
		_menu_pausa.visible = true
		if _menu_pausa.has_method("abrir"):
			_menu_pausa.call("abrir")

func al_reanudar_juego() -> void:
	get_tree().paused = false
	restaurar_musica()
	if _menu_pausa != null:
		_menu_pausa.visible = false

func _animar_volumen_musica(db_objetivo: float, duracion: float) -> void:
	if _musica == null:
		return

	if _tween_volumen != null and _tween_volumen.is_valid():
		_tween_volumen.kill()

	_tween_volumen = create_tween()
	_tween_volumen.tween_property(_musica, "volume_db", db_objetivo, duracion) \
		.set_trans(Tween.TRANS_SINE) \
		.set_ease(Tween.EASE_OUT)

func _obtener_reproductor_musica() -> AudioStreamPlayer:
	var nodo := get_node_or_null(nombre_nodo_musica)
	if nodo is AudioStreamPlayer:
		return nodo

	for hijo in get_children():
		if hijo is AudioStreamPlayer:
			return hijo

	return null

func _on_musica_finished() -> void:
	if not is_inside_tree() or _musica == null or _musica.stream == null:
		return
	if not _musica.playing:
		_musica.play()
