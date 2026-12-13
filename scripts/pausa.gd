extends Control

signal menu_pausa_abierto
signal reanudar_solicitado

@export var ruta_menu: String = "res://pantallas/menu.tscn"

@onready var fondo_oscuro: CanvasItem = get_node_or_null("FondoOscuro")
@onready var panel_libre: Control = get_node_or_null("FondoOscuro/PanelLibre")
@onready var boton_pause_contenedor: CanvasItem = get_node_or_null("BotonPause")
@onready var boton_pause: BaseButton = _buscar_boton_en(get_node_or_null("BotonPause"))

# Botones dentro de PanelLibre (ajusta los nombres si usas otros)
@onready var btn_reanudar: BaseButton = _buscar_boton_por_nombres(
	get_node_or_null("FondoOscuro/PanelLibre"),
	["btnreanudar", "reanudar", "continuar"]
)
@onready var btn_reiniciar: BaseButton = _buscar_boton_por_nombres(
	get_node_or_null("FondoOscuro/PanelLibre"),
	["btnreiniciar", "reiniciar", "revancha"]
)
@onready var btn_salir_menu: BaseButton = _buscar_boton_por_nombres(
	get_node_or_null("FondoOscuro/PanelLibre"),
	["btnmenu", "btnsalir", "salir", "menu"]
)

var _tween_despliegue: Tween
var _pausado_por_este_nodo: bool = false

func _ready() -> void:
	get_tree().paused = false
	_pausado_por_este_nodo = false


	if fondo_oscuro != null:
		fondo_oscuro.visible = false
	if panel_libre != null:
		panel_libre.visible = false
	if boton_pause_contenedor != null:
		boton_pause_contenedor.visible = true

	if boton_pause != null:
		boton_pause.visible = true
		boton_pause.disabled = false
		boton_pause.process_mode = Node.PROCESS_MODE_INHERIT
		_reconectar_exclusivo(boton_pause, _on_boton_pause_pressed)

	if btn_reanudar != null:
		_reconectar_exclusivo(btn_reanudar, _on_reanudar_pressed)
	if btn_reiniciar != null:
		_reconectar_exclusivo(btn_reiniciar, _on_reiniciar_pressed)
	if btn_salir_menu != null:
		_reconectar_exclusivo(btn_salir_menu, _on_salir_menu_pressed)

func _on_boton_pause_pressed() -> void:

	if get_tree().paused or _pausado_por_este_nodo:
		return

	_pausado_por_este_nodo = true
	get_tree().paused = true
	abrir()
	menu_pausa_abierto.emit()

func abrir() -> void:
	if boton_pause_contenedor != null:
		boton_pause_contenedor.visible = true
	if boton_pause != null:
		boton_pause.visible = true
		boton_pause.disabled = true

	if fondo_oscuro != null:
		fondo_oscuro.visible = true
		fondo_oscuro.modulate.a = 0.0

	if panel_libre != null:
		panel_libre.visible = true
		panel_libre.modulate.a = 0.0
		panel_libre.scale = Vector2(0.94, 0.94)

	await get_tree().process_frame
	if not get_tree().paused or not _pausado_por_este_nodo:
		return

	if panel_libre != null:
		panel_libre.pivot_offset = panel_libre.size * 0.5

	if _tween_despliegue != null and _tween_despliegue.is_valid():
		_tween_despliegue.kill()

	_tween_despliegue = create_tween().set_parallel(true)
	if fondo_oscuro != null:
		_tween_despliegue.tween_property(fondo_oscuro, "modulate:a", 1.0, 0.2)
	if panel_libre != null:
		_tween_despliegue.tween_property(panel_libre, "modulate:a", 1.0, 0.2)
		_tween_despliegue.tween_property(panel_libre, "scale", Vector2.ONE, 0.22) \
			.set_trans(Tween.TRANS_SINE) \
			.set_ease(Tween.EASE_OUT)

	if btn_reanudar != null:
		btn_reanudar.grab_focus()

func cerrar() -> void:
	if _tween_despliegue != null and _tween_despliegue.is_valid():
		_tween_despliegue.kill()
	if panel_libre != null:
		panel_libre.visible = false
	if fondo_oscuro != null:
		fondo_oscuro.visible = false
	if boton_pause != null:
		boton_pause.disabled = false

func _on_reanudar_pressed() -> void:
	_pausado_por_este_nodo = false
	get_tree().paused = false
	cerrar()
	reanudar_solicitado.emit()

func _on_reiniciar_pressed() -> void:
	_pausado_por_este_nodo = false
	get_tree().paused = false
	cerrar()
	get_tree().reload_current_scene()

func _on_salir_menu_pressed() -> void:

	_pausado_por_este_nodo = false
	get_tree().paused = false
	cerrar()
	if ruta_menu != "":
		if Engine.has_singleton("Transicion") or has_node("/root/Transicion"):
			Transicion.cambiar_escena(load(ruta_menu))
		else:
			get_tree().change_scene_to_file(ruta_menu)

func _reconectar_exclusivo(boton: BaseButton, objetivo: Callable) -> void:
	for conn in boton.pressed.get_connections():
		boton.pressed.disconnect(conn.callable)
	boton.pressed.connect(objetivo)

func _buscar_boton_en(nodo: Node) -> BaseButton:
	if nodo == null:
		return null
	if nodo is BaseButton:
		return nodo
	for hijo in nodo.get_children():
		var encontrado := _buscar_boton_en(hijo)
		if encontrado != null:
			return encontrado
	return null

func _buscar_boton_por_nombres(raiz: Node, pistas: Array[String]) -> BaseButton:
	if raiz == null:
		return null
	for hijo in raiz.get_children():
		if hijo is BaseButton:
			var nombre_bajo := hijo.name.to_lower()
			for pista in pistas:
				if pista in nombre_bajo:
					return hijo
		var encontrado := _buscar_boton_por_nombres(hijo, pistas)
		if encontrado != null:
			return encontrado
	return null
