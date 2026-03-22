extends Node2D

@onready var text = $RichTextLabel

func change_money(new_value):
	text.text = str(new_value) + " /500"
	
