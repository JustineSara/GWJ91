extends Node2D

signal bought_room(room_type, cost)

var dict_room_images = {
	"empty": preload("res://images/room_empty.png"),
	"grandma": preload("res://images/room_grandma.png"),
	"kitchen": preload("res://images/room_kitchen.png"),
	"dormitory": preload("res://images/room_dormitory.png"),
	"training-dexterity": preload("res://images/room_trainning-dexterity.png")
	}
var dict_room_cost = {
	"kitchen": 20,
	"dormitory": 5,
	"training-dexterity": 20
}


@onready var container = get_node("VBoxContainer")

var dict_room_node = {}
var available_room = []

# Called when the node enters the scene tree for the first time.
func _ready():
	var button_buy_model = get_node("VBoxContainer/Button-buy-")

	for room_type in dict_room_cost:
		print(room_type)
		var new_node = button_buy_model.duplicate()
		new_node.name = room_type
		new_node.get_node("Sprite2D-room").texture = dict_room_images[room_type]
		new_node.get_node("Sprite2D-money/Label-cost").text = str(dict_room_cost[room_type])
		container.add_child(new_node)
		dict_room_node[room_type] = container.get_node(room_type)
	for r in dict_room_node:
		dict_room_node[r]._pressed_withname.connect(_pressed)

func _on_buying(new_available_room):
	available_room = new_available_room
	if available_room.size() == 0:
		print("no rooms to buy")
	else:
		for r in available_room:
			dict_room_node[r].show()

func _pressed(name):
	print("buying ", name )
	for r in available_room:
		dict_room_node[r].hide()
	bought_room.emit(name, dict_room_cost[name])
