extends Control

@export var escena_juego: PackedScene
@export_file("*.tscn") var ruta_creditos: String = "res://pantallas/creditos.tscn"
@export var velocidades_nubes: Array[float] = [10.0, 16.0, 22.0, 12.0, 19.0, 8.0]

@onready var titulo: TextureRect = $Titulo
@onready var contenedor_jugar: Control = $BotonJugar
@onready var contenedor_creditos: Control = $BotonCreditos
@onready var boton_jugar: BaseButton = $BotonJugar/Button
@onready var boton_creditos: BaseButton = $BotonCreditos/Button
@onready var contenedor_nubes: Node = get_node_or_null("Nubes")

# Selector de modo
@onready var oscurecer: ColorRect = $Oscurecer
@onready var selector: Control = $SelectorModo
@onready var opciones: Control = $SelectorModo/Opciones
@onready var boton_1v1: BaseButton = $SelectorModo/Opciones/Boton1v1
@onready var boton_cpu: BaseButton = $SelectorModo/Opciones/Boton1vCPU
@onready var boton_volver: BaseButton = $SelectorModo/Opciones/BotonVolver

const CODIGO_BRILLO := """
shader_type canvas_item;

uniform float progreso = -0.4;
uniform float ancho = 0.12;
uniform float intensidad = 0.7;

void fragment() {
	float d = (UV.x + UV.y * 0.35) - progreso;
	float brillo = smoothstep(ancho, 0.0, abs(d));
	COLOR.rgb += vec3(brillo * intensidad) * COLOR.a;
}
"""

var nubes: Array[CanvasItem] = []
var _tweens := {}
var _selector_abierto := false
var _tween_selector: Tween

func _ready() -> void:
	_cargar_nubes()

	if oscurecer != null:
		oscurecer.visible = false
	if selector != null:
		selector.visible = false

	if boton_jugar != null:
		boton_jugar.pressed.connect(_on_jugar_pressed)
		boton_jugar.grab_focus()
		_preparar_brillo(boton_jugar)

	if boton_creditos != null:
		boton_creditos.pressed.connect(_on_creditos_pressed)
		_preparar_brillo(boton_creditos)

	if boton_1v1 != null:
		boton_1v1.pressed.connect(_elegir_modo.bind(Partida.Modo.UNO_VS_UNO))
		_preparar_brillo(boton_1v1)
	if boton_cpu != null:
		boton_cpu.pressed.connect(_elegir_modo.bind(Partida.Modo.UNO_VS_CPU))
		_preparar_brillo(boton_cpu)
	if boton_volver != null:
		boton_volver.pressed.connect(_cerrar_selector)
		_preparar_brillo(boton_volver)

	if titulo != null:
		_preparar_brillo(titulo, false)
		_brillar_periodico(titulo, 3.0)

	var elementos_entrada: Array = []
	for nodo in [titulo, contenedor_jugar, contenedor_creditos]:
		if nodo != null:
			elementos_entrada.append(nodo)

	if not elementos_entrada.is_empty():
		_entrada(elementos_entrada)

func _cargar_nubes() -> void:
	nubes.clear()
	for nombre_capa in ["NubesAtras", "NubesAdelante"]:
		var capa := get_node_or_null(nombre_capa)
		if capa == null:
			continue
		for hijo in capa.get_children():
			if hijo is TextureRect or hijo is Node2D:
				nubes.append(hijo)

	if contenedor_nubes != null:
		for hijo in contenedor_nubes.get_children():
			if hijo is TextureRect or hijo is Node2D:
				nubes.append(hijo)

func _process(delta: float) -> void:
	if nubes.is_empty():
		return

	var limite_derecho := get_viewport_rect().size.x + 60.0

	for i in nubes.size():
		var nube := nubes[i]
		if nube == null or not nube.visible:
			continue

		var vel := velocidades_nubes[i] if i < velocidades_nubes.size() else 16.0
		nube.position.x += vel * delta

		var ancho := 120.0
		if nube is TextureRect:
			ancho = nube.size.x
		elif nube is Sprite2D and nube.texture != null:
			ancho = nube.texture.get_size().x * nube.scale.x

		if nube.position.x > limite_derecho:
			nube.position.x = -ancho - 60.0

