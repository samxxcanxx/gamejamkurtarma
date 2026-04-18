extends CanvasLayer

@onready var control_node = $Control
@onready var time_label = $Control/TimeLabel
@onready var minute_sound = $MinuteSound 

var hud_visible = false
var last_reported_hour: int = -1 

func _ready():
	control_node.modulate.a = 0.0
	control_node.hide() # Başlangıçta garanti olarak gizle
	last_reported_hour = int(Global.player_time / 60)

func _process(delta):
	# Diyalog aktifse zamanı durdur
	if DialogManager.is_dialog_active:
		return 

	# Zamanı geriye say (1 saniye = 1 oyun dakikası)
	Global.player_time -= delta 
	var current_hour = int(Global.player_time / 60)
	
	# Saat başı değişimini kontrol et
	if current_hour != last_reported_hour:
		if current_hour < last_reported_hour:
			_play_triple_tick() 
		last_reported_hour = current_hour

	update_ui()
	
	# 🚨 SİLİNEN SATIRLAR EKLENDİ: Diyalog bittiyse ve HUD gizliyse ekrana getir!
	if not hud_visible:
		show_hud_animated()

func _play_triple_tick():
	print("⏰ DEBUG: Saat değişti! 3 tık serisi başlıyor.")
	for i in range(3):
		if minute_sound and minute_sound.stream:
			minute_sound.play()
			# Her tıkta sesin tonunu hafifçe değiştir
			minute_sound.pitch_scale = 1.0 + (i * 0.1) 
		
		# Sonraki tıka geçmeden önce tam 1 saniye bekle
		await get_tree().create_timer(1.0).timeout

func update_ui():
	var hours = int(Global.player_time / 60)
	var minutes = int(Global.player_time) % 60
	time_label.text = "%02d:%02d" % [hours, minutes]

func show_hud_animated():
	hud_visible = true
	control_node.show() 
	
	var tween = create_tween().set_parallel(true)
	tween.tween_property(control_node, "modulate:a", 1.0, 0.8)
	control_node.position.y = -20
	tween.tween_property(control_node, "position:y", 0, 0.5).set_ease(Tween.EASE_OUT)
