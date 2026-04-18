extends Node2D

@export_group("Kamera Limitleri")
@export var limit_left: int = 0
@export var limit_top: int = -500
@export var limit_right: int = 1500
@export var limit_bottom: int = 300 

func _ready():
	print("=========================================")
	print("🎮 DEBUG [MiniGameRoot]: Mini-Oyun Sahnesi Yüklendi!")
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	_setup_camera_limits()

func _setup_camera_limits():
	# Hiyerarşide nerede olursa olsun Camera2D'yi otomatik bulur
	var camera = find_child("Camera2D", true, false)
	if camera:
		camera.limit_left = limit_left
		camera.limit_top = limit_top
		camera.limit_right = limit_right
		camera.limit_bottom = limit_bottom
		print("🎥 DEBUG [MiniGameRoot]: Kamera limitleri başarıyla uygulandı.")
	else:
		push_error("❌ HATA: Kamera limitleri uygulanamadı. Camera2D bulunamadı!")

# Parkuru bitirince veya süre dolunca bu fonksiyonu çağıracaksın
func oyunu_bitir(kazandi_mi: bool):
	print("🛑 DEBUG [MiniGameRoot]: Mini-Oyun Kapatılıyor. Kazanma durumu: ", kazandi_mi)
	
	if kazandi_mi:
		Global.player_time += 10.0 # Ödül zamanı ver
		print("⏳ DEBUG [MiniGameRoot]: Oyuncuya 10 dakika eklendi. Yeni zaman: ", Global.player_time)
	
	# 1. Ana oyunu dondurulmuş halden çıkar
	get_tree().paused = false
	print("▶️ DEBUG [MiniGameRoot]: Oyun duraklatması (pause) kaldırıldı.")
	
	# 2. Ana karakterin (Player) kamerasını zorla geri çağır!
	get_tree().call_group("Player", "kamerayi_geri_al")
	
	# 3. Bu mini-oyun sahnesini tamamen yok et
	queue_free()
