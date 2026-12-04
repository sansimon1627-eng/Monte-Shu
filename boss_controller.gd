extends Node2D

@export_category("References")

@export var player: CharacterBody2D
@export var boss_sprite: AnimatedSprite2D

@export var spawn_left: Marker2D
@export var spawn_right: Marker2D
@export var spawn_top: Marker2D

@export_file("*.tscn") var menu_scene_path: String = ""


# -----------------------------
# DURACION DE LA PELEA
# -----------------------------

@export_category("Boss Duration")

@export_range(10.0, 180.0, 1.0)
var boss_duration: float = 45.0


# -----------------------------
# DIFICULTAD
# -----------------------------

@export_category("Difficulty")

@export var phase_1_interval: float = 1.5
@export var phase_2_interval: float = 1.05
@export var phase_3_interval: float = 0.75

@export var projectile_speed: float = 300.0
@export var speed_increase_per_phase: float = 60.0


# -----------------------------
# VARIABLES
# -----------------------------

var time_left: float = 45.0
var elapsed_time: float = 0.0
var attack_cooldown: float = 1.0

var fight_active: bool = true
var player_start_position: Vector2

var rng := RandomNumberGenerator.new()

var ui_layer: CanvasLayer
var timer_label: Label
var progress_bar: ProgressBar
var victory_overlay: CenterContainer


# -----------------------------
# INICIO
# -----------------------------

func _ready() -> void:

	if player == null:
		push_error("Assign the Player in BossController Inspector.")
		fight_active = false
		return

	rng.randomize()

	player_start_position = player.global_position
	time_left = boss_duration

	_build_ui()
	_update_hud()

	if boss_sprite != null and boss_sprite.sprite_frames != null:
		if boss_sprite.sprite_frames.has_animation("idle"):
			boss_sprite.play("idle")


# -----------------------------
# TEMPORIZADOR Y ATAQUES
# -----------------------------

func _process(delta: float) -> void:

	if not fight_active:
		return

	if not is_instance_valid(player):
		return

	time_left = maxf(time_left - delta, 0.0)
	elapsed_time += delta
	attack_cooldown -= delta

	_update_hud()

	if time_left <= 0.0:
		_win()
		return

	# IMPORTANTE:
	# No comienza otro patrón mientras queden proyectiles
	# del patrón anterior en pantalla/activos.
	# Un patrón puede incluir varios proyectiles (abanico o laterales).
	if attack_cooldown <= 0.0:
		if get_tree().get_nodes_in_group("boss_projectiles").is_empty():
			_perform_attack()
			attack_cooldown = _get_attack_interval()


# -----------------------------
# FASES DEL JEFE
# -----------------------------

func _get_phase() -> int:

	var progress := elapsed_time / maxf(boss_duration, 0.001)

	if progress < 0.34:
		return 1

	if progress < 0.67:
		return 2

	return 3


func _get_attack_interval() -> float:

	match _get_phase():
		1:
			return phase_1_interval

		2:
			return phase_2_interval

		_:
			return phase_3_interval


func _get_projectile_speed() -> float:

	return projectile_speed + (
		float(_get_phase() - 1) * speed_increase_per_phase
	)


# -----------------------------
# ATAQUES
# -----------------------------

func _perform_attack() -> void:

	var phase := _get_phase()

	_play_boss_attack()

	if phase == 1:

		# FASE 1: un proyectil desde la derecha.
		_shoot_from(spawn_right, Vector2(450, 0))

	elif phase == 2:

		# FASE 2: elige UN patrón:
		# dos proyectiles laterales O un abanico de tres.
		if rng.randi_range(0, 1) == 0:

			_shoot_from(spawn_left, Vector2(-450, 0))
			_shoot_from(spawn_right, Vector2(450, 0))

		else:

			_shoot_fan(spawn_top, Vector2(0, -320), 3, 0.20)

	else:

		# FASE 3: elige UN patrón:
		# dos proyectiles laterales O un abanico de cinco.
		# Ya no dispara el abanico y los laterales juntos.
		if rng.randf() > 0.45:

			_shoot_from(spawn_left, Vector2(-450, 0))
			_shoot_from(spawn_right, Vector2(450, 0))

		else:

			_shoot_fan(spawn_top, Vector2(0, -320), 5, 0.16)


# -----------------------------
# POSICIONES DE APARICION
# -----------------------------

func _spawn_position(marker: Marker2D, fallback: Vector2) -> Vector2:

	if marker != null:
		return marker.global_position

	return player.global_position + fallback


# -----------------------------
# ATAQUE INDIVIDUAL
# -----------------------------

func _shoot_from(marker: Marker2D, fallback: Vector2) -> void:

	var origin := _spawn_position(marker, fallback)

	var direction := (
		player.global_position - origin
	).normalized()

	_spawn_projectile(origin, direction, _get_projectile_speed())


# -----------------------------
# ATAQUE EN ABANICO
# -----------------------------

func _shoot_fan(
	marker: Marker2D,
	fallback: Vector2,
	projectile_count: int,
	spread_angle: float
) -> void:

	var origin := _spawn_position(marker, fallback)

	var base_direction := (
		player.global_position - origin
	).normalized()

	var center_index := float(projectile_count - 1) / 2.0

	for i in range(projectile_count):

		var offset := (float(i) - center_index) * spread_angle

		var direction := base_direction.rotated(offset)

		_spawn_projectile(
			origin,
			direction,
			_get_projectile_speed()
		)


