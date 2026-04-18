extends Node2D

@export_group("Sahne Başlangıç Diyaloğu")
@export_multiline var baslangic_yazilari: Array[String] = [
	"Karakter: Sadece... 6 saatim kaldı.",
	"Karakter: Kolumdaki sayaç acımasızca geriye sayıyor. Hayatta kalmak için tek bir şansım var.",
	"Karakter: Başkalarının zamanını çalmak...",
	"Karakter: Ben bir zaman hırsızıyım ve bu lanet olası yerde hayatta kalmam gerek."
]

@export_group("Kamera Global Limitleri")
@export var limit_left: int = 0
@export var limit_top: int = -1000
@export var limit_right: int = 11300
@export var limit_bottom: int = 1500 

var player = null 

func _ready() -> void:
	# Oyuncuyu bul
	player = get_tree().get_first_node_in_group("Player")
	
	if player:
		_setup_camera_limits()
	
	# SAHNE YÜKLENDİĞİ GİBİ DİYALOĞU GÜVENLİ BİR ŞEKİLDE ÇAĞIR (call_deferred)
	if baslangic_yazilari.size() > 0:
		DialogManager.call_deferred("start_dialog", baslangic_yazilari)

func _setup_camera_limits():
	var cam = player.get_node_or_null("Camera2D")
	if cam:
		cam.limit_left = limit_left
		cam.limit_top = limit_top
		cam.limit_right = limit_right
		cam.limit_bottom = limit_bottom
