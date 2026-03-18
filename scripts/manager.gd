extends Node2D

var room_nodes

var money = 5
var char_max = 1
var char_current = 1

signal buying(list_available_rooms)
signal change_room(room_id, room_type)
signal change_char_number(current, max)

var selected_room

@onready var node_2d_money = $"Node2D-Money"
@onready var node_2d_characters = $"Node2D-Characters"

var dict_room_cost = {
	"kitchen": 20,
	"dormitory": 5,
	"training-dexterity": 20}

# Called when the node enters the scene tree for the first time.
func _ready():
	_change_money(0)
	room_nodes = find_children("Node2D-room*", "", false, true)
	for i in room_nodes.size():
		room_nodes[i].room_id = i
		room_nodes[i].room_selected.connect(_bying_room)
		change_room.connect(room_nodes[i]._on_room_change)
	change_char_number.connect(node_2d_characters._on_char_number_change)
	_change_char_number(0,0)

func _bying_room(room_number):
	print("bying room for ", str(room_number))
	var list_available_room = []
	for r in dict_room_cost:
		if dict_room_cost[r]<= money:
			list_available_room.append(r)
	selected_room = room_number
	buying.emit(list_available_room)
	
func _bought_room(room_type, cost):
	print("bought a ", room_type, " for ", str(cost))
	_change_money(cost*-1)
	var previous_room_type = room_nodes[selected_room].roomtype
	if previous_room_type in room_destroy:
		room_destroy[previous_room_type].call()
	if room_type in room_add:
		room_add[room_type].call()
	change_room.emit(selected_room, room_type)
	
func _change_money(add):
	money = money + add
	node_2d_money.change_money(money)
	
func _change_char_number(change_current, change_max):
	char_current += change_current
	char_max += change_max
	
	if char_current > char_max:
		print("too many friends at home")
		# TODO : code the extra people leaving!
		char_current = char_max
	
	change_char_number.emit(char_current, char_max)



####### IMPACT FROM ROOMS ########

var room_add = {
	"dormitory": func():_change_char_number(0,5)
}

var room_destroy = {
	"dormitory": func():_change_char_number(0,-5)
}
