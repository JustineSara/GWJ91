extends Node2D

var mission_data = {
	"00":{"name":"Pickpocket @ market", "time":1, "risk":1, "reward":1, "cd":0, "type":"pickpocket"},
	"01":{"name":"Pickpocket @ theatre", "time":1, "risk":1, "reward":2, "cd":0, "type":"pickpocket"},
	"02":{"name":"Pickpocket @ metro", "time":1, "risk":1, "reward":2, "cd":0, "type":"pickpocket"},
	"03":{"name":"Pickpocket @ mall", "time":1, "risk":2, "reward":2, "cd":0, "type":"pickpocket"},
	"04":{"name":"Rob the bakery", "time":1, "risk":2, "reward":2, "cd":8, "type":"robbery"},
	"05":{"name":"Rob the laundromat", "time":1, "risk":3, "reward":2, "cd":8, "type":"robbery"},
	"06":{"name":"Rob the grocery store", "time":1, "risk":2, "reward":2, "cd":8, "type":"robbery"},
	"07":{"name":"Rob the brothel", "time":3, "risk":3, "reward":3, "cd":8, "type":"robbery"},
	"08":{"name":"Rob the jeweller", "time":4, "risk":3, "reward":3, "cd":8, "type":"robbery"},
	"09":{"name":"Blackmail Milon", "details": "the baker's apprentice","time":1, "risk":1, "reward":1, "cd":3, "type":"blackmail"},
	"10":{"name":"Blackmail Ralista", "details":"a lady of the night", "time":3, "risk":1, "reward":2, "cd":3, "type":"blackmail"},
	"11":{"name":"Blackmail Maja", "details":"sister of mafia boss", "time":4, "risk":1, "reward":3, "cd":3, "type":"blackmail"},
	}
var to_be_discovered_missions = {}
var available_missions = {}
var in_progress_missions = {}
var in_cd_missions = {} 

var available_characters = {}

var selected_mission
var selected_character

var show_list = false
signal show_mission_list(fromwho,doshow)
var sidepanel_nodes = []

var show_central = false
signal show_mission_start(fromwho,doshow)

signal char_and_mission(what, data)

signal end_of_day_missions(finished_missions)

# nodes that are missions
@onready var sidepanel = $"Node2D-sidepanel"
@onready var sidepanel_container = $"Node2D-sidepanel/ScrollContainer/VBoxContainer"
@onready var sidepanel_model = $"Node2D-sidepanel/ScrollContainer/VBoxContainer/Missions-model"
@onready var sidepanel_nomissions = $"Node2D-sidepanel/ScrollContainer/VBoxContainer/Label-nomissions"
@onready var counter_label = $"Node2D-counter/Label"
@onready var centralpanel = $"Node2D-centralpanel"
@onready var mission_ref = $"Node2D-centralpanel/VScrollBar/MissionContainer/mission-ref"
@onready var centralpanel_mission_container = $"Node2D-centralpanel/VScrollBar/MissionContainer"
@onready var centralpanel_character_container = $"Node2D-centralpanel/VScrollBar2/CharacterContainer"
@onready var char_model = $"Node2D-centralpanel/VScrollBar2/CharacterContainer/char-ref"


# nodes to exchange info
@onready var characters = $"../Node2D-Characters"


func _ready():
	sidepanel_model.hide()
	do_side_panel()
	
	_ready_missions()
	for mid in mission_data:
		if mission_data[mid]["type"] == "pickpocket":
			available_missions[mid] = mission_data[mid].duplicate()
		else :
			to_be_discovered_missions[mid] = mission_data[mid].duplicate()
	discover_x_missions(2)
	centralpanel_update_available_missions()
	
	update_counter()
	
	characters.share_character_data.connect(_update_char_data)
	char_and_mission.connect(characters._receive_command)
	char_model.hide()

func _ready_missions():
	mission_ref.hide()
	for mid in mission_data:
		var d = mission_data[mid]
		var nnode = mission_ref.duplicate()
		nnode.name = "mission-"+mid
		nnode.get_node("VBoxContainer/Name").text = d["name"]
		if "details" in d:
			nnode.get_node("VBoxContainer/Detail").text = d["details"]
			nnode.get_node("VBoxContainer/Detail").show()
		else:
			nnode.get_node("VBoxContainer/Detail").hide()
		nnode.get_node("Time").text = str(d["time"])
		for i in range(3):
			if i < d["risk"]:
				nnode.get_node("risk"+str(i+1)).show()
			else:
				nnode.get_node("risk"+str(i+1)).hide()
			if i < d["reward"]:
				nnode.get_node("reward"+str(i+1)).show()
			else:
				nnode.get_node("reward"+str(i+1)).hide()
		centralpanel_mission_container.add_child(nnode)
		d["central_panel_node"] = centralpanel_mission_container.get_node("mission-"+mid)
		d["central_panel_node"].get_node("Button")._select_mission.connect(_select_mission)


