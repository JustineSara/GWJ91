extends Node2D


var story = [
	"Oh, tu veux de l'argent, attend, je dois bien avoir un petit billet quelque part ...",
	"Et que voilà, dans ma trousse à trésort! Est-ce que tu reconnais là ton oncle. Ah, ce qu'il est beau mon fils.",
	"Ce sont des vieilles photos de famille à l'époque où je faisais des albums.",
	"et maintenant les jeunes, ... toujours sur vos téléphones là ...",
	"comment vous ferez pou montrer vos phoots à vos petits enfants? hein? tous ces trucs là seront bien cassé un jour!",
	"Tient, voilà un petit billet."]

@onready var mamy_talks = $MamyTalks
@onready var mamy_text = $MamyTalks/RichTextLabel
var i
var has_given_today = false

signal more_money(add)

func _clicked_on_mamy():
	mamy_talks.show()
	if has_given_today:
		mamy_text.text = "Come back tomorrow my dear, grand ma is tired."
	else:
		i = 0
		mamy_text.text = story[i]

func _clicked_on_next():
	if has_given_today:
		mamy_talks.hide()
	else:
		i += 1
		if i >= story.size():
			has_given_today = true
			mamy_talks.hide()
			print("Gand Ma gave you some cash")
			var add = randi_range(1, 5)
			print(add)
			more_money.emit(add)
		else:
			mamy_text.text = story[i]

func next_day():
	has_given_today = false