# -----------------------------
# CREAR PROYECTIL
# -----------------------------

func _spawn_projectile(
	origin: Vector2,
	direction: Vector2,
	speed: float
) -> void:

	var projectile := MonteShuBossProjectile.new()

	projectile.configure(direction, speed, player)

	add_child(projectile)

	projectile.global_position = origin

	projectile.hit_player.connect(_on_projectile_hit)


# -----------------------------
# SI EL JUGADOR RECIBE UN ATAQUE
# -----------------------------

func _on_projectile_hit() -> void:

	# Evita que varios proyectiles inicien varios reinicios.
	if not fight_active:
		return

	if not is_instance_valid(player):
		return

	# Detener el combate inmediatamente.
	# Transition.respawn() congela al jugador, hace el fundido y
	# recarga la escena actual, reiniciando tiempo, fases y proyectiles.
	fight_active = false
	Transition.respawn(player)


# -----------------------------
# ANIMACION DEL JEFE
# -----------------------------

func _play_boss_attack() -> void:

	if boss_sprite == null:
		return

	if boss_sprite.sprite_frames == null:
		return

	if boss_sprite.sprite_frames.has_animation("attack"):

		boss_sprite.play("attack")

		await get_tree().create_timer(0.4).timeout

		if fight_active and boss_sprite.sprite_frames.has_animation("idle"):
			boss_sprite.play("idle")


# -----------------------------
# INTERFAZ
# -----------------------------

func _build_ui() -> void:

	ui_layer = CanvasLayer.new()
	ui_layer.layer = 10
	ui_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(ui_layer)

	var hud := Control.new()
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_layer.add_child(hud)

	timer_label = Label.new()
	timer_label.position = Vector2(24, 18)
	timer_label.add_theme_font_size_override("font_size", 22)
	timer_label.add_theme_color_override(
		"font_color",
		Color(0.26, 0.16, 0.08)
	)
	hud.add_child(timer_label)

	progress_bar = ProgressBar.new()
	progress_bar.position = Vector2(24, 54)
	progress_bar.custom_minimum_size = Vector2(300, 20)
	progress_bar.size = Vector2(300, 20)
	progress_bar.min_value = 0
	progress_bar.max_value = boss_duration
	progress_bar.value = boss_duration
	progress_bar.show_percentage = false
	hud.add_child(progress_bar)

	# Pantalla de victoria

	victory_overlay = CenterContainer.new()
	victory_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	victory_overlay.visible = false
	hud.add_child(victory_overlay)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(420, 240)

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.828, 0.679, 0.344, 1.0)
	style.border_color = Color(0.69, 0.46, 0.23)
	style.set_border_width_all(4)
	style.set_corner_radius_all(12)

	style.content_margin_left = 26
	style.content_margin_right = 26
	style.content_margin_top = 22
	style.content_margin_bottom = 22

	panel.add_theme_stylebox_override("panel", style)
	victory_overlay.add_child(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)

	var title := Label.new()
	title.text = "YOU MADE IT!"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 32)
	title.add_theme_color_override(
		"font_color",
		Color(0.36, 0.22, 0.10)
	)
	box.add_child(title)

	var message := Label.new()
	message.text = "The summit is yours.\nThanks for playing Monte Shu!"
	message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(message)

	var credits := Label.new()
	credits.text = "A game by A-S-A"
	credits.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(credits)

	var retry_button := Button.new()
	retry_button.text = "PLAY AGAIN"
	retry_button.custom_minimum_size = Vector2(0, 44)
	retry_button.pressed.connect(_on_play_again_pressed)
	box.add_child(retry_button)

	var menu_button := Button.new()
	menu_button.text = "MAIN MENU"
	menu_button.custom_minimum_size = Vector2(0, 44)
	menu_button.visible = not menu_scene_path.is_empty()
	menu_button.pressed.connect(_on_menu_pressed)
	box.add_child(menu_button)


func _update_hud() -> void:

	if timer_label == null:
		return

	timer_label.text = "SURVIVE: %02d s" % int(ceil(time_left))

	progress_bar.value = time_left


# -----------------------------
# VICTORIA
# -----------------------------

func _win() -> void:

	if not fight_active:
		return

	fight_active = false
	time_left = 0.0

	_update_hud()

	for projectile in get_tree().get_nodes_in_group("boss_projectiles"):
		projectile.queue_free()

	if boss_sprite != null and boss_sprite.sprite_frames != null:

		if boss_sprite.sprite_frames.has_animation("defeated"):
			boss_sprite.play("defeated")

		elif boss_sprite.sprite_frames.has_animation("idle"):
			boss_sprite.play("idle")

	victory_overlay.visible = true

	get_tree().paused = true


# -----------------------------
# BOTONES FINALES
# -----------------------------

func _on_play_again_pressed() -> void:

	get_tree().paused = false
	get_tree().reload_current_scene()


func _on_menu_pressed() -> void:

	if menu_scene_path.is_empty():
		return

	get_tree().paused = false

	var result := get_tree().change_scene_to_file(menu_scene_path)

	if result != OK:
		push_error("Could not load the main menu.")
