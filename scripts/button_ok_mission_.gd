extends Button

signal _ok_mission(mid)

func _pressed():
	var mid = int(get_parent().name.split("-")[1])
	print("ok mission: ", get_parent().name.split("-")[1])
	_ok_mission.emit(mid)
