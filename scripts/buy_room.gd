extends Node2D

signal bought_room(room_type, cost)

var dict_room_images = {
	"grandma": preload("res://images/R_grandma.png"),
	"kitchen": preload("res://images/R_kitchen.png"),
	"dormitory": preload("res://images/R_dormitory.png"),
	"train-speed-1": preload("res://images/R_speed1.png"),
	"train-charm-1": preload("res://images/R_charm1.png"),
	"train-geek-1": preload("res://images/R_geek1.png"),
	"observatory":preload("res://images/R_observatory.png"),
	"train-speed-2": preload("res://images/R_speed2.png"),
	"train-charm-2": preload("res://images/R_charm2.png"),
	"train-geek-2": preload("res://images/R_geek2.png"),
	}
var dict_room_cost = {
	"dormitory": 20,
	"train-speed-1": 25,
	"train-charm-1": 25,
	"train-geek-1": 25,
	"observatory":50,
	"train-speed-2": 70,
	"train-charm-2": 70,
	"train-geek-2": 70,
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
		dict_room_node[r].show()
		

func _on_buying(dowhat, new_available_rooms):
	if dowhat == "hide":
		scroll_container.hide()
	elif dowhat == "show":
		for r in dict_room_node:
			dict_room_node[r].is_available(r in new_available_rooms)
		if new_available_rooms.size() == 0:
			print("no rooms available to buy")
			label_norooms.show()
		else:
			label_norooms.hide()
		scroll_container.show()

	else:
		print("!! do not know the command ", str(dowhat), "sent to _on_bying (buy_room)!")

func _pressed(room_name):
	print("buying ", room_name )
	scroll_container.hide()
	bought_room.emit(room_name, dict_room_cost[room_name])
