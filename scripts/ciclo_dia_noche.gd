extends CanvasModulate

@export var duracion_ciclo: float = 90.0
@export var color_dia: Color = Color(1.0, 1.0, 1.0, 1.0)
@export var color_atardecer: Color = Color(1.0, 0.65, 0.42, 1.0)
@export var color_noche: Color = Color(0.24, 0.32, 0.62, 1.0)
@export var color_amanecer: Color = Color(0.96, 0.76, 0.68, 1.0)

const FASE_INICIO_AMANECER: float = 0.90

var _tiempo: float = 0.0

func _ready() -> void:
	_reiniciar_en_amanecer()

func _process(delta: float) -> void:
	if duracion_ciclo <= 0.0:
		return

	_tiempo = fmod(_tiempo + delta, duracion_ciclo)
	var fase: float = _tiempo / duracion_ciclo
	color = _calcular_color(fase)

func _reiniciar_en_amanecer() -> void:
	if duracion_ciclo <= 0.0:
		color = color_amanecer
		return
	_tiempo = FASE_INICIO_AMANECER * duracion_ciclo
	color = color_amanecer

func _calcular_color(fase: float) -> Color:

	if fase < 0.12:
		return color_amanecer.lerp(color_dia, fase / 0.12)

	elif fase < 0.38:
		return color_dia.lerp(color_atardecer, (fase - 0.12) / 0.26)

	elif fase < 0.50:
		return color_atardecer.lerp(color_noche, (fase - 0.38) / 0.12)

	elif fase < 0.90:
		return color_noche

	else:
		return color_noche.lerp(color_amanecer, (fase - 0.90) / 0.10)
