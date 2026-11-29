
extends Area2D

@export var recorrido: Vector2 = Vector2(100, 0)
@export var velocidad: float = 50.0

@onready var sprite: Sprite2D = $Sprite2D

var inicio: Vector2
var destino: Vector2
var avanzando: bool = true


func _ready() -> void:
	inicio = position
	destino = inicio + recorrido

	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	if recorrido == Vector2.ZERO or velocidad <= 0.0:
		return

	var objetivo: Vector2 = destino if avanzando else inicio
	var direccion: Vector2 = objetivo - position

	if absf(direccion.x) > 0.01:
		sprite.flip_h = direccion.x < 0.0

	position = position.move_toward(objetivo, velocidad * delta)

	if position.is_equal_approx(objetivo):
		avanzando = not avanzando


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		if body.has_method("die"):
			body.die()
