extends Node2D

var room_nodes

var money = 5

signal buying(dowhat, data) # dowhat = hide or show; data = list_available_rooms
signal change_room(room_id, room_type)
signal change_char_number(current, max)
signal characters(dowhat, data)
signal missions(dowhat, data)

var selected_room

@onready var node_2d_money = $"Node2D-Money"
@onready var node_2d_characters = $"Node2D-Characters"
@onready var house = $House
@onready var node_2d_missions = $"Node2D-Missions"


var dict_room_cost = {
	"kitchen": 20,
	"dormitory": 5,
	"training-dexterity": 20,
	"empty": 2}

# Called when the node enters the scene tree for the first time.
func _ready():
	_change_money(0)
	room_nodes = find_children("Node2D-room*", "", true, true)
	for i in room_nodes.size():
		room_nodes[i].room_id = i
		room_nodes[i].room_selected.connect(_show_buying_menu)
		change_room.connect(room_nodes[i]._on_room_change)
	change_char_number.connect(node_2d_characters._on_char_number_change)
	node_2d_characters.show_character_list.connect(modify_show_left)
	node_2d_missions.show_mission_list.connect(modify_show_left)
	node_2d_characters.show_recruitement.connect(modify_show_center)
	node_2d_missions.show_mission_start.connect(modify_show_center)
	characters.connect(node_2d_characters._receive_command)
	missions.connect(node_2d_missions._receive_command)
	
	show_center_side()
	show_left_side()

func _show_buying_menu(room_number):
	selected_room = room_number
	modify_show_left("buyroom", true)

func _bying_room():
	var list_available_room = []
	if selected_room == null:
		buying.emit("hide",null)
	else:
		var selected_room_type = room_nodes[selected_room].roomtype
		if selected_room_type == "empty":
			for r in dict_room_cost:
				if dict_room_cost[r]<= money and r != "empty":
					list_available_room.append(r)
		else:
			if money >= dict_room_cost["empty"]:
				list_available_room.append("empty")
		buying.emit("show", list_available_room)
	
func _bought_room(room_type, cost):
	_change_money(cost*-1)
	var previous_room_type = room_nodes[selected_room].roomtype
	if previous_room_type in room_destroy:
		room_destroy[previous_room_type].call()
	if room_type in room_add:
		room_add[room_type].call()
	change_room.emit(selected_room, room_type)
	selected_room = null
	_bying_room()
	
	
func _change_money(add):
	money = money + add
	node_2d_money.change_money(money)
	_bying_room()


####### IMPACT FROM ROOMS ########

var room_add = {
	"dormitory": func():characters.emit("max_change", +5)
}

var room_destroy = {
	"dormitory": func():characters.emit("max_change", -5),
	"grandma": func():
				characters.emit("char_delete", ["name", "GrandMa"])
				characters.emit("max_change", -1)
}

####### MANAGE WHAT IS SHOWN #######

# left is right in this case -_-
var show_left = null

func show_left_side():
	print("\t",show_left)
	match show_left:
		"charlist":
			characters.emit("show", null)
			buying.emit("hide", null)
			missions.emit("side-hide", null)
		"buyroom":
			characters.emit("hide", null)
			missions.emit("side-hide", null)
			_bying_room()
		"missionlist":
			characters.emit("hide", null)
			buying.emit("hide", null)
			missions.emit("side-show", null)
		null :
			characters.emit("hide", null)
			buying.emit("hide", null)
			missions.emit("side-hide", null)
	
func modify_show_left(fromwho, doshow):
	print(fromwho, " ", doshow)
	if fromwho == show_left and !doshow:
		show_left = null
	elif doshow:
		show_left = fromwho
	show_left_side()

var show_center = "house"

func show_center_side():
	match show_center:
		"house":
			house.show()
			characters.emit("recruit-hide", null)
			missions.emit("central-hide", null)
		"recruitement":
			house.hide()
			characters.emit("recruit-show", null)
			missions.emit("central-hide", null)
		"missions":
			house.hide()
			characters.emit("recruit-hide", null)
			missions.emit("central-show", null)
		null :
			show_center = "house"
			show_center_side()

func modify_show_center(fromwho, doshow):
	if doshow:
		show_center = fromwho
	else:
		show_center = null
	show_center_side()
