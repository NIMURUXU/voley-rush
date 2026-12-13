extends Node2D

@export var escena_menu: PackedScene
@export var duracion_fade_in: float = 0.7
@export var tiempo_pausa: float = 1.8
@export var permitir_saltar: bool = true

@onready var logo: Sprite2D = get_node_or_null("Logo")

var _saliendo := false

func _ready() -> void:
	if logo != null:
		logo.modulate.a = 0.0
	_ejecutar_intro()

func _ejecutar_intro() -> void:

	if logo != null and duracion_fade_in > 0.0:
		var tw := create_tween()
		tw.tween_property(logo, "modulate:a", 1.0, duracion_fade_in) \
			.set_trans(Tween.TRANS_SINE) \
			.set_ease(Tween.EASE_OUT)
		await tw.finished

	if _saliendo or not is_inside_tree():
		return


	if tiempo_pausa > 0.0:
		await get_tree().create_timer(tiempo_pausa).timeout

	if _saliendo or not is_inside_tree():
		return


	_ir_al_menu()

func _unhandled_input(event: InputEvent) -> void:
	if not permitir_saltar or _saliendo:
		return
	if event.is_pressed() and (event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton):
		get_viewport().set_input_as_handled()
		_ir_al_menu()

func _ir_al_menu() -> void:
	if _saliendo or not is_inside_tree():
		return
	if escena_menu == null:
		push_error("Bro, vincula las escenas.")
		return

	_saliendo = true

	if has_node("/root/Transicion") and Transicion.has_method("cambiar_escena"):
		Transicion.cambiar_escena(escena_menu)
	else:
		get_tree().change_scene_to_packed(escena_menu)
