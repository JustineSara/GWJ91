extends Button

signal _select_mission(mid)

func _pressed():
	_select_mission.emit(int(get_parent().name.split("-")[1]))
