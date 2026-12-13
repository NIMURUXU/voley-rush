extends Node2D

@export_file("*.tscn") var ruta_menu: String = "res://pantallas/menu.tscn"

@onready var btn_atras: BaseButton = _buscar_boton_atras()

func _ready() -> void:
	get_tree().paused = false
	if btn_atras != null:
		btn_atras.pressed.connect(_on_btn_atras_pressed)
		btn_atras.grab_focus()

func _on_btn_atras_pressed() -> void:
	if ruta_menu.is_empty():
		return

	if has_node("/root/Transicion") and Transicion.has_method("cambiar_escena"):
		Transicion.cambiar_escena(ruta_menu)
	else:
		get_tree().change_scene_to_file(ruta_menu)

func _buscar_boton_atras() -> BaseButton:
	var directo := get_node_or_null("BtnAtras") as BaseButton
	if directo != null:
		return directo
	return find_child("BtnAtras", true, false) as BaseButton
