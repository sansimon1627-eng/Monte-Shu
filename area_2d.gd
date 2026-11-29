@tool
extends Area2D

@export var spike_width: float = 8.0  


func _ready() -> void:
	var rect: RectangleShape2D = _get_rect()
	if rect:
		rect.changed.connect(queue_redraw)  
	if not Engine.is_editor_hint():
		body_entered.connect(_on_body_entered)
	queue_redraw()


func _get_rect() -> RectangleShape2D:
	var c := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if c == null:
		return null
	return c.shape as RectangleShape2D


func _draw() -> void:
	var c := get_node_or_null("CollisionShape2D") as CollisionShape2D
	var rect: RectangleShape2D = _get_rect()
	if c == null or rect == null:
		return

	var size: Vector2 = rect.size
	var origin: Vector2 = c.position - size / 2.0
	var count: int = maxi(1, roundi(size.x / spike_width))
	var step: float = size.x / float(count)

	for i in count:
		var x: float = origin.x + step * i
		var tri := PackedVector2Array([
			Vector2(x, origin.y + size.y),
			Vector2(x + step / 2.0, origin.y),
			Vector2(x + step, origin.y + size.y)
		])
		


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("die"):
		body.die()
