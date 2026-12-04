class_name MonteShuBossProjectile
extends Area2D

signal hit_player

@export var life_seconds: float = 7.0
@export var spin_speed: float = 4.5

var direction: Vector2 = Vector2.LEFT
var speed: float = 230.0
var target_player: CharacterBody2D
var life_left: float = 3.0


func configure(new_direction: Vector2, new_speed: float, target: CharacterBody2D) -> void:
	direction = new_direction.normalized()
	speed = new_speed
	target_player = target

	if is_instance_valid(target_player):
		collision_mask = target_player.collision_layer


func _ready() -> void:
	add_to_group("boss_projectiles")

	collision_layer = 0
	monitoring = true
	monitorable = false

	var shape := CircleShape2D.new()
	shape.radius = 8.0

	var collision := CollisionShape2D.new()
	collision.shape = shape
	add_child(collision)

	var visual := Polygon2D.new()
	visual.polygon = PackedVector2Array([
		Vector2(0, -12),
		Vector2(9, 0),
		Vector2(0, 12),
		Vector2(-9, 0)
	])
	visual.color = Color(1.0, 0.0, 0.0, 1.0)
	add_child(visual)

	body_entered.connect(_on_body_entered)

	life_left = life_seconds


func _process(delta: float) -> void:
	global_position += direction * speed * delta
	rotation += spin_speed * delta

	life_left -= delta

	if life_left <= 0.0:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body == target_player:
		hit_player.emit()

	queue_free()
