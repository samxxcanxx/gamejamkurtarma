extends AnimatableBody2D

# --- AYARLAR (GÜNCELLENDİ) ---
@export var titreme_suresi: float = 0.3  # İstediğin gibi 0.3 saniye yapıldı
@export var dusme_hizi: float = 400.0   
@export var yenilenme_suresi: float = 2.0 

# --- SİSTEM DEĞİŞKENLERİ ---
var is_shaking: bool = false
var is_falling: bool = false
var baslangic_pozisyonu: Vector2
var frame_counter: int = 0 # Titreme hızını yavaşlatmak için sayaç

@onready var sprite = $Sprite2D
@onready var kati_zemin = $CollisionShape2D
@onready var tetikleyici = $Tetikleyici

func _ready():
	baslangic_pozisyonu = global_position
	tetikleyici.body_entered.connect(_on_oyuncu_basti)

func _physics_process(delta):
	if is_shaking:
		frame_counter += 1
		# Titremeyi "yavaşlatmak" için sadece her 2 karede bir pozisyon değiştir
		if frame_counter % 2 == 0:
			# Değerleri -1 ve 1 arasına çekerek "olduğu yerde" titreme sağladık
			sprite.position = Vector2(randf_range(-1, 1), randf_range(-1, 1))
	elif is_falling:
		global_position.y += dusme_hizi * delta

func _on_oyuncu_basti(body):
	if body.is_in_group("Player") and not is_shaking and not is_falling:
		krilma_sekansini_baslat()

func krilma_sekansini_baslat():
	is_shaking = true
	frame_counter = 0 # Sayaç sıfırlandı
	
	# 0.3 saniye bekleme (titreme süresi)
	await get_tree().create_timer(titreme_suresi).timeout
	
	is_shaking = false
	sprite.position = Vector2.ZERO 
	
	is_falling = true
	kati_zemin.set_deferred("disabled", true)
	
	await get_tree().create_timer(yenilenme_suresi).timeout
	platformu_yenile()

func platformu_yenile():
	is_falling = false
	global_position = baslangic_pozisyonu
	kati_zemin.set_deferred("disabled", false)
