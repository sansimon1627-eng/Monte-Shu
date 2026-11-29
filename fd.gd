extends Area2D


func _ready() -> void:
	print("Pinchos listo")
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	print("Entró: ", body.name)

	if not body.is_in_group("player"):
		print("No está en el grupo 'player'")
		return

	var spawn := get_tree().get_first_node_in_group("spawnpoint") as Marker2D
	if spawn == null:
		print("No hay nodo en el grupo 'spawnpoint'")
		return

	print("Respawn en: ", spawn.global_position)
	body.call_deferred("respawn", spawn.global_position)
