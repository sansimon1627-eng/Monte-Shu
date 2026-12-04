extends Area2D

@export var respawn_time: float = 2.5
@export var size: float = 15.0

var active: bool = true


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	queue_redraw()


func _draw() -> void:
	var pts: PackedVector2Array = PackedVector2Array([
		Vector2(0, -size), Vector2(size, 0), Vector2(0, size), Vector2(-size, 0)
	])
	if active:
		draw_colored_polygon(pts, Color(0.3, .4, 0.7))
		pts.append(pts[0])
		draw_polyline(pts, Color(0.8, 1.0, 0.85), 1.0)
	else:
		# faint outline while it is on cooldown
		pts.append(pts[0])
		draw_colored_polygon(pts, Color(0.075, 0.100, 0.175))
		pts.append(pts[0])
		draw_polyline(pts, Color(0.200, 0.250, 0.212), 1.0)


func _on_body_entered(body: Node2D) -> void:
	_try_collect(body)


func _try_collect(body: Node2D) -> void:
	if not active:
		return
	var player := body as CharacterBody2D
	if player == null:
		return

	var needs_dash: bool = not player.can_dash
	var needs_stamina: bool = player.stamina < player.MAX_STAMINA
	if not needs_dash and not needs_stamina:
		return  # nothing to refill, so the crystal stays

	player.can_dash = true
	player.stamina = player.MAX_STAMINA
	_collect()

func _collect() -> void:
	active = false
	set_deferred("monitoring", false)
	queue_redraw()

	await get_tree().create_timer(respawn_time).timeout

	active = true
	monitoring = true
	queue_redraw()

	# If the player is still standing inside, collect immediately
	await get_tree().physics_frame
	for body in get_overlapping_bodies():
		_try_collect(body)