func _entrada(contenedores: Array) -> void:
	for c in contenedores:
		c.modulate.a = 0.0
	await get_tree().process_frame

	for i in contenedores.size():
		var c: Control = contenedores[i]
		if not is_instance_valid(c):
			continue
		var destino := c.position.x
		c.position.x = -c.size.x - 40.0
		c.modulate.a = 1.0

		var tween := create_tween()
		tween.tween_property(c, "position:x", destino, 0.6) \
			.set_delay(0.2 * i) \
			.set_trans(Tween.TRANS_BACK) \
			.set_ease(Tween.EASE_OUT)

func _preparar_brillo(control: CanvasItem, con_interaccion := true) -> void:
	var shader := Shader.new()
	shader.code = CODIGO_BRILLO
	var mat := ShaderMaterial.new()
	mat.shader = shader
	control.material = mat

	if con_interaccion and control is BaseButton:
		control.mouse_entered.connect(_brillar.bind(control))
		control.focus_entered.connect(_brillar.bind(control))

func _brillar_periodico(control: CanvasItem, intervalo: float) -> void:
	var temporizador := Timer.new()
	temporizador.wait_time = intervalo
	temporizador.autostart = true
	add_child(temporizador)
	temporizador.timeout.connect(_brillar.bind(control))

func _brillar(control: CanvasItem) -> void:
	if not is_instance_valid(control):
		return
	if _tweens.has(control) and _tweens[control].is_valid():
		_tweens[control].kill()

	var mat := control.material as ShaderMaterial
	if mat == null:
		return

	var tween := create_tween()
	_tweens[control] = tween
	tween.tween_method(
		func(v: float) -> void:
			if is_instance_valid(mat):
				mat.set_shader_parameter("progreso", v),
		-0.4, 1.4, 0.5)

func _on_creditos_pressed() -> void:
	if _selector_abierto or ruta_creditos.is_empty():
		return
	if has_node("/root/Transicion") and Transicion.has_method("cambiar_escena"):
		Transicion.cambiar_escena(ruta_creditos)
	else:
		get_tree().change_scene_to_file(ruta_creditos)

func _on_jugar_pressed() -> void:
	_abrir_selector()

func _abrir_selector() -> void:
	if _selector_abierto:
		return
	if oscurecer == null or selector == null or opciones == null:
		return
	_selector_abierto = true
	_set_menu_activo(false)

	oscurecer.modulate.a = 0.0
	opciones.modulate.a = 0.0
	oscurecer.visible = true
	selector.visible = true
	await get_tree().process_frame
	if not _selector_abierto:
		return

	opciones.pivot_offset = opciones.size / 2.0
	opciones.scale = Vector2(0.9, 0.9)

	if _tween_selector:
		_tween_selector.kill()
	_tween_selector = create_tween().set_parallel(true)
	_tween_selector.tween_property(oscurecer, "modulate:a", 1.0, 0.25)
	_tween_selector.tween_property(opciones, "modulate:a", 1.0, 0.25)
	_tween_selector.tween_property(opciones, "scale", Vector2.ONE, 0.3) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	if boton_1v1 != null:
		boton_1v1.grab_focus()

func _cerrar_selector() -> void:
	if not _selector_abierto:
		return
	_selector_abierto = false

	if _tween_selector:
		_tween_selector.kill()
	_tween_selector = create_tween().set_parallel(true)
	_tween_selector.tween_property(oscurecer, "modulate:a", 0.0, 0.2)
	_tween_selector.tween_property(opciones, "modulate:a", 0.0, 0.2)
	await _tween_selector.finished

	if _selector_abierto:
		return
	oscurecer.visible = false
	selector.visible = false
	_set_menu_activo(true)
	if boton_jugar != null:
		boton_jugar.grab_focus()

func _elegir_modo(modo: int) -> void:
	if escena_juego == null:
		return
	Partida.modo = modo
	Transicion.cambiar_escena(escena_juego)

func _unhandled_input(event: InputEvent) -> void:
	if _selector_abierto and event.is_action_pressed("ui_cancel"):
		_cerrar_selector()
		get_viewport().set_input_as_handled()

func _set_menu_activo(activo: bool) -> void:
	var foco := Control.FOCUS_ALL if activo else Control.FOCUS_NONE
	if boton_jugar != null:
		boton_jugar.focus_mode = foco
	if boton_creditos != null:
		boton_creditos.focus_mode = foco
