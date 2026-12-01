extends CanvasLayer

@onready var clue_dialogue: CanvasLayer = self
@onready var memory_panel: TextureRect = $Panel/DialoguePanel/MemoryPanel
@onready var speaker_label: Label = %SpeakerLabel
@onready var text_label: Label = %TextLabel
@onready var va_audio: AudioStreamPlayer = $VA




func _ready() -> void:
	clue_dialogue.visible = false
	DialogueManager.dialogue_started.connect(_on_started)
	DialogueManager.error_dialogue_started.connect(_on_ended)
	DialogueManager.line_displayed.connect(_on_line)
	DialogueManager.dialogue_ended.connect(_on_ended)
	#Global.voice_volume_changed.connect(_on_voice_volume_changed)


func _on_started(_data: DialogueData, _type: int) -> void:
	clue_dialogue.visible = true
	%AdvanceDialogueButton.grab_focus()
	if OS.has_feature("web_android") or OS.has_feature("web_ios"):
		%AdvanceDialogueButton.text = " TAP "


func _on_line(line: DialogueLine, type: int) -> void:
	if type == 0:
		memory_panel.texture = line.image
		speaker_label.text = line.speaker
		text_label.text = line.text
		if line.vc_file != null:
			if Global.voice_volume > 0:
				var bus_index = AudioServer.get_bus_index("Music")
				var value = Global.music_volume
				for n in 10:
					value -= 0.05
					AudioServer.set_bus_volume_db(bus_index, linear_to_db(max(value, 0.1)))
					await get_tree().create_timer(0.01).timeout
				value = AudioServer.get_bus_volume_linear(bus_index)
				if line.id == "20" or line.id == "45":
					print("first and last line")
					while value > 0.0:
						if value < 0.0:
							print("break")
							break
						value -= 0.05
						AudioServer.set_bus_volume_db(bus_index, linear_to_db(max(value, 0)))
						await get_tree().create_timer(0.01).timeout
				va_audio.stream = line.vc_file
				DialogueManager.voice_is_active = true
				va_audio.play()
   

func _on_ended(current_data, type: int) -> void:
	if type == 0:
		clue_dialogue.visible = false
		if va_audio.playing:
			await va_audio.finished
			DialogueManager.voice_is_active = false
		else:
			DialogueManager.voice_is_active = false
		var bus_index = AudioServer.get_bus_index("Music")
		var value = AudioServer.get_bus_volume_linear(bus_index)
		while value < Global.music_volume:
			if value > 2:
				break
			value += 0.05
			AudioServer.set_bus_volume_db(bus_index, linear_to_db(min(value, Global.music_volume)))
			await get_tree().create_timer(0.01).timeout
	


# not needed because the UI button now grabs the focus anyway and this would double the input
# might be needed because if the sense buttons grab focus, it's a problem BUG
#func _unhandled_input(event: InputEvent) -> void:
	#if event.is_action_pressed("interact") and DialogueManager.is_active:
		#DialogueManager.advance()


func _on_advance_dialogue_button_pressed() -> void:
	if DialogueManager.is_active:
		DialogueManager.advance()
		
#func _on_voice_volume_changed():
	#va_audio.volume_db = linear_to_db(Global.voice_volume)
