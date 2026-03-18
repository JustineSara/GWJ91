extends Node2D

var char_current
var char_max

@onready var charNumLabel = $"Node2D-counter/Label"

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func _on_char_number_change(new_current, new_max):
	char_current = new_current
	char_max = new_max
	charNumLabel.text = str(char_current)+"/"+str(char_max)
