extends CharacterBody2D

# --- TEMEL AYARLAR ---
const WALK_SPEED = 80.0
const SPRINT_SPEED = 140.0
const JUMP_VELOCITY = -280.0
var gravity = 1800

# --- YENİ: ZIPLAMA KOLAYLAŞTIRICI AYARLAR ---
@export var jump_buffer_time: float = 0.15  # Tuşa bastığında ne kadar süre "hafızada" kalsın?
@export var coyote_time: float = 0.15       # Boşluğa düştükten sonra kaç saniye daha zıplayabilsin?

var jump_buffer_counter: float = 0.0
var coyote_timer: float = 0.0

@onready var animated_sprite = $AnimatedSprite2D
@onready var camera = $Camera2D 
var spawn_point: Vector2 

func _ready():
    print("🏃‍♂️ DEBUG [MiniChar]: Mini-Oyun Karakteri doğdu!")
    spawn_point = global_position 
    if camera:
        camera.make_current()

func _physics_process(delta):
    # 1. YERÇEKİMİ VE COYOTE TIMER
    if not is_on_floor():
        velocity.y += gravity * delta
        coyote_timer -= delta # Havadaysak süreyi azalt
    else:
        coyote_timer = coyote_time # Yerdeysek süreyi tazele

    # 2. JUMP BUFFER KONTROLÜ
    if Input.is_action_just_pressed("jump"):
        jump_buffer_counter = jump_buffer_time # Tuşa basıldı, hafızaya al
    else:
        jump_buffer_counter -= delta # Süreyi azalt

    # 3. ZIPLAMA MANTIĞI (GÜNCELLENDİ)
    # Eğer tuş hafızadaysa (buffer > 0) VE hala zıplama hakkımız varsa (coyote > 0)
    if jump_buffer_counter > 0 and coyote_timer > 0:
        velocity.y = JUMP_VELOCITY
        jump_buffer_counter = 0 # Zıplama gerçekleşti, buffer'ı sıfırla
        coyote_timer = 0        # Havada ikinci kez zıplamayı önlemek için sıfırla

    # 4. HIZ BELİRLEME
    var current_speed = WALK_SPEED 
    if Input.is_action_pressed("sprint"): 
        current_speed = SPRINT_SPEED

    # 5. HAREKET VE YÜZÜNÜ DÖNME
    var direction = Input.get_axis("left", "right")
    if direction:
        velocity.x = direction * current_speed
        animated_sprite.flip_h = (direction < 0)
    else:
        velocity.x = move_toward(velocity.x, 0, current_speed)

    move_and_slide()

    # 6. ANİMASYONLAR
    _handle_animations(direction)

func _handle_animations(direction):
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

func _on_death_zone_body_entered(body):
    if body == self:
        global_position = spawn_point 
        velocity = Vector2.ZERO 
        print("💀 DEBUG [MiniChar]: Karakter düştü, başa sarıldı!")
