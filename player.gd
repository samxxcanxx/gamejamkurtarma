extends CharacterBody2D

# Hız değerlerini ayırıyoruz
const WALK_SPEED = 600.0
const SPRINT_SPEED = 1400.0
const JUMP_VELOCITY = -600.0

# Proje ayarlarından varsayılan yerçekimi değerini çekiyoruz
var gravity = 1800

# AnimatedSprite2D düğümünü koda bağlıyoruz
@onready var animated_sprite = $AnimatedSprite2D

func _physics_process(delta):
	if DialogManager.is_dialog_active:
		# Yerçekimini uygulamaya devam et (havadayken konuşma başlarsa havada asılı kalmasın)
		if not is_on_floor():
			velocity.y += gravity * delta
			
		# Yatay hızı sıfırla ve durma animasyonunu oynat
		velocity.x = move_toward(velocity.x, 0, WALK_SPEED)
		$AnimatedSprite2D.play("idle")
		move_and_slide()
		
		return
	# 1. YERÇEKİMİ
	if not is_on_floor():
		velocity.y += gravity * delta

	# 2. ZIPLAMA
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# 3. HIZ BELİRLEME
	var current_speed = WALK_SPEED 
	
	if Input.is_action_pressed("sprint"): 
		current_speed = SPRINT_SPEED

	# 4. HAREKET VE YÜZÜNÜ DÖNME
	var direction = Input.get_axis("left", "right")
	
	if direction:
		velocity.x = direction * current_speed
		
		if direction > 0:
			animated_sprite.flip_h = false # Sağa bak
		elif direction < 0:
			animated_sprite.flip_h = true  # Sola bak
	else:
		velocity.x = move_toward(velocity.x, 0, current_speed)

	# 5. HESAPLANAN HAREKETİ UYGULA
	move_and_slide()

	# 6. ANİMASYONLARI KONTROL ETME
	if not is_on_floor():
		animated_sprite.play("jump")
	else:
		if direction == 0:
			animated_sprite.play("idle")
		else:
			animated_sprite.play("walk") # Artık sadece walk var
			
	# 7. ANİMASYON HIZINI AYARLAMA (Cila)
	# Eğer karakter yerdeyse, hareket ediyorsa ve sprint tuşuna basılıyorsa:
	if is_on_floor() and direction != 0 and Input.is_action_pressed("sprint"):
		# Animasyonu normalinden daha hızlı oynat
		animated_sprite.speed_scale = 1.8 
	else:
		# Sprint bırakıldığında veya durduğunda hızı normale (1.0) döndür
		animated_sprite.speed_scale = 1.0
