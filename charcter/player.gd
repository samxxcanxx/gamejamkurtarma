extends CharacterBody2D

const WALK_SPEED = 600.0
const SPRINT_SPEED = 1400.0
const JUMP_VELOCITY = -600.0
var gravity = 1800

@onready var animated_sprite = $AnimatedSprite2D
# SESLERİ BURAYA EKLİYORUZ (Node isimlerin JumpSound ve WalkSound ise)
@onready var jump_sfx = $JumpSound
@onready var walk_sfx = $WalkSound

func _physics_process(delta):
	# 🛑 1. DİYALOG KONTROLÜ
	if DialogManager.is_dialog_active:
		if not is_on_floor():
			velocity.y += gravity * delta
		velocity.x = move_toward(velocity.x, 0, 500)
		if animated_sprite.animation != "idle":
			animated_sprite.play("idle")
		if walk_sfx.playing: walk_sfx.stop() # Diyalogda ses dursun
		move_and_slide()
		return

	# 🏃‍♂️ 2. NORMAL HAREKET
	if not is_on_floor():
		velocity.y += gravity * delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		jump_sfx.play() # ZIPLAMA SESİ ÇALIŞMALI

	var current_speed = WALK_SPEED 
	if Input.is_action_pressed("sprint"): 
		current_speed = SPRINT_SPEED

	var direction = Input.get_axis("left", "right")
	
	if direction:
		velocity.x = direction * current_speed
		animated_sprite.flip_h = direction < 0
	else:
		velocity.x = move_toward(velocity.x, 0, current_speed)

	move_and_slide()

	# 🎭 3. ANİMASYONLAR VE YÜRÜME SESİ
	if not is_on_floor():
		animated_sprite.play("jump")
		if walk_sfx.playing: walk_sfx.stop()
	else:
		if direction == 0:
			animated_sprite.play("idle")
			if walk_sfx.playing: walk_sfx.stop()
		else:
			animated_sprite.play("walk")
			# YÜRÜME SESİ BURADA TETİKLENİR
			if not walk_sfx.playing:
				walk_sfx.play()
			
	# Sprint hız ölçeklendirmesi
	if is_on_floor() and direction != 0 and Input.is_action_pressed("sprint"):
		animated_sprite.speed_scale = 1.8 
		walk_sfx.pitch_scale = 1.3
	else:
		animated_sprite.speed_scale = 1.0
		walk_sfx.pitch_scale = 1.0
