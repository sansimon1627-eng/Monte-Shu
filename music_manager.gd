
extends Node

# Canciones del juego
const MUSIC_NORMAL: AudioStream = preload(
    "res://Music/musica_general.ogg"
)

const MUSIC_FINAL: AudioStream = preload(
    "res://Music/musica_final.ogg"
)

# Última escena: pelea contra el jefe
const FINAL_SCENE := "res://Escena 10.tscn"

var music_player: AudioStreamPlayer
var fade_tween: Tween
var requested_track: AudioStream = null


func _ready() -> void:
	# La música sigue funcionando incluso al pausar el juego.
	process_mode = Node.PROCESS_MODE_ALWAYS

	# Crear reproductor automáticamente.
	music_player = AudioStreamPlayer.new()
	music_player.name = "MusicPlayer"
	music_player.bus = "Master"
	music_player.volume_db = -10.0

	add_child(music_player)

	# Detectar cada cambio de escena.
	get_tree().scene_changed.connect(_update_music)

	# Reproducir música al iniciar el proyecto.
	call_deferred("_update_music")

	# Activar repetición para las dos canciones OGG.
	_enable_loop(MUSIC_NORMAL)
	_enable_loop(MUSIC_FINAL)


func _update_music() -> void:
	var current_scene := get_tree().current_scene

	if current_scene == null:
		return

	var selected_track: AudioStream

	if current_scene.scene_file_path == FINAL_SCENE:
		selected_track = MUSIC_FINAL
	else:
		selected_track = MUSIC_NORMAL

	_change_music(selected_track)


func _change_music(track: AudioStream) -> void:

	# No reiniciar la misma canción al cambiar de habitación.
	if requested_track == track:
		if not music_player.playing:
			music_player.play()
		return

	requested_track = track

	# Cancelar un fundido anterior si todavía está activo.
	if fade_tween != null and fade_tween.is_running():
		fade_tween.kill()

	# Si todavía no hay música, reproducir directamente.
	if not music_player.playing:
		music_player.stream = track
		music_player.volume_db = -10.0
		music_player.play()
		return

	# Fundido suave entre canciones.
	fade_tween = create_tween()

	fade_tween.tween_property(
		music_player, "volume_db", -35.0, 0.35
	)

	fade_tween.tween_callback(func():
		music_player.stream = track
		music_player.play()
	)

	fade_tween.tween_property(
		music_player, "volume_db", -10.0, 0.45
	)


func _enable_loop(track: AudioStream) -> void:
	var ogg := track as AudioStreamOggVorbis

	if ogg != null:
		ogg.loop = true
