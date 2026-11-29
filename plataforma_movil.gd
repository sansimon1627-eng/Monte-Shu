extends AnimatableBody2D

@export var recorrido: Vector2 = Vector2 (80,0)
@export var duracion: float = 2.0
@export var espera: float = 0.5

var inicio: Vector2
var final: Vector2

func _ready() -> void:
	inicio = position
	final = inicio + recorrido
	
	var tween = create_tween()
	tween.set_loops()
	tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	
	tween.tween_property(self, "position", final, duracion)
	tween.tween_interval(espera)
	
	tween.tween_property(self, "position", inicio, duracion)
	tween.tween_interval(espera)
