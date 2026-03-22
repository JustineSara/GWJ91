extends Node2D

@export var roomtype = "empty"
@export var room_id = 0
@onready var button = $Button
var dict_room_images = {
	"empty": preload("res://images/R_empty.png"),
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
	
signal room_selected(room_id)

func _ready():
	show_room()
	button.pressed.connect(_on_room_select)

func _process(delta):
	pass

func show_room():
		button.set_button_icon(dict_room_images[roomtype])

func _on_room_select():
	room_selected.emit(room_id, roomtype)

func _on_room_change(for_room_id, new_room_type):
	if for_room_id == room_id:
		roomtype = new_room_type
		show_room()
