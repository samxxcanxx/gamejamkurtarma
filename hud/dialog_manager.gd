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
	print("\n=========================================")
	print("🛠️ DEBUG: start_dialog() ÇAĞRILDI!")
	print("Gelen Cümle Sayısı: ", lines.size())
	print("Şu an diyalog aktif mi?: ", is_dialog_active)
	
	if is_dialog_active or lines.size() == 0:
		print("⚠️ DEBUG: Diyalog zaten açık veya liste boş, iptal ediliyor.")
		return
		
	dialog_lines = lines
	current_line_index = 0
	is_dialog_active = true
	
	panel.show()
	show_text()

func show_text():
	print("📝 DEBUG: Ekrana yazdırılan satır indexi: ", current_line_index)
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
	
	# --- [E] DEVAM ET YAZISI ANİMASYONU ---
	continue_label.modulate.a = 0.0 # Önce şeffaf yap
	continue_label.position.y += 10 # 10 piksel aşağı kaydır
	continue_label.show()
	
	var tween = create_tween().set_parallel(true)
	# Hem görünür yap hem de eski yerine (yukarı) taşı
	tween.tween_property(continue_label, "modulate:a", 1.0, 0.4)
	tween.tween_property(continue_label, "position:y", continue_label.position.y - 10, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _input(event):
	if not is_dialog_active:
		return
		
	if event.is_action_pressed("interact"):
		print("🔘 DEBUG: [E] Tuşuna basıldı! (Şu an yazılıyor mu? = ", is_typing, ")")
		
		# 🚨 ÇÖZÜM BURADA: E tuşuna basıldığını Godot'ya bildir ki bu tuşu NPC'ye veya başka yere göndermesin!
		get_viewport().set_input_as_handled()
		
		if is_typing:
			print("⏭️ DEBUG: Yazı hızlıca atlandı.")
			type_timer.stop()
			_on_typing_finished()
		else:
			current_line_index += 1
			print("➡️ DEBUG: Sonraki satıra geçiliyor. Yeni index: ", current_line_index)
			
			if current_line_index < dialog_lines.size():
				show_text()
			else:
				print("🛑 DEBUG: Diyalog bitti, kapatılıyor.")
				end_dialog()

func end_dialog():
	print("=========================================\n")
	is_dialog_active = false
	panel.hide()
	continue_label.hide()
	text_label.text = ""
