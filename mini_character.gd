extends CharacterBody2D

const WALK_SPEED = 100.0
const SPRINT_SPEED = 160.0
const JUMP_VELOCITY = -300.0

var gravity = 1800

@onready var animated_sprite = $AnimatedSprite2D
@onready var camera = $Camera2D # Kamerayı koda bağlayıp güvenceye alıyoruz
var spawn_point: Vector2 # 1. EKLENEN: Başlangıç noktasını tutacak değişken

func _ready():
    print("🏃‍♂️ DEBUG [MiniChar]: Mini-Oyun Karakteri doğdu!")
    
    # 2. EKLENEN: Karakterin sahneye ilk konduğu yeri kaydet
    spawn_point = global_position 
    print("📍 DEBUG [MiniChar]: Checkpoint (Kayıt Noktası) ayarlandı: ", spawn_point)
    
    if camera:
        camera.make_current()
    else:
        push_error("❌ HATA [MiniChar]: Camera2D bulunamadı!")

func _physics_process(delta):
    # DİYALOG KONTROLÜNÜ TAMAMEN SİLDİK, BURASI MİNİ-OYUN!
    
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
            animated_sprite.flip_h = false 
        elif direction < 0:
            animated_sprite.flip_h = true  
    else:
        velocity.x = move_toward(velocity.x, 0, current_speed)

    move_and_slide()

    # 5. ANİMASYONLARI KONTROL ETME
    if not is_on_floor():
        animated_sprite.play("jump")
    else:
        if direction == 0:
            animated_sprite.play("idle")
        else:
            animated_sprite.play("walk") 
            
    # 6. ANİMASYON HIZINI AYARLAMA
    if is_on_floor() and direction != 0 and Input.is_action_pressed("sprint"):
        animated_sprite.speed_scale = 1.8 
    else:
        animated_sprite.speed_scale = 1.0
func _on_death_zone_body_entered(body):
    if body == self: # Çarpan şey MiniChar'ın kendisiyse
        global_position = spawn_point # Başa ışınla
        velocity = Vector2.ZERO # Düşme hızını sıfırla (yoksa ışınlandığı gibi saniyesinde yere çakılır)
        print("💀 DEBUG [MiniChar]: Karakter düştü, başa sarıldı!")
