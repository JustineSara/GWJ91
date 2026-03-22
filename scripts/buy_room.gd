extends Node2D

signal bought_room(room_type, cost)

var dict_room_images = {
	#"empty": preload("res://images/room_empty.png"),
	"grandma": preload("res://images/room_grandma.png"),
	"kitchen": preload("res://images/room_kitchen.png"),
	"dormitory": preload("res://images/room_dormitory.png"),
	"training-dexterity": preload("res://images/room_trainning-dexterity.png")
	}
var dict_room_cost = {
	#"empty": 2,
	"dormitory": 5,
	"training-dexterity": 20,
	"kitchen": 20,
}


@onready var label_norooms = $"ScrollContainer/VBoxContainer/Label-norooms"
@onready var container = $"ScrollContainer/VBoxContainer"
@onready var scroll_container = $ScrollContainer
@onready var button_buy_model = $"ScrollContainer/VBoxContainer/Button-buy-"

var dict_room_node = {}

# Called when the node enters the scene tree for the first time.
func _ready():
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

func _on_buying(dowhat, new_available_rooms):
	if dowhat == "hide":
		scroll_container.hide()
	elif dowhat == "show":
		for r in dict_room_node:
			dict_room_node[r].hide()
		scroll_container.show()
		if new_available_rooms.size() == 0:
			print("no rooms to buy")
			label_norooms.show()
		else:
			label_norooms.hide()
			for r in new_available_rooms:
				dict_room_node[r].show()
	else:
		print("!! do not know the command ", str(dowhat), "sent to _on_bying (buy_room)!")

func _pressed(room_name):
	print("buying ", room_name )
	scroll_container.hide()
	bought_room.emit(room_name, dict_room_cost[room_name])
