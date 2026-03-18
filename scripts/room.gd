extends Node2D

@export var roomtype = "empty"
@export var room_id = 0
@onready var button = $Button
var dict_room_images = {
	"empty": preload("res://images/room_empty.png"),
	"grandma": preload("res://images/room_grandma.png"),
	"kitchen": preload("res://images/room_kitchen.png"),
	"dormitory": preload("res://images/room_dormitory.png"),
	"training-dexterity": preload("res://images/room_trainning-dexterity.png")
	}
	
signal room_selected(room_id)

func _ready():
	show_room()
	button.pressed.connect(_on_room_select)

func _process(delta):
	pass

func show_room():
		button.set_button_icon(dict_room_images[roomtype])

func _on_room_select():
	room_selected.emit(room_id)

func _on_room_change(for_room_id, new_room_type):
	if for_room_id == room_id:
		roomtype = new_room_type
		show_room()
