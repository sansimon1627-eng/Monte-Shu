
extends Area2D

@export var nombre: String = "Simon"
@export_multiline var mensaje: String = "Hello, Shu!"
@export var imagen: Texture2D

@onready var sprite: Sprite2D = $Sprite2D
@onready var caja: Panel = $CanvasLayer/Panel
@onready var texto_nombre: Label = $CanvasLayer/Panel/Nombre
@onready var texto_mensaje: Label = $CanvasLayer/Panel/Mensaje


func _ready() -> void:
	if imagen != null:
		sprite.texture = imagen

	texto_nombre.text = nombre
	texto_mensaje.text = mensaje

	configurar_caja()
	caja.hide()

	monitoring = true
	collision_layer = 0
	collision_mask = 1

	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

	if not body_exited.is_connected(_on_body_exited):
		body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		caja.show()


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		caja.hide()


func configurar_caja() -> void:
	caja.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)

	caja.offset_left = -280
	caja.offset_right = -7
	caja.offset_top = 20
	caja.offset_bottom = 130

	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color("#24212d")
	estilo.border_color = Color("#d9c4a6")
	estilo.set_border_width_all(3)

	caja.add_theme_stylebox_override("panel", estilo)
	caja.mouse_filter = Control.MOUSE_FILTER_IGNORE

	texto_nombre.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	texto_nombre.position = Vector2(10, 6)
	texto_nombre.size = Vector2(240, 20)
	texto_nombre.add_theme_font_size_override("font_size", 14)
	texto_nombre.add_theme_color_override("font_color", Color("#e4b97e"))
	texto_nombre.mouse_filter = Control.MOUSE_FILTER_IGNORE

	texto_mensaje.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	texto_mensaje.add_theme_font_size_override("font_size", 12)
	texto_mensaje.add_theme_color_override("font_color", Color("#ffffff"))
	texto_mensaje.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texto_mensaje.position = Vector2(10, 28)
	texto_mensaje.size = Vector2(240, 52)
	texto_mensaje.mouse_filter = Control.MOUSE_FILTER_IGNORE
