extends CanvasLayer

@onready var error_dialogue: CanvasLayer = self
@onready var speaker_label: Label = %SpeakerLabel
@onready var text_label: Label = %TextLabel
@onready var va_audio: AudioStreamPlayer = $VA

var error_msg = false

func _ready() -> void:
	error_dialogue.visible = false
	DialogueManager.error_dialogue_started.connect(_on_error_started)
	DialogueManager.dialogue_started.connect(_on_ended)
	DialogueManager.line_displayed.connect(_on_line)
	#Global.voice_volume_changed.connect(_on_voice_volume_changed)
	

func _on_error_started(_data: DialogueData) -> void:
	error_dialogue.visible = true
	error_msg = true
	

func _on_line(line: DialogueLine) -> void:
	speaker_label.text = line.speaker
	text_label.text = line.text
	if line.vc_file != null:
		if Global.voice_volume > 0:
			var bus_index = AudioServer.get_bus_index("Music")
			var value = Global.music_volume
			for n in 10:
				value -= 0.05
				AudioServer.set_bus_volume_db(bus_index, linear_to_db(max(value, 0)))
				await get_tree().create_timer(0.01).timeout
		va_audio.stream = line.vc_file
		DialogueManager.voice_is_active = true
		va_audio.play()
	if line.vc_file != null:
		await va_audio.finished
	else:
		await get_tree().create_timer(1.5).timeout
	_on_ended(DialogueManager.current_data)
   

func _on_ended(current_data) -> void:
	error_dialogue.visible = false
	if va_audio.playing:
		await va_audio.finished
		DialogueManager.voice_is_active = false
	else:
		DialogueManager.voice_is_active = false
	if error_msg:
		var bus_index = AudioServer.get_bus_index("Music")
		var value = AudioServer.get_bus_volume_linear(bus_index)
		while value < Global.music_volume:
			if value > 2:
				break
			value += 0.05
			AudioServer.set_bus_volume_db(bus_index, linear_to_db(min(value, Global.music_volume)))
			await get_tree().create_timer(0.01).timeout
	error_msg = false
		
#func _on_voice_volume_changed():
	#va_audio.volume_db = linear_to_db(Global.voice_volume)
