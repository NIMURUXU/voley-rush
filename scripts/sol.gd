extends Node2D

@export var duracion_ciclo: float = 60.0      
@export_range(0.0, 24.0) var hora_inicial: float = 6.0


@export var x_inicio: float = -60.0
@export var x_fin: float = 780.0
@export var y_horizonte: float = 420.0
@export var altura_arco: float = 280.0     


@export var hora_amanecer: float = 6.0
@export var hora_anochecer: float = 18.5

var hora_actual: float = 6.0

func _ready() -> void:
	hora_actual = clampf(hora_inicial, 0.0, 24.0)
	_actualizar_sol()

func _process(delta: float) -> void:
	if duracion_ciclo > 0.0:
		var horas_por_segundo := 24.0 / duracion_ciclo
		hora_actual = fmod(hora_actual + horas_por_segundo * delta, 24.0)
	_actualizar_sol()

func _actualizar_sol() -> void:
	var duracion_dia := maxf(hora_anochecer - hora_amanecer, 0.01)
	var es_de_dia := hora_actual >= hora_amanecer and hora_actual <= hora_anochecer

	if not es_de_dia:
		visible = false
		return

	visible = true
	var progreso := clampf((hora_actual - hora_amanecer) / duracion_dia, 0.0, 1.0)


	var pos_x := lerpf(x_inicio, x_fin, progreso)
	var arco := sin(progreso * PI) * altura_arco
	var pos_y := y_horizonte - arco

	position = Vector2(pos_x, pos_y)
