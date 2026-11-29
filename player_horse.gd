extends CharacterBody2D

var click_position = Vector2()
var target_position = Vector2()

func _ready():
	Global.visit_clue.connect(move_to)
	Global.hint_needed.connect(give_hint)
	Global.hint_done.connect(hide_hint)
	await get_tree().create_timer(0.01).timeout # this could use refactoring, without timer the variable is not set right yet
	position = Global.player_start_position
	click_position = position
	
	
func _physics_process(delta: float) -> void:
	change_position()

		
	
func give_hint(pos):
	match pos:
		"Echo":
			$HintParticles.position = Vector2(-13, -11)
		"Sight":
			$HintParticles.position = Vector2(-64, -70)
		"Scent":
			$HintParticles.position = Vector2(25, -111)
		"Hearing":
			$HintParticles.position = Vector2(-17, -128)
		_:
			$HintParticles.position = Vector2(0, 0)
	$HintParticles.emitting = true
	
	
func hide_hint(pos):
	#print("pos: ", pos, " hidden")
	Global.clues_discovered[pos] = true
	$HintParticles.emitting = false
	
	
func move_to(pos):
	if position.x < pos.x:
		$AnimatedSprite2D.flip_h = true
	else:
		$AnimatedSprite2D.flip_h = false
	click_position = pos
	
	
func change_position():
	if position.distance_to(click_position) > 10:
		target_position = (click_position - position).normalized()
		velocity = target_position * Global.speed
		move_and_slide()
	else:
		velocity = Vector2(0, 0)


func _on_texture_button_pressed() -> void:
	if not Global.clues_interacted["E4"]:
		$Senses.show()
		Global.hint_done.emit("Echo")
		if not Global.clues_discovered["TutorialOpenEyes"]:
			var dialogue = "res://Dialogue/50_open_eyes.tres"
			DialogueManager.start_dialogue(dialogue, 0)
			await DialogueManager.dialogue_ended
			if not Global.clues_discovered["Sight"] and $Senses.visible:
				await get_tree().create_timer(5).timeout
				if not Global.clues_discovered["Sight"] and $Senses.visible:
					give_hint("Sight")
					Global.clues_discovered["Sight"] = true
			
	
	
func _on_sprite_frame_changed():
	if Global.current_state == $StateMachine/Trot:
		if Global.current_state.name == "Trot":
			match $AnimatedSprite2D.frame:
				0: 
					play_hoofbeat()
					play_hoofbeat()
				1:
					pass
				2:
					play_hoofbeat()
					play_hoofbeat()
				3:
					pass
				4: 
					play_hoofbeat()
					play_hoofbeat()
				5: 
					pass
				6: 
					play_hoofbeat()
					play_hoofbeat()
				7:
					pass
			

func play_hoofbeat():
	$Hoofbeat.play()
