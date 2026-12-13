extends Node2D

@export var velocidades_nubes: Array[float] = [30.0, 48.0, 66.0, 36.0, 57.0, 24.0]
@export var margen_borde: float = 60.0

var nubes: Array[CanvasItem] = []

func _ready() -> void:
	cargar_nubes()

func cargar_nubes() -> void:
	nubes.clear()
	for hijo in get_children():
		if hijo is TextureRect or hijo is Sprite2D or hijo is Node2D:
			nubes.append(hijo)

func _process(delta: float) -> void:
	if nubes.is_empty():
		return

	var limite_derecho := get_viewport_rect().size.x + margen_borde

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
			nube.position.x = -ancho - margen_borde
