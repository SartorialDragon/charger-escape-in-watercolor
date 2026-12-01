extends Node


# Tutorial: https://codingquests.io/blog/godot-4-dialogue-system-tutorial

signal dialogue_started(file: NodePath, type: int)
signal line_displayed(line: DialogueLine)
signal dialogue_ended
signal error_dialogue_started(file: NodePath, type: int)


var current_data: DialogueData
var current_line: DialogueLine
var is_active: bool = false
var voice_is_active: bool = false



func start_dialogue(file: NodePath, type: int) -> void:
	if ResourceLoader.exists(file):
		current_data = ResourceLoader.load(file)
	else:
		current_data = ResourceLoader.load("res://Dialogue/00_dialogue_missing.tres")
	is_active = true
	match type:
		0:
			dialogue_started.emit(current_data, type)
		1:
			error_dialogue_started.emit(current_data, type)
	_show_line(current_data.start_id, type)
	

func _show_line(line_id: String, type: int) -> void:
	current_line = current_data.get_line(line_id)
	if current_line == null:
		end_dialogue()
		return
	line_displayed.emit(current_line, type)
		

func advance() -> void:
	var type = 0 # only regular dialogue has advance
	# Called when player clicks to continue (no choices)
	if current_line and current_line.next_id != "":
		_show_line(current_line.next_id, type)
	else:
		end_dialogue()
		
		
func end_dialogue() -> void:
	var type = 0 # this only gets called for regular dialogue
	is_active = false
	current_data = null
	current_line = null
	dialogue_ended.emit(current_data, type)
