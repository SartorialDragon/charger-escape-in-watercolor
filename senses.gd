extends Control


func _ready() -> void:
	await get_tree().create_timer(0.1).timeout
	if OS.has_feature("web_android") or OS.has_feature("web_ios"):
		$Look/Label.hide()
		$Hear/Label2.hide()
		$Smell/Label3.hide()
	if not Global.clues_discovered["TutorialOpenEyes"]:
		$Hear2.disabled = true
		$Hear2.self_modulate = Color(1.0, 1.0, 1.0)
		$Hear.disabled = true
		$Smell2.disabled = true
		$Smell2.self_modulate = Color(1.0, 1.0, 1.0)
		$Smell.disabled = true
		

func enable_senses():
	$Hear2.disabled = false
	$Hear2.self_modulate = Color(1.0, 0.933, 0.49)
	$Hear.disabled = false
	$Smell2.disabled = false
	$Smell2.self_modulate = Color(0.678, 1.0, 0.663)
	$Smell.disabled = false


func _input(event: InputEvent) -> void:
	if not Global.clues_interacted["E4"]:
		if event.is_action_pressed("sight"):
			_on_look_pressed()
		elif event.is_action_pressed("hearing"):
			if Global.clues_discovered["TutorialOpenEyes"]:
				_on_hear_pressed()
		elif event.is_action_pressed("scent"):
			if Global.clues_discovered["TutorialOpenEyes"]:
				_on_smell_pressed()


#func _process(delta: float) -> void:
	#if $Look.is_hovered():
		#$Look2.self_modulate = Color(0.49, 0.49, 1.0)
	#else:
		#$Look2.self_modulate = Color(0.0, 0.0, 0.0)
	#if $Hear.is_hovered():
		#$Hear2.self_modulate = Color(1.0, 0.933, 0.49)
	#else:
		#$Hear2.self_modulate = Color(0.0, 0.0, 0.0)
	#if $Smell.is_hovered():
		#$Smell2.self_modulate = Color(0.678, 1.0, 0.663)
	#else:
		#$Smell2.self_modulate = Color(0.0, 0.0, 0.0)


func _on_look_pressed() -> void:
	Global.current_sense = Global.senses.SEE
	if not Global.clues_interacted["GetUp"]: #and not Global.clues_interacted["Echo"]:
		Global.got_up.emit()
		Global.hint_done.emit("Echo")
		Global.hint_done.emit("TutorialOpenEyes")
		Global.hint_done.emit("Sight")
	enable_senses()
	Global.sense_mode_changed.emit()
	hide()


func _on_hear_pressed() -> void:
	Global.current_sense = Global.senses.HEAR
	Global.hint_done.emit("Echo")
	Global.hint_done.emit("Hearing")
	Global.sense_mode_changed.emit()
	hide()
	

func _on_smell_pressed() -> void:
	Global.current_sense = Global.senses.SMELL
	Global.hint_done.emit("Echo")
	Global.hint_done.emit("Scent")
	Global.sense_mode_changed.emit()
	hide()
