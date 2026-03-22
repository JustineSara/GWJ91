extends Node2D

var room_nodes

var money = 5
var money_goal = 500

# TODO: delete danger level
var danger_level = 0
var danger_level_limit = 100

signal buying(dowhat, data) # dowhat = hide or show; data = list_available_rooms
signal change_room(room_id, room_type)
signal change_char_number(current, max)
signal characters(dowhat, data)
signal missions(dowhat, data)
signal days(dowhat, data)

var selected_room

@onready var node_2d_money = $"Node2D-Money"
@onready var node_2d_characters = $"Node2D-Characters"
@onready var house = $House
@onready var node_2d_missions = $"Node2D-Missions"
@onready var node_2d_days = $"Node2D-Days"
@onready var node_2d_start_screen = $"Node2D-StartScreen"
@onready var node_2d_end_screen = $"Node2D-EndScreen"

var list_game_nodes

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
	node_2d_days.dayends.connect(_day_ends)
	node_2d_days._game_ends.connect(_on_game_ends)
	days.connect(node_2d_days._receive_command)
	node_2d_days._change_info.connect(_change_info)
	
	list_game_nodes = [node_2d_money, node_2d_characters, house, node_2d_missions, node_2d_days]
	for n in list_game_nodes:
		n.hide()
	node_2d_end_screen.hide()
	node_2d_start_screen.show()

func _on_close_start_screen():
	for n in list_game_nodes:
		n.show()
	node_2d_start_screen.hide()
	show_center_side()
	show_left_side()

func _on_game_ends():
	for n in list_game_nodes:
		n.hide()
	var node_name
	if money >= money_goal:
		node_name = "Victory"
	else:
		node_name = "Defeat"
	node_2d_end_screen.get_node(node_name).show()
	node_2d_end_screen.get_node(node_name+"/Label").text=str(money)+"/"+str(money_goal)
	node_2d_end_screen.show()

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
			buying.emit("show", list_available_room)
		else:
			## TODO : show information instead of nothing
			buying.emit("hide",null)
			#if money >= dict_room_cost["empty"]:
				#list_available_room.append("empty")
	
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
	

func _change_info(info, add):
	match info:
		"money":
			_change_money(add)
		"danger":
			_change_danger_level(add)
		"day":
			days.emit("inc_day", 1)
			modify_show_center("house", true)
			characters.emit("new_recruit", null)
		_:
			print("!! Unknown type of info: ", str(info), " sent to manager")
	
func _change_money(add):
	money = money + add
	node_2d_money.change_money(money)
	_bying_room()

func _change_danger_level(add):
	danger_level += add
	if danger_level > danger_level_limit:
		print("DANGER LEVEL LIMIT REACHED!!")

####### IMPACT FROM ROOMS ########

var room_add = {
	"dormitory": func():characters.emit("max_change", +5)
}

var room_destroy = {
	"dormitory": func():characters.emit("max_change", -5),
	"grandma": func():
				characters.emit("char_delete", "GrandMa")
				characters.emit("max_change", -1)
}

####### MANAGE WHAT IS SHOWN #######

# left is right in this case -_-
var show_left = null
var show_center = "house"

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
	elif doshow and show_center != "dayends":
		show_left = fromwho
	show_left_side()


func show_center_side():
	match show_center:
		"house":
			house.show()
			characters.emit("recruit-hide", null)
			missions.emit("central-hide", null)
			days.emit("central-show", false)
		"recruitement":
			house.hide()
			characters.emit("recruit-show", null)
			missions.emit("central-hide", null)
			days.emit("central-show", false)
		"missions":
			house.hide()
			characters.emit("recruit-hide", null)
			missions.emit("central-show", null)
			days.emit("central-show", false)
		"dayends":
			house.hide()
			characters.emit("recruit-hide", null)
			missions.emit("central-hide", null)
			days.emit("central-show", true)
		null :
			show_center = "house"
			show_center_side()

func modify_show_center(fromwho, doshow):
	if doshow:
		show_center = fromwho
	else:
		show_center = null
	show_center_side()

func _day_ends():
	show_left = null
	show_center = "dayends"
	
	show_left_side()
	show_center_side()
	missions.emit("end_day", null)
