extends Button

signal _select_character(cname)

func _pressed():
	_select_character.emit(get_parent().name)
