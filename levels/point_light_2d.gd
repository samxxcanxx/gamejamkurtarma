extends PointLight2D

# Ayarlar
@export var min_scale: float = 3.2  # En küçük ışık boyutu
@export var max_scale: float = 4.0  # En büyük ışık boyutu
@export var speed: float = 1.0      # Değişim hızı

func _process(delta):
	# Zamanla (Time) sinüs dalgası oluşturarak pürüzsüz bir git-gel yapıyoruz
	# sin() fonksiyonu -1 ile 1 arasında değer üretir.
	# Bunu 0 ile 1 arasına çekip (mapleyip) scale değerine uyguluyoruz.
	
	var time = Time.get_ticks_msec() / 1000.0 # Saniye cinsinden zaman
	var wave = (sin(time * speed) + 1.0) / 2.0 # 0.0 ile 1.0 arası bir değer
	
	# Hesaplanan değeri min ve max arasında yumuşakça gezdir
	texture_scale = lerp(min_scale, max_scale, wave)
