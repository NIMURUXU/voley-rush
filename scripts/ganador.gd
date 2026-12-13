extends Node2D

@export_file("*.tscn") var ruta_cancha: String = "res://pantallas/juego.tscn"
@export_file("*.tscn") var ruta_menu: String = "res://pantallas/menu.tscn"

@onready var btn_si: BaseButton = get_node_or_null("BtnSi")
@onready var btn_no: BaseButton = get_node_or_null("BtnNo")

func _ready() -> void:
	get_tree().paused = false
	if btn_si != null:
		btn_si.pressed.connect(_jugar_otra_vez)
		btn_si.grab_focus()
	if btn_no != null:
		btn_no.pressed.connect(_ir_al_menu)

func _jugar_otra_vez() -> void:
	if ruta_cancha.is_empty():
		return
	if has_node("/root/Transicion") and Transicion.has_method("cambiar_escena"):
		Transicion.cambiar_escena(ruta_cancha)
	else:
		get_tree().change_scene_to_file(ruta_cancha)

func _ir_al_menu() -> void:
	if ruta_menu.is_empty():
		return
	if has_node("/root/Transicion") and Transicion.has_method("cambiar_escena"):
		Transicion.cambiar_escena(ruta_menu)
	else:
		get_tree().change_scene_to_file(ruta_menu)
