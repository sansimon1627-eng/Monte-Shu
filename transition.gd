extends Node

const EDGE_MARGIN: float = 24.0
const WIPE_IN_TIME: float = 0.25
const WIPE_OUT_TIME: float = 0.25

var pending: bool = false
var busy: bool = false
var velocity: Vector2 = Vector2.ZERO
var kept_position: Vector2 = Vector2.ZERO
var direction: Vector2 = Vector2.RIGHT
var stamina: float = 0.0
var can_dash: bool = true

var layer: CanvasLayer
var wipe: ColorRect


func _ready() -> void:
	layer = CanvasLayer.new()
	layer.layer = 100  # always above the game
	add_child(layer)

	wipe = ColorRect.new()
	wipe.color = Color.BLACK
	wipe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wipe.visible = false
	layer.add_child(wipe)


func change_room(player: CharacterBody2D, dir: Vector2, path: String) -> void:
	if busy or path == "":
		return
	busy = true
	save_from(player, dir)
	player.set_physics_process(false)  # freeze the old player

	var size: Vector2 = get_viewport().get_visible_rect().size
	wipe.size = size
	wipe.position = dir * size  # starts off-screen on the exit side
	wipe.visible = true

	# Cover the screen
	var t: Tween = create_tween()
	t.tween_property(wipe, "position", Vector2.ZERO, WIPE_IN_TIME) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await t.finished

	# Swap the room while covered
	get_tree().change_scene_to_file(path)
	await get_tree().process_frame
	await get_tree().process_frame

	# Uncover
	t = create_tween()
	t.tween_property(wipe, "position", -dir * size, WIPE_OUT_TIME) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await t.finished

	wipe.visible = false
	busy = false


func save_from(player: CharacterBody2D, dir: Vector2) -> void:
	pending = true
	direction = dir
	velocity = player.velocity
	kept_position = player.global_position
	stamina = player.stamina
	can_dash = player.can_dash


func apply_to(player: CharacterBody2D) -> void:
	if not pending:
		return
	pending = false

	var size: Vector2 = player.get_viewport_rect().size
	var pos: Vector2 = kept_position
	if direction.x > 0.0:
		pos.x = EDGE_MARGIN
	elif direction.x < 0.0:
		pos.x = size.x - EDGE_MARGIN
	elif direction.y < 0.0:
		pos.y = size.y - EDGE_MARGIN
	elif direction.y > 0.0:
		pos.y = EDGE_MARGIN

	player.global_position = pos
	player.velocity = velocity
	player.stamina = stamina
	player.can_dash = can_dash
func respawn(player: CharacterBody2D) -> void:
	if busy:
		return
	busy = true
	pending = false  # on respawn the player stays where the room places it
	player.set_physics_process(false)

	wipe.size = get_viewport().get_visible_rect().size
	wipe.position = Vector2.ZERO
	wipe.modulate.a = 0.0
	wipe.visible = true

	var t: Tween = create_tween()
	t.tween_property(wipe, "modulate:a", 1.0, 0.15)
	await t.finished

	get_tree().reload_current_scene()
	await get_tree().process_frame
	await get_tree().process_frame

	t = create_tween()
	t.tween_property(wipe, "modulate:a", 0.0, 0.15)
	await t.finished

	wipe.visible = false
	wipe.modulate.a = 1.0  # reset, because the room wipe expects full alpha
	busy = false
