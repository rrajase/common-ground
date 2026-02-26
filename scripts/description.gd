extends Control

const Farm = {
	"name": "Local Farmer	  ",
	"texture": "res://assets/v1-pixel-art/player-farmer.png",
	"goal": {
		"label" : "res://assets/v1-pixel-art/icon-farmvalue.png",
		"val": "175	   ",
		"color": "#AD2727"
	},
	"ability": "Veto any project\nproposal on your land.",
}

const Econ = {
	"name": "Green Economist	  ",
	"texture": "res://assets/v1-pixel-art/player-econ.png",
	"goal": {
		"label" : "res://assets/v1-pixel-art/icon-economy.png",
		"val": "125	   ",
		"color": "#DB900D"
	},
	"ability": "Once per game, half\nthe cost of a project.",
}

const Comm = {
	"name": "Community Leader	  ",
	"texture": "res://assets/v1-pixel-art/player-comm.png",
	"goal": {
		"label" : "res://assets/v1-pixel-art/icon-community.png",
		"val": "125	   ",
		"color": "#347BE6",
	},
	"ability": "Once per game, use an\nextra vote.",
}

const Env = {
	"name": "Environmentalist	  ",
	"texture": "res://assets/v1-pixel-art/player-env.png",
	"goal": {
		"label" : "res://assets/v1-pixel-art/icon-environment.png",
		"val": "125	   ",
		"color": "#388A15",
	},
	"ability": "Once per game, double a\nproject's environmental\nscore.",
}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var player1 = get_node("Panel/Panel/Panel2/Panel5/Sprite2D")
	var player1Lab = get_node("Panel/Panel/Panel2/Panel5/Label")
	var player1GoalSym = get_node("Panel/Panel/Panel3/Label2/Sprite2D")
	var player1GoalLab = get_node("Panel/Panel/Panel3/Label2")
	var player1Ab = get_node("Panel/Panel/Panel4/Label2")
	var player2 = get_node("Panel/Panel/Panel2/Panel4/Sprite2D")
	var player2Lab = get_node("Panel/Panel/Panel2/Panel4/Label")
	var player2GoalSym = get_node("Panel/Panel/Panel3/Label3/Sprite2D")
	var player2GoalLab = get_node("Panel/Panel/Panel3/Label3")
	var player2Ab = get_node("Panel/Panel/Panel4/Label3")
	var player3 = get_node("Panel/Panel/Panel2/Panel3/Sprite2D")
	var player3Lab = get_node("Panel/Panel/Panel2/Panel3/Label")
	var player3GoalSym = get_node("Panel/Panel/Panel3/Label4/Sprite2D")
	var player3GoalLab = get_node("Panel/Panel/Panel3/Label4")
	var player3Ab = get_node("Panel/Panel/Panel4/Label4")
	var player4 = get_node("Panel/Panel/Panel2/Panel2/Sprite2D")
	var player4Lab = get_node("Panel/Panel/Panel2/Panel2/Label")
	var player4GoalSym = get_node("Panel/Panel/Panel3/Label5/Sprite2D")
	var player4GoalLab = get_node("Panel/Panel/Panel3/Label5")
	var player4Ab = get_node("Panel/Panel/Panel4/Label5")
		
