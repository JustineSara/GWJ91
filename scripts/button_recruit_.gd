extends Button

signal recruit_choice(i)
@export var id:int

func _pressed():
	recruit_choice.emit(id)
