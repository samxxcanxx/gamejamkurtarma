extends CanvasLayer

@onready var time_label = $Control/Label

func _process(delta):
	# Diyalog açıkken zaman dursun istersen bu kontrolü ekle
	if not DialogManager.is_dialog_active:
		Global.player_time -= delta / 60.0 # Gerçek saniyeyi oyun dakikasına çevirir
	
	update_ui()

func update_ui():
	var hours = int(Global.player_time / 60)
	var minutes = int(Global.player_time) % 60
	# Saati 00:00 formatında yazdırır
	time_label.text = "%02d:%02d" % [hours, minutes]
	
	# Zaman biterse yapılacaklar
	if Global.player_time <= 0:
		get_tree().change_scene_to_file("res://Scenes/GameOver.tscn")
