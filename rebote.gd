extends Area2D

@export var launch_direction: Vector2 = Vector2(1, -1)
@export var launch_speed: float = 360.0
@export var refill_dash: bool = true

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		if body.has_method("bounce_launch"):
			body.bounce_launch(
				launch_direction.normalized() * launch_speed,
				refill_dash
			)
