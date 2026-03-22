extends Button

signal _pressed_withname(name)
@onready var unavailable = $unavailable

func _pressed():
	_pressed_withname.emit(name)

func is_available(isavail):
	if isavail:
		disabled = false
		unavailable.hide()
	else:
		disabled = true
		unavailable.show()
		
