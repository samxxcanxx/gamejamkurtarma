extends CanvasLayer

@onready var panel = $Panel
@onready var text_label = $Panel/RichTextLabel
@onready var continue_label = $Panel/ContinueLabel
@onready var typing_sound = $AudioStreamPlayer 

var dialog_lines: Array[String] = []
var current_line_index: int = 0
var is_dialog_active: bool = false
var is_typing: bool = false 

var type_timer: Timer 

func _ready():
	panel.hide()
	continue_label.hide()
	text_label.visible_characters = 0 
	
	type_timer = Timer.new()
	type_timer.wait_time = 0.04
	type_timer.timeout.connect(_on_type_timer_timeout)
	add_child(type_timer)

func start_dialog(lines: Array[String]):
	if is_dialog_active or lines.size() == 0:
		return
		
	dialog_lines = lines
	current_line_index = 0
	is_dialog_active = true
	
	panel.show()
	show_text()

func show_text():
	is_typing = true
	continue_label.hide()
	
	text_label.text = dialog_lines[current_line_index]
	text_label.visible_characters = 0 
	
	type_timer.start()

func _on_type_timer_timeout():
	var max_chars = text_label.get_parsed_text().length()
	
	if text_label.visible_characters < max_chars:
		text_label.visible_characters += 1
		if typing_sound and typing_sound.stream:
			typing_sound.pitch_scale = randf_range(0.9, 1.1)
			typing_sound.play()
	else:
		type_timer.stop()
		_on_typing_finished()

func _on_typing_finished():
	is_typing = false
	text_label.visible_characters = -1 
	
	continue_label.modulate.a = 0.0 
	continue_label.position.y += 10 
	continue_label.show()
	
	var tween = create_tween().set_parallel(true)
	tween.tween_property(continue_label, "modulate:a", 1.0, 0.4)
	tween.tween_property(continue_label, "position:y", continue_label.position.y - 10, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _input(event):
	if not is_dialog_active:
		return
		
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		
		if is_typing:
			type_timer.stop()
			_on_typing_finished()
		else:
			current_line_index += 1
			if current_line_index < dialog_lines.size():
				show_text()
			else:
				end_dialog()

func end_dialog():
	is_dialog_active = false
	panel.hide()
	continue_label.hide()
	text_label.text = ""
	
	if type_timer:
		type_timer.stop()
