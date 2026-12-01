extends Node

var active_music_stream: AudioStreamPlayer
var new_music_stream: AudioStreamPlayer

var special: bool = false


@export var music: Node
@export var sfx: Node


func _ready() -> void:
	#DialogueManager.dialogue_started.connect(start_va)
	pass


func play_music(audio_name: String, from_position: float):
	new_music_stream = music.get_node(audio_name)
	if new_music_stream == active_music_stream:
		#print("they're the same picture")
		return
	if music.get_node(audio_name) == null:
		return
	new_music_stream.play(from_position)
	if active_music_stream:
		await fade_out_and_in_music()
	else:
		await fade_in_music()
	
	#if $MusicAudio.stream.get_length() < from_position:
		#$MusicAudio.play()
		##print("played from start")
	#else:
		#$MusicAudio.play(from_position)
		##print("played from current position: ", from_position)
	
	
func fade_out_music():
	if Global.music_volume > 0.0:
		var value = Global.music_volume
		while value > 0.0:
			if value < 0.0:
				break
			value -= 0.05
			active_music_stream.volume_db = linear_to_db(max(value, 0.0))
			await get_tree().create_timer(0.01).timeout
	active_music_stream.stop()
	active_music_stream = null
	

func fade_in_music():
	if Global.music_volume > 0.0:
		var value = 0.0
		while value < Global.music_volume:
			if value > 2.0:
				break
			value += 0.05
			new_music_stream.volume_db = linear_to_db(min(value, Global.music_volume))
			await get_tree().create_timer(0.01).timeout
	active_music_stream = new_music_stream
	#new_music_stream = null # breaks when two music tracks are called in close succession
	
	
func fade_out_and_in_music():
	if Global.music_volume > 0.0:
		var n_value = 0.0
		var a_value = Global.music_volume
		while n_value < Global.music_volume:
			if n_value > 2.0 or a_value < 0.0:
				break
			n_value += 0.05
			new_music_stream.volume_db = linear_to_db(min(n_value, Global.music_volume))
			#print("new NMS linear volume: ", new_music_stream.volume_linear)
			a_value -= 0.05
			active_music_stream.volume_db = linear_to_db(max(a_value, 0.0))
			#print("new AMS linear volume: ", active_music_stream.volume_linear)
			await get_tree().create_timer(0.01).timeout
	active_music_stream.stop()
	active_music_stream = new_music_stream
	#new_music_stream = null
	#print("old music is dead, long live new music")
