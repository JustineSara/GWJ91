extends Button

signal _pressed_withname(name)

func _pressed():
	_pressed_withname.emit(name)
	