# Set Player 1
	if Global.player1 == "Comm":
		player1.texture = preload(Comm["texture"])
		player1Lab.text = Comm["name"]
		player1GoalSym.texture = preload(Comm["goal"]["label"])
		player1GoalSym.modulate = Comm["goal"]["color"]
		player1GoalLab.text = Comm["goal"]["val"]
		player1Ab.text = Comm["ability"]
	elif Global.player1 == "Econ":
		player1.texture = preload(Econ["texture"])
		player1Lab.text = Econ["name"]
		player1GoalSym.texture = preload(Econ["goal"]["label"])
		player1GoalSym.modulate = Econ["goal"]["color"]
		player1GoalLab.text = Econ["goal"]["val"]
		player1Ab.text = Econ["ability"]
	elif Global.player1 == "Env":
		player1.texture = preload(Env["texture"])
		player1Lab.text = Env["name"]
		player1GoalSym.texture = preload(Env["goal"]["label"])
		player1GoalSym.modulate = Env["goal"]["color"]
		player1GoalLab.text = Env["goal"]["val"]
		player1Ab.text = Env["ability"]
	else:
		player1.texture = preload(Farm["texture"])
		player1Lab.text = Farm["name"]
		player1GoalSym.texture = preload(Farm["goal"]["label"])
		player1GoalSym.modulate = Farm["goal"]["color"]
		player1GoalLab.text = Farm["goal"]["val"]
		player1Ab.text = Farm["ability"]
	
	# Set Player 2
	if Global.player2 == "Comm":
		player2.texture = preload(Comm["texture"])
		player2Lab.text = Comm["name"]
		player2GoalSym.texture = preload(Comm["goal"]["label"])
		player2GoalSym.modulate = Comm["goal"]["color"]
		player2GoalLab.text = Comm["goal"]["val"]
		player2Ab.text = Comm["ability"]
	elif Global.player2 == "Econ":
		player2.texture = preload(Econ["texture"])
		player2Lab.text = Econ["name"]
		player2GoalSym.texture = preload(Econ["goal"]["label"])
		player2GoalSym.modulate = Econ["goal"]["color"]
		player2GoalLab.text = Econ["goal"]["val"]
		player2Ab.text = Econ["ability"]
	elif Global.player2 == "Env":
		player2.texture = preload(Env["texture"])
		player2Lab.text = Env["name"]
		player2GoalSym.texture = preload(Env["goal"]["label"])
		player2GoalSym.modulate = Env["goal"]["color"]
		player2GoalLab.text = Env["goal"]["val"]
		player2Ab.text = Env["ability"]
	else:
		player2.texture = preload(Farm["texture"])
		player2Lab.text = Farm["name"]
		player2GoalSym.texture = preload(Farm["goal"]["label"])
		player2GoalSym.modulate = Farm["goal"]["color"]
		player2GoalLab.text = Farm["goal"]["val"]
		player2Ab.text = Farm["ability"]
	
	# Set Player 3
	if Global.player3 == "Comm":
		player3.texture = preload(Comm["texture"])
		player3Lab.text = Comm["name"]
		player3GoalSym.texture = preload(Comm["goal"]["label"])
		player3GoalSym.modulate = Comm["goal"]["color"]
		player3GoalLab.text = Comm["goal"]["val"]
		player3Ab.text = Comm["ability"]
	elif Global.player3 == "Econ":
		player3.texture = preload(Econ["texture"])
		player3Lab.text = Econ["name"]
		player3GoalSym.texture = preload(Econ["goal"]["label"])
		player3GoalSym.modulate = Econ["goal"]["color"]
		player3GoalLab.text = Econ["goal"]["val"]
		player3Ab.text = Econ["ability"]
	elif Global.player3 == "Env":
		player3.texture = preload(Env["texture"])
		player3Lab.text = Env["name"]
		player3GoalSym.texture = preload(Env["goal"]["label"])
		player3GoalSym.modulate = Env["goal"]["color"]
		player3GoalLab.text = Env["goal"]["val"]
		player3Ab.text = Env["ability"]
	else:
		player3.texture = preload(Farm["texture"])
		player3Lab.text = Farm["name"]
		player3GoalSym.texture = preload(Farm["goal"]["label"])
		player3GoalSym.modulate = Farm["goal"]["color"]
		player3GoalLab.text = Farm["goal"]["val"]
		player3Ab.text = Farm["ability"]
	
	# Set Player 4
	if Global.player4 == "Comm":
		player4.texture = preload(Comm["texture"])
		player4Lab.text = Comm["name"]
		player4GoalSym.texture = preload(Comm["goal"]["label"])
		player4GoalSym.modulate = Comm["goal"]["color"]
		player4GoalLab.text = Comm["goal"]["val"]
		player4Ab.text = Comm["ability"]
	elif Global.player4 == "Econ":
		player4.texture = preload(Econ["texture"])
		player4Lab.text = Econ["name"]
		player4GoalSym.texture = preload(Econ["goal"]["label"])
		player4GoalSym.modulate = Econ["goal"]["color"]
		player4GoalLab.text = Econ["goal"]["val"]
		player4Ab.text = Econ["ability"]
	elif Global.player4 == "Env":
		player4.texture = preload(Env["texture"])
		player4Lab.text = Env["name"]
		player4GoalSym.texture = preload(Env["goal"]["label"])
		player4GoalSym.modulate = Env["goal"]["color"]
		player4GoalLab.text = Env["goal"]["val"]
		player4Ab.text = Env["ability"]
	else:
		player4.texture = preload(Farm["texture"])
		player4Lab.text = Farm["name"]
		player4GoalSym.texture = preload(Farm["goal"]["label"])
		player4GoalSym.modulate = Farm["goal"]["color"]
		player4GoalLab.text = Farm["goal"]["val"]
		player4Ab.text = Farm["ability"]
		
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_play() -> void:
	get_tree().change_scene_to_file("res://scenes/Objective.tscn")


func player1_click() -> void:
	if Global.player1 == "Comm":
		get_tree().change_scene_to_file("res://scenes/community.tscn")
	elif Global.player1 == "Econ":
		get_tree().change_scene_to_file("res://scenes/economist.tscn")
	elif Global.player1 == "Env":
		get_tree().change_scene_to_file("res://scenes/environmentalist.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/farmer.tscn")


func player2_click() -> void:
	if Global.player2 == "Comm":
		get_tree().change_scene_to_file("res://scenes/community.tscn")
	elif Global.player2 == "Econ":
		get_tree().change_scene_to_file("res://scenes/economist.tscn")
	elif Global.player2 == "Env":
		get_tree().change_scene_to_file("res://scenes/environmentalist.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/farmer.tscn")


func player3_click() -> void:
	if Global.player3 == "Comm":
		get_tree().change_scene_to_file("res://scenes/community.tscn")
	elif Global.player3 == "Econ":
		get_tree().change_scene_to_file("res://scenes/economist.tscn")
	elif Global.player3 == "Env":
		get_tree().change_scene_to_file("res://scenes/environmentalist.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/farmer.tscn")


func player4_click() -> void:
	if Global.player4 == "Comm":
		get_tree().change_scene_to_file("res://scenes/community.tscn")
	elif Global.player4 == "Econ":
		get_tree().change_scene_to_file("res://scenes/economist.tscn")
	elif Global.player4 == "Env":
		get_tree().change_scene_to_file("res://scenes/environmentalist.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/farmer.tscn")
