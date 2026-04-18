extends CharacterBody2D

const WALK_SPEED = 600.0
const SPRINT_SPEED = 1400.0
const JUMP_VELOCITY = -600.0

var gravity = 1800

@onready var animated_sprite = $AnimatedSprite2D

func _physics_process(delta):
	# 🛑 1. DİYALOG KONTROLÜ (KİLİT)
	if DialogManager.is_dialog_active:
		if not is_on_floor():
			velocity.y += gravity * delta
		
		velocity.x = move_toward(velocity.x, 0, 500)
		if animated_sprite.animation != "idle":
			animated_sprite.play("idle")
		
		move_and_slide()
		return # Bu satır okunduğunda aşağıdaki hiçbir yürüme kodu çalışmaz.

	# 🏃‍♂️ 2. NORMAL HAREKET (Diyalog bitince burası çalışır)
	if not is_on_floor():
		velocity.y += gravity * delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var current_speed = WALK_SPEED 
	if Input.is_action_pressed("sprint"): 
		current_speed = SPRINT_SPEED

	var direction = Input.get_axis("left", "right")
	
	if direction:
		velocity.x = direction * current_speed
		if direction > 0:
			animated_sprite.flip_h = false
		elif direction < 0:
			animated_sprite.flip_h = true 
	else:
		velocity.x = move_toward(velocity.x, 0, current_speed)

	move_and_slide()

	# 🎭 3. ANİMASYONLAR
	if not is_on_floor():
		animated_sprite.play("jump")
	else:
		if direction == 0:
			animated_sprite.play("idle")
		else:
			animated_sprite.play("walk")
			
	if is_on_floor() and direction != 0 and Input.is_action_pressed("sprint"):
		animated_sprite.speed_scale = 1.8 
	else:
		animated_sprite.speed_scale = 1.0
