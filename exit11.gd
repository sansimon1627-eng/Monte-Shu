extends Area2D

@export_file("*.tscn") var next_scene: String = "res://Escena 09.tscn"
@export var direction: Vector2 = Vector2.RIGHT

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	var player := body as CharacterBody2D
	if player == null:
		return
	set_deferred("monitoring", false)
	Transition.change_room.call_deferred(player, direction, next_scene)
