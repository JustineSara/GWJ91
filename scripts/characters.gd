extends Node2D

var char_current = 0
var char_max = 1
var char_data = []
var recruits_data = []
var char_left = []
var show_list
var show_recruit
signal show_character_list(doshow)
signal show_recruitement(fromwho,doshow)
signal share_character_data(data)

@onready var charNumLabel = $"Node2D-counter/Label"
@onready var node_list = $"Node2D-list"
@onready var node_list_in = $"Node2D-list/ScrollContainer/VBoxContainer"
@onready var node_friend_model = $"Node2D-list/ScrollContainer/VBoxContainer/Friend-model"
@onready var label_nofriends = $"Node2D-list/ScrollContainer/VBoxContainer/Label-nofriends"
@onready var button_recruit = $"Node2D-list/ScrollContainer/VBoxContainer/Button-recruit"
@onready var node_2d_recruitement = $"Node2D-recruitement"

var nodes_recruit_choices
var nodes_recruit_nochoices

var list_of_names = ["Gid'on","Zalmon","Mala","Delphia","Lore",
					"Iouri","Galilea","Emilia","Dalal","Yunus",
					"Gift","Kurosh","Ava","Vagn","Cheyenne",
					"Sunna","Günel","Gözel","Dušanka","Mot",
					"Kawehi","Björn","Akanksha","Zsófika","Clark"]

# Called when the node enters the scene tree for the first time.
func _ready():
	show_list = false
	show_recruit = false
	node_friend_model.hide()
	node_list.hide()
	_receive_command("char_add",{"name":"GrandMa","speed":0,"charm":3,"geek":0})
	
	nodes_recruit_choices = node_2d_recruitement.find_children("choix_*")
	nodes_recruit_nochoices = node_2d_recruitement.find_children("no_choix_*")
	generate_3profiles()
	recruits_data_2_view()

func _on_char_number_change(add_to_current, add_to_max):
	# TODO : change this so it's only the max being handled here
	char_current += add_to_current
	char_max += add_to_max
	if char_current>=char_max:
		# TODO : deal with too many people in the house!
		pass
	_update_shown_numbers()
		
func _update_shown_numbers():
	charNumLabel.text = str(char_current)+"/"+str(char_max)

func _receive_command(dowhat, data):
	match dowhat:
		"hide":
			receive_show_hide_char_list(false)
		"show":
			receive_show_hide_char_list(true)
		"recruit-hide":
			node_2d_recruitement.hide()
		"recruit-show":
			node_2d_recruitement.show()
		"char_delete":
			lose_character(data)
		"char_add":
			add_character(data)
		"char_onmission":
			char_on_mission(data)
		"char_backhome":
			char_back_home(data)
		"max_change":
			_on_char_number_change(0, data)
		"new_recruit":
			time_for_new_recruits()
		_:
			print("!! Unkown command: ", str(dowhat), " sent to characters.gd!")


func lose_character(cname):
	
	for i in range(char_data.size()):
		if char_data[i]["name"] == cname:
			char_left.append(cname)
			char_data[i]["node-inlist"].queue_free()
			char_data.pop_at(i)
			break
			
	# update values
	char_current = char_data.size()
	share_character_data.emit(char_data)
	_update_shown_numbers()


func show_hide_char_list():
	print("SHOW/HIDE CHAR LIST")
	show_list = not show_list
	show_character_list.emit("charlist", show_list)

func show_hide_recruitement():
	show_recruit = not show_recruit
	show_recruitement.emit("recruitement", show_recruit)

func receive_show_hide_char_list(doshow):
	show_list = doshow
	if show_list:
		node_list.show()
		if char_current == 0:
			label_nofriends.show()
		else:
			label_nofriends.hide()
		if char_current < char_max:
			button_recruit.show()
		else:
			button_recruit.hide()
			
	else:
		node_list.hide()

func add_character(data):
	# check can add
	if char_current >= char_max:
		print("can't add more characters, you don't have the space for them.")
		return null
	
	# give an id to the character
	var char_id = char_current
	
	# create the node for the list of characters
	var new_node = node_friend_model.duplicate()
	new_node.name = str(data["name"])
	#new_node.get_node("Container/Portrait").texture = #todo
	new_node.get_node("VBoxContainer/Name").text = data["name"]
	new_node.get_node("VBoxContainer/Stats").text = "Speed {speed}    Charm {charm}    Geek {geek}".format(data)
	node_list_in.add_child(new_node)
	data["node-inlist"] = node_list_in.get_node(str(data["name"]))
	data["node-inlist"].show()
	
	# new characters start at home
	data["where"] = "athome"
	
	# add that character's data
	char_data.append(data.duplicate())
	
	# update values
	char_current = char_data.size()
	share_character_data.emit(char_data)
	_update_shown_numbers()

func char_on_mission(cname):
	for c in char_data:
		if c["name"] == cname:
			if c["where"] == "onmission":
				print("!PROBLEM! sending character ", cname, " on a mission while they are already away!")
			else:
				c["where"] = "onmission"
				c["node-inlist"].get_node("Container/athome").hide()
				c["node-inlist"].get_node("Container/onmission").show()
	share_character_data.emit(char_data)

func char_back_home(cname):
	for c in char_data:
		if c["name"] == cname:
			if c["where"] == "athome":
				print("!PROBLEM! the character ", cname, " is already home, why are they coming back?!")
			else:
				c["where"] = "athome"
				c["node-inlist"].get_node("Container/athome").show()
				c["node-inlist"].get_node("Container/onmission").hide()
	share_character_data.emit(char_data)

func generate_3profiles():
	var used_names = []
	for c in char_data:
		used_names.append(c["name"])
	var available_names = list_of_names.duplicate()
	var profiles = []
	
	for i in range(3):
		var name = ""
		while name == "" or name in used_names or name in char_left:
			available_names.erase(name)
			if available_names.size()==0:
				name = "_NOT_A_NAME_"
				break
			else :
				name = available_names.pick_random()
		available_names.erase(name)
		used_names.append(name)
		var stats = ["s","s","s","c","c","c","g","g","g"]
		var s=0
		var c=0
		var g=0
		for ii in range(3):
			var stat = stats.pick_random()
			match stat:
				"s": s+=1
				"c": c+=1
				"g": g+=1
			stats.erase(stat)
		profiles.append({"name":name,"speed":s,"charm":c,"geek":g})
	
	recruits_data = profiles.duplicate()

func recruit_info_in_view(n, r):
	# n = choice node; r = recruit data
	n.get_node("Name").text = r["name"]
	n.get_node("Stats").text = "Speed {speed}\nCharm {charm}\nGeek {geek}".format(r)

func recruits_data_2_view():
	for i in range(3):
		var r = recruits_data[i]
		var n = nodes_recruit_choices[i]
		var n_no = nodes_recruit_nochoices[i]
		if r["name"] == "_NOT_A_NAME_":
			n.hide()
			n_no.show()
		else:
			n_no.hide()
			recruit_info_in_view(n, r)
			n.show()

func _has_recruited(i):
	if char_current >= char_max:
		print("can't add more characters, you don't have the space for them.")
	else:
		_receive_command("char_add", recruits_data[i])
		recruits_data[i] = {"name":"_NOT_A_NAME_"}
		recruits_data_2_view()

func time_for_new_recruits():
	generate_3profiles()
	recruits_data_2_view()
