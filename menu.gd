
extends Control

@onready var fondo: TextureRect = $Fondo
@onready var player = $ThatlofishowPixelEscapePixelDreams313353

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# Fondo
	fondo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fondo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fondo.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE

	# Capa oscura para que se lea el texto
	var sombra := ColorRect.new()
	sombra.color = Color(0, 0, 0, 0.30)
	sombra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(sombra)
	sombra.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# Centrar los elementos del menu
	var centro := CenterContainer.new()
	add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var columna := VBoxContainer.new()
	columna.add_theme_constant_override("separation", 14)
	centro.add_child(columna)

	# Titulo
	var titulo := Label.new()
	titulo.text = "MONTE SHU"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 52)
	titulo.add_theme_color_override("font_color", Color("#fff0d9"))
	columna.add_child(titulo)

	# Boton de jugar
	var jugar := Button.new()
	jugar.text = "PLAY"
	jugar.custom_minimum_size = Vector2(220, 55)
	jugar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	jugar.add_theme_font_size_override("font_size", 28)

	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color("#24212d")
	estilo.border_color = Color("#d9c4a6")
	estilo.set_border_width_all(3)

	var estilo_hover := estilo.duplicate() as StyleBoxFlat
	estilo_hover.bg_color = Color("#514457")

	jugar.add_theme_stylebox_override("normal", estilo)
	jugar.add_theme_stylebox_override("hover", estilo_hover)
	jugar.add_theme_stylebox_override("pressed", estilo_hover)

	columna.add_child(jugar)
	jugar.pressed.connect(_jugar)

	# Titulo de controles
	var encabezado := Label.new()
	encabezado.text = "CONTROLS"
	encabezado.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	encabezado.add_theme_font_size_override("font_size", 24)
	encabezado.add_theme_color_override("font_color", Color("#e4b97e"))
	columna.add_child(encabezado)

	# Lista de controles
	var controles := Label.new()
	controles.text = "A / D - Move\nSPACE - Jump\nL - Dash\nJ - Hold to grab walls\nW / S - Climb up / down"
	controles.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	controles.add_theme_font_size_override("font_size", 20)
	columna.add_child(controles)

	# Creditos
	var creditos := Label.new()
	creditos.text = "A Mexican game"
	creditos.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	creditos.add_theme_font_size_override("font_size", 14)
	creditos.add_theme_color_override("font_color", Color("#d9c4a6"))
	columna.add_child(creditos)


func _jugar() -> void:
	get_tree().change_scene_to_file("res://scene2.tscn")
