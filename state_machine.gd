class_name StateMachine
extends Node

@export var player: CharacterBody2D
@export var animation_player: AnimationPlayer
@export var initial_state: PlayerBase # Yazım düzeltildi

var current_state: PlayerBase
var states = {}

func _ready() -> void:
	# Önce düğümün tamamen hazır olduğundan emin olalım
	await owner.ready 
	
	for child in get_children():
		if child is PlayerBase:
			# İsimleri snake_case yaparak sözlüğe ekle
			var state_name = child.name.to_snake_case()
			states[state_name] = child
			
			# Bağımlılıkları aktar
			child.state_machine = self
			child.player = player
			child.anim = animation_player
	
	# İLK DURUMU BAŞLAT (Bu kısım eksikti)
	if initial_state:
		current_state = initial_state
		current_state.enter()
	elif get_child_count() > 0:
		# Eğer export ile seçilmemişse ilk çocuğu varsayılan yap
		current_state = get_child(0)
		current_state.enter()

func _process(delta: float) -> void:
	if current_state:
		current_state.update(delta)

func _physics_process(delta: float) -> void:
	if current_state:
		current_state.physics_update(delta)

func change_state(new_state_name: String):
	# Gelen string'i de snake_case'e çevir ki sözlükle eşleşsin
	var target_state_name = new_state_name.to_snake_case()
	
	if not states.has(target_state_name):
		push_error("StateMachine: " + target_state_name + " adında bir state bulunamadı!")
		return
		
	var new_state = states[target_state_name]
	
	if current_state == new_state:
		return
		
	if current_state:
		current_state.exit()
	
	current_state = new_state
	current_state.enter()
