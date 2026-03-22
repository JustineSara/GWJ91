extends Node2D

signal dayends
signal _change_info(info, value)
signal _to_char_manager(dowhat, data)

@onready var button_end_day = $Button
@onready var centralpanel = $"Node2D-centralpanel"
@onready var missions = $"../Node2D-Missions"
var completed_missions = []
@onready var mission_result_model = $"Node2D-centralpanel/VScrollBar/HBoxContainer/MissionResult-model"
@onready var centralpanel_container = $"Node2D-centralpanel/VScrollBar/HBoxContainer"
var cm_visual_nodes = []
@onready var characters = $"../Node2D-Characters"

var day_n = 1
var max_days = 10
signal _game_ends
@onready var counter = $"Node2D-counter/Label"


func _ready():
	button_end_day.pressed.connect(_ending_day)
	missions.end_of_day_missions.connect(get_completed_missions)
	mission_result_model.hide()
	_to_char_manager.connect(characters._receive_command)
	mission_result_model.get_node("Button-check")._ok_mission.connect(ok_mission)
	update_counter()


func _ending_day():
	dayends.emit()

func _receive_command(dowhat, data):
	match dowhat:
		"central-show":
			centralpanel.visible = data
			button_end_day.visible = !data
		"inc_day":
			day_n += 1
			if day_n > max_days:
				_game_ends.emit()
			else :
				update_counter()
		_ :
			print("!! Unknown command ", dowhat, " sent to days !")

func update_counter():
	counter.text = "day " + str(day_n) +" /10"

func get_completed_missions(cm):
	if completed_missions.size() == 0:
		completed_missions = cm
		update_visual()
	else:
		print("!! received new completed missions while previous list is not empty")
		print("/t/tcurrent list: ", completed_missions)
		print("/t/tnew list: ", cm)

func create_mission_node():
	var icm = cm_visual_nodes.size()
	var nnode = mission_result_model.duplicate()
	nnode.name = "mission-"+str(icm)
	centralpanel_container.add_child(nnode)
	cm_visual_nodes.append(centralpanel_container.get_node("mission-"+str(icm)))
	cm_visual_nodes[icm].get_node("Button-check")._ok_mission.connect(ok_mission)
	cm_visual_nodes[icm].hide()

func update_visual():
	
	var N_cm = completed_missions.size()
	var N_nodes = cm_visual_nodes.size()
	for icm in range(max(N_cm, N_nodes)):
		if icm >= N_cm:
			cm_visual_nodes[icm].hide()
			continue
		
		if icm >= N_nodes:
			create_mission_node()
		
		var cm = completed_missions[icm]
		
		cm_visual_nodes[icm].get_node("MissionContainer/CharName").text = cm["character"]["name"]
		cm_visual_nodes[icm].get_node("MissionContainer/CharStats").text = "Speed {speed}\nCharm {charm}\nGeek {geek}".format(cm["character"])
		cm_visual_nodes[icm].get_node("MissionContainer/MissionName").text = cm["name"]
		if "details" in cm:
			cm_visual_nodes[icm].get_node("MissionContainer/MissionDetail").text = cm["details"]
			cm_visual_nodes[icm].get_node("MissionContainer/MissionDetail").show()
		else:
			cm_visual_nodes[icm].get_node("MissionContainer/MissionDetail").hide()
		cm_visual_nodes[icm].get_node("MissionContainer/MissionParam/Time").text = str(cm["time"])
		for i in range(3):
			if i < cm["risk"]:
				cm_visual_nodes[icm].get_node("MissionContainer/MissionParam/risk"+str(i+1)).show()
			else:
				cm_visual_nodes[icm].get_node("MissionContainer/MissionParam/risk"+str(i+1)).hide()
			if i < cm["reward"]:
				cm_visual_nodes[icm].get_node("MissionContainer/MissionParam/reward"+str(i+1)).show()
			else:
				cm_visual_nodes[icm].get_node("MissionContainer/MissionParam/reward"+str(i+1)).hide()
		if cm["success"]:
			cm_visual_nodes[icm].get_node("MissionContainer/success-failure").text = "success :)"
		else:
			cm_visual_nodes[icm].get_node("MissionContainer/success-failure").text = "failure :("
		cm_visual_nodes[icm].get_node("MissionContainer/Gain/gain").text = str(cm["gain"])
		cm_visual_nodes[icm].get_node("MissionContainer/Danger/risk").text = str(cm["add_risk"])
		cm_visual_nodes[icm].get_node("MissionContainer/quoteby").text = cm["character"]["name"] + " says:"
		cm_visual_nodes[icm].get_node("MissionContainer/quote").text = cm["quote"]
		cm_visual_nodes[icm].show()
		

func ok_mission_send_info(m):
	_change_info.emit("money", m["gain"])
	_change_info.emit("danger", m["add_risk"])
	if m["char_leaves"]:
		print("character ", m["character"]["name"], " leaves :'(")
		_to_char_manager.emit("char_delete", m["character"]["name"])
	else:
		_to_char_manager.emit("char_backhome", m["character"]["name"])

func ok_mission(mid):
	var m = completed_missions.pop_at(mid)
	ok_mission_send_info(m)
	if completed_missions.size()==0:
		_change_info.emit("day",1)
	update_visual()

func ok_all_missions():
	for mid in range(completed_missions.size()):
		ok_mission_send_info(completed_missions[mid])
	completed_missions = []
	update_visual()
	_change_info.emit("day",1)
