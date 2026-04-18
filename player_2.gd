extends CharacterBody2D


const speed := 30.0
const jump_velocity = -400.0
const gravity:float = 98.1
var direction



func _input(event: InputEvent) -> void:
	pass




func _physics_process(delta: float) -> void:
	self.velocity.y = gravity
	
	var x_input = Input.get_axis("Left","Right")
	direction = Vector2(x_input,0)
	
	move_and_slide()
