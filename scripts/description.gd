extends Control

var Farm = {
	"name": "Local Farmer",
	"texture": "res://assets/cards/role_cards/farm.svg",
	"goal": {
		"label" : "res://assets/map/game-icons--farmer.svg",
		"val": "60",
	},
	"ability": "Veto any project proposal on your land.",
}

var Econ = {
	"name": "Green Economist",
	"texture": "res://assets/cards/role_cards/econ.svg",
	"goal": {
		"label" : "res://assets/map/Vector.svg",
		"val": "60",
	},
	"ability": "Once per game, half the cost of an economy-centric project.",
}

var Comm = {
	"name": "Community Leader",
	"texture": "res://assets/cards/role_cards/comm.svg",
	"goal": {
		"label" : "res://assets/map/gridicons_house.svg",
		"val": "30",
	},
	"ability": "Once per game, use an extra vote.",
}

var Env = {
	"name": "Environmentalist",
	"texture": "res://assets/cards/role_cards/env.svg",
	"goal": {
		"label" : "res://assets/map/mdi--environment.svg",
		"val": "30",
	},
	"ability": "Once per game, double a projects’s environmental score.",
}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var player1 = get_node("Panel/Panel/Panel2/Panel5/Sprite2D")
	var player1Lab = get_node("Panel/Panel/Panel2/Panel5/Label")
	var player1GoalSym = ""
	var player1GoalLab = ""
	var player1Ab = ""
	var player2 = get_node("Panel/Panel/Panel2/Panel4/Sprite2D")
	var player2Lab = get_node("Panel/Panel/Panel2/Panel4/Label")
	var player2GoalSym = ""
	var player2GoalLab = ""
	var player2Ab = ""
	var player3 = get_node("Panel/Panel/Panel2/Panel3/Sprite2D")
	var player3Lab = get_node("Panel/Panel/Panel2/Panel3/Label")
	var player3GoalSym = ""
	var player3GoalLab = ""
	var player3Ab = ""
	var player4 = get_node("Panel/Panel/Panel2/Panel2/Sprite2D")
	var player4Lab = get_node("Panel/Panel/Panel2/Panel2/Label")
	var player4GoalSym = ""
	var player4GoalLab = ""
	var player4Ab = ""


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_play() -> void:
	get_tree().change_scene_to_file("res://scenes/game.tscn")
