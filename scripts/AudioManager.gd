extends Node

const POOL_SIZE: int = 16

const MUSIC_TRACKS = [
	preload("res://assets/audio/music/Track_01.mp3"),
	preload("res://assets/audio/music/Track_02.mp3"),
	preload("res://assets/audio/music/Track_03.mp3"),
	preload("res://assets/audio/music/Track_04.mp3"),
	preload("res://assets/audio/music/Track_05.mp3"),
	preload("res://assets/audio/music/Track_06.mp3"),
	preload("res://assets/audio/music/Track_07.mp3")
]

const MUSIC_VOLUME: float = -10.0
const SILENCE_BETWEEN_TRACKS: float = 2.0

var sfx_players: Array[AudioStreamPlayer] = []
var music_player: AudioStreamPlayer
var current_menu_music: AudioStream = null
var shuffle_bag: Array = []
var playlist_active: bool = false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in POOL_SIZE:
		var player = AudioStreamPlayer.new()
		add_child(player)
		player.bus = "SFX"
		sfx_players.append(player)
	
	music_player = AudioStreamPlayer.new()
	add_child(music_player)
	music_player.bus = "Music"
	music_player.finished.connect(_on_music_finished)
	set_music_volume(SaveManager.get_music_volume())
	set_sfx_volume(SaveManager.get_sfx_volume())

func play_sfx(stream: AudioStream, volume_db: float = 0.0) -> void:
	if stream == null:
		return
	for player in sfx_players:
		if not player.playing:
			player.stream = stream
			player.volume_db = volume_db
			player.play()
			return

func play_music(stream: AudioStream, volume_db: float = 0.0) -> void:
	if stream == null:
		return
	music_player.stream = stream
	music_player.volume_db = volume_db
	music_player.play()

func stop_music() -> void:
	music_player.stop()

func start_playlist() -> void:
	playlist_active = true
	refill_shuffle_bag()
	play_next_track()

func stop_playlist() -> void:
	playlist_active = false
	music_player.stop()

func refill_shuffle_bag() -> void:
	shuffle_bag = MUSIC_TRACKS.duplicate()
	shuffle_bag.shuffle()

func play_next_track() -> void:
	if not playlist_active:
		return
	if shuffle_bag.is_empty():
		refill_shuffle_bag()
	var next_track = shuffle_bag.pop_front()
	music_player.stream = next_track
	music_player.volume_db = MUSIC_VOLUME
	music_player.play()

func _on_music_finished() -> void:
	if not playlist_active:
		return
	await get_tree().create_timer(SILENCE_BETWEEN_TRACKS).timeout
	play_next_track()

func play_menu_music(stream: AudioStream, volume_db: float = 0.0) -> void:
	if music_player.stream == stream and music_player.playing:
		return
	current_menu_music = stream
	music_player.stream = stream
	music_player.volume_db = volume_db
	music_player.play()

func set_music_volume(linear: float) -> void:
	var bus_index = AudioServer.get_bus_index("Music")
	AudioServer.set_bus_volume_db(bus_index, linear_to_db(linear))

func set_sfx_volume(linear: float) -> void:
	var bus_index = AudioServer.get_bus_index("SFX")
	AudioServer.set_bus_volume_db(bus_index, linear_to_db(linear))

func get_music_volume() -> float:
	var bus_index = AudioServer.get_bus_index("Music")
	return db_to_linear(AudioServer.get_bus_volume_db(bus_index))

func get_sfx_volume() -> float:
	var bus_index = AudioServer.get_bus_index("SFX")
	return db_to_linear(AudioServer.get_bus_volume_db(bus_index))
