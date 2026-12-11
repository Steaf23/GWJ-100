extends Node

# Only works for music started in play_music, and only works for non-looping music.
signal music_ended(path: String)

@export var _pool_size: int = 10

@onready var _music_player = $MusicPlayer
@onready var _ambient_player = $AmbientPlayer
@onready var _sfx_pool = $SFXPool

var _player_counter = 0
var track_1_playing: bool = true


func _enter_tree():
	AudioServer.set_bus_layout(load("res://util/sound_manager/bus_layout.tres"))
	randomize()


func mute_music(mute: bool) -> void:
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Music"), mute)


func update_bus_volume(bus_name, value: float) -> void:
	AudioServer.set_bus_mute(AudioServer.get_bus_index(bus_name), true if is_equal_approx(value, 0.0) else false)
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index(bus_name), linear_to_db(value / 100))


func play_music(path: StringName, volume_percent: float = 1.0) -> void:
	if _music_player.playing:
		if path == _music_player.stream.resource_path:
			return
		else:
			_music_player.stop()

	for t in $MusicTracks.get_children():
		t.stop()
		t.queue_free()
		
	if !ResourceLoader.exists(path):
		print("Cannot find " + path + "!")
		
	_music_player.stream = load(path)
	_music_player.volume_db = linear_to_db(volume_percent)
	_music_player.play()


func play_music_tracks(track_1: StringName, track_2: StringName) -> void:
	if _music_player.playing:
		_music_player.stop()

	if !ResourceLoader.exists(track_1):
		print("Cannot find " + track_1 + "!")
	if !ResourceLoader.exists(track_2):
		print("Cannot find " + track_2 + "!")
	
	%Track1.stream = load(track_1)
	%Track2.stream = load(track_2)
	
	await get_tree().create_timer(1.0).timeout
	%Track1.play()
	%Track2.play()


func is_music_playing() -> bool:
	return _music_player.is_playing() or %Track1.is_playing() or %Track2.is_playing()


func switch_music_track(to_1: bool) -> void:
	if track_1_playing == to_1:
		return
		
	if to_1:
		$TrackSwitcher.play("switch_to_1")
	else:
		$TrackSwitcher.play("switch_to_2")
	track_1_playing = to_1


func stop_music() -> void:
	_music_player.stop()


func play_ambient(paths: Array[StringName]) -> void:
	var new_path = paths.pick_random()
	if _ambient_player.playing:
		if new_path == _music_player.stream.resource_path:
			return
		else:
			_ambient_player.stop()
		
	if !ResourceLoader.exists(new_path):
		print("Cannot find " + new_path + "!")
		
	_ambient_player.stream = load(new_path)
	_ambient_player.play()


func stop_ambient() -> void:
	_ambient_player.stop()

	
func muffle_music(muffle: bool) -> void:
	AudioServer.set_bus_effect_enabled(AudioServer.get_bus_index("Music"), 0, muffle)


# Play new sounds, while removing the oldest currently playing if the pool is full.
# this results in the most satisfying outcome.
func play_sfx(path: String, volume_percent = 1.0, pitch_scale = 1.0) -> void:
	if !ResourceLoader.exists(path):
		print("Cannot find " + path + "!")
	
	if _sfx_pool.get_children().size() >= _pool_size:
		_stop_player(_get_oldest_player())
	
	var player = AudioStreamPlayer.new()
	player.bus = &"SFX"
	player.set_meta("path", path)
	player.set_meta("id", _player_counter)
	player.stream = load(path)
	player.finished.connect(_on_player_finished.bind(player))
	_player_counter += 1
	_sfx_pool.add_child(player)
	player.play()
	player.volume_db = linear_to_db(volume_percent)
	player.pitch_scale = pitch_scale


func play_sfx_2d(path, position: Vector2, volume_percent = 1.0, pitch_scale = 1.0) -> void:
	if !ResourceLoader.exists(path):
		print("Cannot find " + path + "!")
	
	if _sfx_pool.get_children().size() >= _pool_size:
		_stop_player(_get_oldest_player())
	
	var player = AudioStreamPlayer2D.new()
	
	player.bus = &"SFX"
	player.set_meta("path", path)
	player.set_meta("id", _player_counter)
	player.stream = load(path)
	player.finished.connect(_on_player_finished.bind(player))
	_player_counter += 1
	_sfx_pool.add_child(player)
	player.play()
	player.volume_db = linear_to_db(volume_percent)
	player.pitch_scale = pitch_scale
	player.global_position = position
	player.max_distance = 1000
	

func play_random_sfx(sounds: Array, volume_percent = 1.0, pitch_scale = 1.0) -> void:
	var idx = randi() % sounds.size()
	play_sfx(sounds[idx], volume_percent, pitch_scale)
	
	
func play_random_sfx_2d(sounds: Array, position: Vector2, volume_percent = 1.0, pitch_scale = 1.0) -> void:
	var idx = randi() % sounds.size()
	play_sfx_2d(sounds[idx], position, volume_percent, pitch_scale)
	

func stop_sfx(path: String) -> void:
	for player in _sfx_pool.get_children():
		if player.get_meta("path") == path:
			player.stop()
			player.queue_free()
			return
	
	
func stop_any_sfx(path: Array[StringName]) -> void:
	for player in _sfx_pool.get_children():
		if player.get_meta("path") in path:
			player.stop()
			player.queue_free()
			return
			
			
func _stop_player(player: Node) -> void:
	player.stop()
	player.queue_free()


func _get_oldest_player() -> Node:
	if _sfx_pool.get_child_count() == 0:
		return null
		
	var oldest_record = 0
	var oldest_player = _sfx_pool.get_children()[0]
	for player in _sfx_pool.get_children():
		if player.get_meta("id") < oldest_record:
			oldest_player = player
			oldest_record = player.get_meta("id")
	
	return oldest_player


func _on_player_finished(player: Node) -> void:
	player.queue_free()


func _on_music_player_finished() -> void:
	music_ended.emit(_music_player.stream.resource_path)
