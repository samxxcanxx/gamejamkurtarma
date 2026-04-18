extends CharacterBody2D

const WALK_SPEED = 600.0
const SPRINT_SPEED = 1400.0
const JUMP_VELOCITY = -600.0
var gravity = 1800

@onready var animated_sprite = $AnimatedSprite2D
@onready var walk_sfx = $WalkSound
@onready var jump_sfx = $JumpSound

func _physics_process(delta):
	# 🛑 1. DİYALOG KONTROLÜ
	# Eğer karakter hareket etmiyorsa muhtemelen buradaki return yüzündendir.
	if DialogManager.is_dialog_active:
		if not is_on_floor():
			velocity.y += gravity * delta
		velocity.x = 0
		animated_sprite.play("idle")
		if walk_sfx.playing: walk_sfx.stop()
		move_and_slide()
		return

	# 🏃‍♂️ 2. YERÇEKİMİ VE ZIPLAMA
	if not is_on_floor():
		velocity.y += gravity * delta
	
	if is_on_floor() and Input.is_action_just_pressed("jump"):
		velocity.y = JUMP_VELOCITY
		jump_sfx.play()

	# 👟 3. HAREKET GİRDİSİ
	var direction = Input.get_axis("left", "right")
	var current_speed = SPRINT_SPEED if Input.is_action_pressed("sprint") else WALK_SPEED

	if direction:
		velocity.x = direction * current_speed
		animated_sprite.flip_h = direction < 0
	else:
		velocity.x = move_toward(velocity.x, 0, current_speed)

	move_and_slide()

	# 🎭 4. ANİMASYON VE SES YÖNETİMİ
	_handle_effects(direction)

func _handle_effects(direction):
	if not is_on_floor():
		animated_sprite.play("jump")
		if walk_sfx.playing: walk_sfx.stop()
	else:
		if direction != 0:
			animated_sprite.play("walk")
			
			# Yürüme sesi kontrolü
			if not walk_sfx.playing:
				walk_sfx.play()
			
			# Sprint durumunda hız ve ses perdesi
			if Input.is_action_pressed("sprint"):
				animated_sprite.speed_scale = 1.8
				walk_sfx.pitch_scale = 1.3
			else:
				animated_sprite.speed_scale = 1.0
				walk_sfx.pitch_scale = 1.0
		else:
			animated_sprite.play("idle")
			if walk_sfx.playing: walk_sfx.stop()
