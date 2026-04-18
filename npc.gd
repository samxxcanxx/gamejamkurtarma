extends CharacterBody2D

# ==========================================
# 🛠️ AYARLAR
# ==========================================
@export var speed: float = 250.0
@export var patrol_distance: float = 200.0
@export var minigame_scene: PackedScene
@export_group("Zaman Sistemi")
@export var kalan_zaman: int = 12

# ==========================================
# 🧠 SİSTEM DEĞİŞKENLERİ
# ==========================================
var start_x: float = 0.0
var direction: int = 1
var player_in_range: bool = false
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

enum State { WALK, IDLE }
var current_state = State.WALK
var idle_timer: float = 0.0

@onready var sprite = $AnimatedSprite2D 
@onready var interact_label = $InteractLabel # [E] Zamanı Çal
@onready var time_label = $TimeLabel         # Kalan Zaman: XX

var label_tween: Tween 

func _ready():
	start_x = global_position.x
	
	update_time_text()
	
	# OYUN BAŞLANGICI: Her iki yazıyı da tamamen şeffaf (görünmez) yap
	interact_label.modulate.a = 0.0
	interact_label.show()
	time_label.modulate.a = 0.0
	time_label.show()
	
	$Area2D.body_entered.connect(_on_body_entered)
	$Area2D.body_exited.connect(_on_body_exited)

func _physics_process(delta):
	if not is_on_floor():
		velocity.y += gravity * delta

	if current_state == State.WALK:
		handle_walking()
	elif current_state == State.IDLE:
		handle_idling(delta)

	move_and_slide()

	if player_in_range and Input.is_action_just_pressed("interact"):
		zaman_cal()

func handle_walking():
	velocity.x = direction * speed
	sprite.play("walk")
	
	sprite.flip_h = (direction == 1)
	
	var reached_limit = (direction == 1 and global_position.x > start_x + patrol_distance) or \
						(direction == -1 and global_position.x < start_x - patrol_distance) or \
						is_on_wall()
		
	if reached_limit:
		direction *= -1
		start_idle()

func handle_idling(delta):
	velocity.x = move_toward(velocity.x, 0, speed)
	sprite.play("idle")
	idle_timer -= delta
	if idle_timer <= 0:
		current_state = State.WALK

func start_idle():
	current_state = State.IDLE
	idle_timer = randf_range(1.0, 3.0)

func update_time_text():
	time_label.text = "Kalan Zaman: " + str(kalan_zaman) + " Saat"

func zaman_cal():
	if kalan_zaman > 0:
		# 1. Ana oyunu tamamen dondur (Karakter, zaman, kargalar her şey durur)
		get_tree().paused = true
		
		# 2. Mini-oyun sahnesini yarat
		if minigame_scene:
			var minigame_instance = minigame_scene.instantiate()
			
			# 3. Yaratılan sahneyi mevcut ana ekrana (Root) yapıştır
			get_tree().root.add_child(minigame_instance)
			
			kalan_zaman -= 1
			update_time_text()
		else:
			print("⚠️ HATA: NPC'nin minigame_scene boş!")
# --- ÇİFTLİ YAZI ANİMASYONU ---
func animate_label(is_showing: bool):
	if label_tween and label_tween.is_valid():
		label_tween.kill()
		
	label_tween = create_tween()
	
	# İki animasyonun aynı anda (paralel) çalışmasını sağlar
	label_tween.set_parallel(true) 
	
	var target_alpha = 1.0 if is_showing else 0.0
	
	# Hem E yazısını hem Zaman yazısını aynı anda hedef değere ulaştırır
	label_tween.tween_property(interact_label, "modulate:a", target_alpha, 0.3)
	label_tween.tween_property(time_label, "modulate:a", target_alpha, 0.3)

func _on_body_entered(body):
	if body.is_in_group("Player"):
		player_in_range = true
		animate_label(true)

func _on_body_exited(body):
	if body.is_in_group("Player"):
		player_in_range = false
		animate_label(false)