func show_hide_mission_list():
	show_list = not show_list
	show_mission_list.emit("missionlist", show_list)

func show_hide_mission_start():
	show_central = not show_central
	show_mission_start.emit("missions", show_central)


func _receive_command(dowhat, data):
	match dowhat:
		"side-hide":
			show_list = false
			sidepanel.hide()
		"side-show":
			do_side_panel()
			show_list = true
			sidepanel.show()
		"central-show":
			centralpanel_update_available_missions()
			show_central = true
			centralpanel.show()
		"central-hide":
			show_central = false
			selected_mission = null
			selected_character = null
			centralpanel.hide()
		"end_day":
			next_day()
		_:
			print("!! Unkown command ", dowhat, " in missions !")

func create_side_panel_node():
	var i = sidepanel_nodes.size()
	var new_n = sidepanel_model.duplicate()
	new_n.name = "Mission-"+str(i)
	sidepanel_container.add_child(new_n)
	sidepanel_nodes.append(sidepanel_container.get_node("Mission-"+str(i)))
	sidepanel_nodes[i].hide()
	
	
func do_side_panel():
	
	# if no missions, text about it
	if in_progress_missions.size() == 0:
		sidepanel_nomissions.show()
	else:
		sidepanel_nomissions.hide()
	
	# for each missions : create and show node
	var m_id_s = in_progress_missions.keys()
	var N_nodes = sidepanel_nodes.size()
	var N_missions = m_id_s.size()
	for i in range(max(N_missions, N_nodes)):
		if i >= N_missions:
			sidepanel_nodes[i].hide()
			continue
		if i >= N_nodes:
			create_side_panel_node()
		var m_id = m_id_s[i]
		var m = in_progress_missions[m_id]
		sidepanel_nodes[i].get_node("VBoxContainer/Name").text = m["name"]
		sidepanel_nodes[i].get_node("VBoxContainer/Stats").text = "time: {0} day{1} left\nby {2}".format([m["time_left"],"s" if m["time_left"]>1 else "",m["character"]["name"]])
		in_progress_missions[m_id]["node-inlist"] = sidepanel_nodes[i]
		sidepanel_nodes[i].show()

func update_counter():
	var Nmission = in_progress_missions.size()
	counter_label.text= "{0} mission{1} /{2}".format([Nmission, "s" if Nmission>1 else "", available_missions.size()+Nmission])

func centralpanel_update_available_missions():
	for mid in mission_data:
		if mid in available_missions:
			mission_data[mid]["central_panel_node"].show()
			if mid == selected_mission:
				mission_data[mid]["central_panel_node"].get_node("selected").show()
			else:
				mission_data[mid]["central_panel_node"].get_node("selected").hide()
		else:
			mission_data[mid]["central_panel_node"].hide()

func _update_char_data(char_data):
	available_characters = {}
	for c in char_data:
		if c["where"] == "athome" and c["name"]!="GrandMa":
			available_characters[c["name"]] = c.duplicate()
	centralpanel_update_available_characters()

func centralpanel_character_create_node(c):
	# centralpanel_character_container
	var nnode = char_model.duplicate()
	nnode.name = str(c["name"])
	nnode.get_node("Friend-model/VBoxContainer/Name").text = c["name"]
	nnode.get_node("Friend-model/VBoxContainer/Stats").text = "Speed {speed}    Charm {charm}    Geek {geek}".format(c)
	centralpanel_character_container.add_child(nnode)
	centralpanel_character_container.get_node(str(c["name"])+"/Button")._select_character.connect(_select_character)
	return centralpanel_character_container.get_node(str(c["name"]))
	
func centralpanel_update_available_characters():
	for n in centralpanel_character_container.get_children():
		n.hide()
	for c in available_characters:
		var cnode = centralpanel_character_container.get_node_or_null(c)
		if cnode==null:
			cnode = centralpanel_character_create_node(available_characters[c])
		cnode.show()
		if c == selected_character:
			cnode.get_node("selected").show()
		else:
			cnode.get_node("selected").hide()

func _select_mission(mid):
	if mid == selected_mission:
		selected_mission = null
	else:
		selected_mission = mid
	centralpanel_update_available_missions()

func _select_character(cname):
	if cname == selected_character:
		selected_character = null
	else:
		selected_character = cname
	centralpanel_update_available_characters()

