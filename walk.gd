extends PlayerBase

func enter():
	anim.play("walk")
	print("walk")


func update(delta):
	check_switch_state()

func physics_update(delta):
	if player.direction.x:
		player.velocity.x = player.speed * player.direction.x
		if player.direction.x > 0:
			player.get_node("Sprite2D").flip_h = false
		elif player.direction.x < 0:
			player.get_node("Sprite2D").flip_h = true
	player.move_and_slide()


func exit():
	pass
	
func check_switch_state():
	if !player.direction:
		state_machine.change_state("idle")
