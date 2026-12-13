extends Node2D

@export_file("*.tscn") var ruta_cancha: String = "res://pantallas/juego.tscn"
@export_file("*.tscn") var ruta_menu: String = "res://pantallas/menu.tscn"

@onready var btn_si: BaseButton = get_node_or_null("BtnSi")
@onready var btn_no: BaseButton = get_node_or_null("BtnNo")

func _ready() -> void:
	get_tree().paused = false
	if btn_si != null:
		btn_si.pressed.connect(_on_si_pressed)
		btn_si.grab_focus()
	if btn_no != null:
		btn_no.pressed.connect(_on_no_pressed)

func _on_si_pressed() -> void:
	if ruta_cancha.is_empty():
		return
	_cambiar_escena(ruta_cancha)

func _on_no_pressed() -> void:
	if ruta_menu.is_empty():
		return 
	_cambiar_escena(ruta_menu)

func _cambiar_escena(ruta: String) -> void:
	if has_node("/root/Transicion") and Transicion.has_method("cambiar_escena"):
		Transicion.cambiar_escena(ruta)
	else:
		get_tree().change_scene_to_file(ruta)