func _start_mission():
	if selected_character!= null and selected_mission != null:
		# mission is happening
		var m = available_missions[selected_mission].duplicate()
		m["time_left"] = m["time"]
		m["character"] = available_characters[selected_character].duplicate()
		in_progress_missions[selected_mission] = m
		available_missions.erase(selected_mission)
		centralpanel_update_available_missions()
		update_counter()
		do_side_panel()
		char_and_mission.emit("char_onmission", selected_character)
		selected_character = null
		selected_mission = null
		

func discover_x_missions(x):
	if x > to_be_discovered_missions.size():
		x = to_be_discovered_missions.size()
	for i in range(x):
		var mid = to_be_discovered_missions.keys()[randi() % to_be_discovered_missions.size()]
		available_missions[mid] = to_be_discovered_missions[mid].duplicate()
		to_be_discovered_missions.erase(mid)

func next_day():
	discover_x_missions(1)
	
	# update cooldowns
	for mid in in_progress_missions:
		in_progress_missions[mid]["time_left"] += -1
	for mid in in_cd_missions:
		in_cd_missions[mid]["cd_left"] += -1
	
	# move finished missions from in_progress to in_cd
	var finished_mission = []
	var mid_to_be_erased = []
	for mid in in_progress_missions:
		if in_progress_missions[mid]["time_left"]==0:
			finished_mission.append(in_progress_missions[mid].duplicate())
			var new_m_in_cd = in_progress_missions[mid].duplicate()
			new_m_in_cd.erase("time_left")
			new_m_in_cd.erase("character")
			new_m_in_cd.erase("node-inlist")
			new_m_in_cd["cd_left"] = new_m_in_cd["cd"]
			in_cd_missions[mid] = new_m_in_cd
			mid_to_be_erased.append(mid)
	for mid in mid_to_be_erased:
		in_progress_missions.erase(mid)
	print("finished mission size: ", str(finished_mission.size()))
	
	# move mission from cd to available if cd done
	mid_to_be_erased = []
	for mid in in_cd_missions:
		if in_cd_missions[mid]["cd_left"]==0:
			var new_m_in_a = in_cd_missions[mid].duplicate()
			new_m_in_a.erase("cd_left")
			available_missions[mid] = new_m_in_a
			mid_to_be_erased.append(mid)
	for mid in mid_to_be_erased:
		in_cd_missions.erase(mid)
	
	# mission result : reward, risk increasing gauge and risk leading to defection
	# + telling character manager is character is back home or left
	for fm in finished_mission:
		var gain = 0
		var add_risk = 0
		var success = false
		
		match fm["type"]:
			"pickpocket":
				for i in range(fm["reward"]):
					gain += randi_range(0,10) + fm["character"]["speed"]
				add_risk = max(fm["risk"]*2 - fm["character"]["speed"] - fm["character"]["charm"], 0)
				success = gain>0
			"robbery":
				for i in range(fm["reward"]):
					gain += (randi_range(5,10) + fm["character"]["speed"])*2
				add_risk = max(fm["risk"]*5 - fm["character"]["speed"] - fm["character"]["geek"], 2)
				success = gain>0
			"blackmail":
				var r = randi_range(0, fm["reward"] + 3)
				success = fm["character"]["charm"] + fm["character"]["geek"] > r
				if success:
					gain += randi_range(20,50) * fm["reward"]
				add_risk = max(fm["risk"]*7 - fm["character"]["charm"], 1)
			_:
				print("!! UNKOWN type of mission : ", str(fm["type"]))
				
		fm["gain"] = gain
		fm["add_risk"] = add_risk
		fm["success"] = success
		fm["char_leaves"] = (add_risk>20 or !success) and randfn(0.0, 1.0)>0.5
		fm["quote"] = get_quote(fm)
	
	print(finished_mission)
	update_counter()
	do_side_panel()
	end_of_day_missions.emit(finished_mission)

func get_quote(fm):
	if fm["char_leaves"]:
		return ["too dangerous, I'm out!",
				"not my cup of tea, sorry bro",
				"It was so so so so scarry, so scary you understand. Leaving town, right now!",
				"It was fun while it lasted. Now I stop. You should do too you know. Bye"
				].pick_random()
	if !fm["success"]:
		return ["sorry boss", "That's a fail, sowwy", "snif :/",
				"but I worked so hard for this ... adn .. nothing",
				"not this time, can't win them all I guess"].pick_random()
	if fm["add_risk"] <=1 :
		return ["I am proud of myself :)",
				"There you go, another great success by ME ^^",
				"and done!",
				"Here"
				].pick_random()
	if fm["add_risk"] <= 10:
		return ["I might have been seen.",
				"check! was I followed?",
				"I have a bad feeling about this...",
				"Here you go! But, just so you know, I might have angered some people"
				].pick_random()
	else:
		if fm["gain"]>100:
			return "look at all that cash! it just might be worth the risk"
		else:
			return "hmm, damgerous business for little return here"
	return "ahrumph"
