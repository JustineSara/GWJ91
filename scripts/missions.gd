extends Node2D

# new useful data
var missiontype_data = {
	"Pickpocket" : {"type_success": 0.7, "type_reward": 3, "time":1,
					"stat_reward":"speed", "stat_success": "charm",
					"completion":["@ the mall","@ the market","in the metro","@ the theatre","@ the circus","@ the park"]},
	"Rob" : {"type_success": 0.5, "type_reward": 5, "time":2,
					"stat_reward":"geek", "stat_success": "speed",
					"completion":["the laundromat", "the grocery story", "the brothel", "the jeweller", "the bakery", "the supermarket"]},
	"Blackmail" : {"type_success": 0.4, "type_reward": 10, "time":3,
					"stat_reward":"charm", "stat_success": "geek",
					"completion":["your neigbhour", "a lady of the night", "the sister of the mafia boss", "the baker's apprentice"]},
}
var all_missions_names
var new_missions_per_day = 2

var available_missions = []
var in_progress_missions = []

var available_characters = {}

var selected_mission
var selected_character

var show_list = false
signal show_mission_list(fromwho,doshow)
var sidepanel_nodes = []

var show_central = false
signal show_mission_start(fromwho,doshow)
var centralpanel_mission_nodes = []

signal char_and_mission(what, data)

signal end_of_day_missions(finished_missions)

# nodes that are missions
@onready var sidepanel = $"Node2D-sidepanel"
@onready var sidepanel_container = $"Node2D-sidepanel/ScrollContainer/VBoxContainer"
@onready var sidepanel_model = $"Node2D-sidepanel/ScrollContainer/VBoxContainer/Missions-model"
@onready var sidepanel_nomissions = $"Node2D-sidepanel/ScrollContainer/VBoxContainer/Label-nomissions"
@onready var counter_label = $"Node2D-counter/Label"
@onready var centralpanel = $"Node2D-centralpanel"
@onready var centralpanel_mission_model = $"Node2D-centralpanel/VScrollBar/MissionContainer/mission-ref"
@onready var centralpanel_mission_container = $"Node2D-centralpanel/VScrollBar/MissionContainer"
@onready var centralpanel_character_container = $"Node2D-centralpanel/VScrollBar2/CharacterContainer"
@onready var char_model = $"Node2D-centralpanel/VScrollBar2/CharacterContainer/char-ref"


# nodes to exchange info
@onready var characters = $"../Node2D-Characters"


func _ready():
	sidepanel_model.hide()
	do_side_panel()
	
	all_missions_names = []
	for t in missiontype_data.keys():
		for c in missiontype_data[t]["completion"]:
			all_missions_names.append(t+" "+c)
	
	discover_x_missions(3)
	centralpanel_update_available_missions()
	
	update_counter()
	
	characters.share_character_data.connect(_update_char_data)
	char_and_mission.connect(characters._receive_command)
	char_model.hide()
	centralpanel_mission_model.hide()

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
		"update_missions_per_day":
			new_missions_per_day += data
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
	var N_nodes = sidepanel_nodes.size()
	var N_missions = in_progress_missions.size()
	for i in range(max(N_missions, N_nodes)):
		if i >= N_missions:
			sidepanel_nodes[i].hide()
			continue
		if i >= N_nodes:
			create_side_panel_node()
		var m = in_progress_missions[i]
		sidepanel_nodes[i].get_node("VBoxContainer/Name").text = m["name"]
		sidepanel_nodes[i].get_node("VBoxContainer/Stats").text = "time: {0} day{1} left\nby {2}".format([m["time_left"],"s" if m["time_left"]>1 else "",m["character"]["name"]])
		in_progress_missions[i]["node-inlist"] = sidepanel_nodes[i]
		sidepanel_nodes[i].show()

func update_counter():
	var Nmission = in_progress_missions.size()
	counter_label.text= "{0} mission{1} /{2}".format([Nmission, "s" if Nmission>1 else "", available_missions.size()+Nmission])

func create_centralpanel_mission_node():
	var i = centralpanel_mission_nodes.size()
	var new_n = centralpanel_mission_model.duplicate()
	new_n.name = "Mission-"+str(i)
	centralpanel_mission_container.add_child(new_n)
	centralpanel_mission_nodes.append(centralpanel_mission_container.get_node("Mission-"+str(i)))
	centralpanel_mission_nodes[i].get_node("Button")._select_mission.connect(_select_mission)

