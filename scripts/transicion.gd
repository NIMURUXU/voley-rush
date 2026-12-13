extends CanvasLayer

@export var duracion_fundido: float = 0.4
@export var color_fundido: Color = Color.BLACK

var _telon: ColorRect
var _cambiando := false
var _tween_actual: Tween

func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS

	_telon = ColorRect.new()
	_telon.name = "TelonTransicion"
	_telon.color = color_fundido
	_telon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_telon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_telon.modulate.a = 0.0
	add_child(_telon)

func cambiar_escena(destino: Variant) -> void:
	if _cambiando or destino == null:
		return

	if destino is String:
		if destino.is_empty() or not ResourceLoader.exists(destino):
			push_error("Transicion: la ruta de escena no existe -> " + str(destino))
			return
	elif not (destino is PackedScene):
		push_error("Transicion: destino no válido -> " + str(destino))
		return

	_cambiando = true
	_telon.mouse_filter = Control.MOUSE_FILTER_STOP

	await _animar_alfa(1.0)

	var error := OK
	if destino is PackedScene:
		error = get_tree().change_scene_to_packed(destino)
	else:
		error = get_tree().change_scene_to_file(destino)

	if error != OK:
		push_error("Transicion: error del programador, sorry :p (código %d)" % error)
		await _animar_alfa(0.0)
		_telon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_cambiando = false
		return

	await get_tree().process_frame
	await get_tree().process_frame

	await _animar_alfa(0.0)
	_telon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cambiando = false

func _animar_alfa(objetivo: float) -> void:
	if _tween_actual != null and _tween_actual.is_valid():
		_tween_actual.kill()

	_telon.color = color_fundido
	_tween_actual = create_tween()
	_tween_actual.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_tween_actual.tween_property(_telon, "modulate:a", objetivo, duracion_fundido) \
		.set_trans(Tween.TRANS_SINE) \
		.set_ease(Tween.EASE_OUT if objetivo < 0.5 else Tween.EASE_IN)
	await _tween_actual.finished
