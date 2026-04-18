extends PlayerBase

func enter():
	anim.play("idle")


func update(delta):
	check_switch_state()

func physics_update(delta):
	pass
	


func exit():
	pass
	
func check_switch_state():
	if player.direction:
		state_machine.change_state("walk")