func centralpanel_update_available_missions():
	
	print(available_missions)
	print(centralpanel_mission_nodes)
	
	var N_available_misisons = available_missions.size()
	var N_nodes = centralpanel_mission_nodes.size()
	for i in range(max(N_available_misisons,N_nodes)):
		if i >= N_available_misisons:
			centralpanel_mission_nodes[i].hide()
			continue
		if i >= N_nodes:
			create_centralpanel_mission_node()
		
		var mnode = centralpanel_mission_nodes[i]
		var d = available_missions[i]
		mnode.get_node("Name").text = d["name"]
		mnode.get_node("Time").text = str(d["time"])
		mnode.get_node("Risk").value = (1-d["type_success"])*100
		for ii in range(3):
			if ii < d["reward"]:
				mnode.get_node("reward"+str(ii+1)).show()
			else:
				mnode.get_node("reward"+str(ii+1)).hide()
		if i == selected_mission:
			mnode.get_node("selected").show()
		else:
			mnode.get_node("selected").hide()
		mnode.show()
		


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
		cnode.get_node("Friend-model/VBoxContainer/Stats").text = "Speed {speed}    Charm {charm}    Geek {geek}".format(available_characters[c])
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
		in_progress_missions.append(m)
		available_missions.pop_at(selected_mission)
		selected_mission = null
		centralpanel_update_available_missions()
		update_counter()
		do_side_panel()
		char_and_mission.emit("char_onmission", [selected_character,m["name"]])
		selected_character = null

		
func discover_x_missions(x):
	var new_missions = generate_x_missions(x)
	available_missions.append_array(new_missions)

func generate_x_missions(x):
	var used_name = []
	for am in available_missions:
		used_name.append(am["name"])
	for am in in_progress_missions:
		used_name.append(am["name"])
	
	var available_name = []
	for n in all_missions_names:
		if n not in used_name:
			available_name.append(n)
	
	if available_name.size() == 0:
		return []
	if available_name.size() < x:
		return generate_x_missions(available_name.size())
	
	var new_missions = []
	
	for i in range(x):
		var new_mission = {}
		
		# select name and deduce type
		var i_name = randi() % available_name.size()
		new_mission["name"] = available_name.pop_at(i_name)
		var type = new_mission["name"].split(" ")[0]
		new_mission["type"] = type
		
		# add data:
		for k in ["type_success", "type_reward", "time", "stat_reward", "stat_success"]:
			new_mission[k] = missiontype_data[type][k]
		
		# add random data
		new_mission["reward"] = randi() % 3 +1
		
		new_missions.append(new_mission)
		
	return new_missions

func next_day():
	
	discover_x_missions(new_missions_per_day)
	
	# update time_left in missions in progress
	for m in in_progress_missions:
		m["time_left"] += -1
	
	# detect finished missions and update in_progress_missions
	var updated_in_progress_missions = []
	var finished_mission = []
	for mid in range(in_progress_missions.size()):
		if in_progress_missions[mid]["time_left"]==0:
			finished_mission.append(in_progress_missions[mid].duplicate())
		else:
			updated_in_progress_missions.append(in_progress_missions[mid].duplicate())
	in_progress_missions = updated_in_progress_missions
	
	print("finished mission size: ", str(finished_mission.size()))
	
	# mission result : reward, risk increasing gauge and risk leading to defection
	# + telling character manager is character is back home or left
	for fm in finished_mission:
		var gain = 0
		var raw_success = randf_range(0, 1)
		var success = (1-raw_success) <= (fm["type_success"]+0.05*fm["character"][fm["stat_success"]])
		if success :
			gain = fm["reward"] * fm["type_reward"] * fm["character"][fm["stat_reward"]]
			
		fm["gain"] = gain
		fm["success"] = success
		fm["raw_success"] = raw_success
		fm["char_leaves"] = !success and randf_range(0.0, 1.0)>0.5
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
				"but I worked so hard for this ... and .. nothing",
				"not this time, can't win them all I guess"].pick_random()
	if fm["gain"]>100:
		return ["I am amazing",
				"I deserve a promotion for that I am that great.",
				"look at all that cash! we are so rich, woohoo!"].pick_random()
	if fm["gain"]>50:
		return ["I am proud of myself :)",
				"There you go, another great success by ME ^^",
				"great success boss!",
				"Aren't I your best of thieves?"].pick_random()
	return ["and done!","Here", "all in a day's work",
			"there you go","arumph"].pick_random()
