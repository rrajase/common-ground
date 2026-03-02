extends Control

const all_assignments = [[1,2,3,4],[1,2,4,3],[1,3,2,4],[1,3,4,2],[1,4,2,3],[1,4,3,2],
						[2,1,3,4],[2,1,4,3],[2,3,1,4],[2,3,4,1],[2,4,1,3],[2,4,3,1],
						[3,2,1,4],[3,2,4,1],[3,1,2,4],[3,1,4,2],[3,4,2,1],[3,4,1,2],
						[4,2,3,1],[4,2,1,3],[4,3,2,1],[4,3,1,2],[4,1,2,3],[4,1,3,2],]
						

const assn_num_to_role = {
	1: "comm",
	2: "env",
	3: "econ",
	4: "farm",
}

const all_player_info = {
	"comm": {
		"name": "Community Leader",
		"texture": "res://assets/v1-pixel-art/player-comm.png",
		"goal": {
			"icon" : "res://assets/v1-pixel-art/icon-community.png",
			"val": "125",
			"color": "#347BE6",
		},
		"ability": "Once per game, use an extra vote.",
	},
	"env": {
		"name": "Environmentalist",
		"texture": "res://assets/v1-pixel-art/player-env.png",
		"goal": {
			"icon" : "res://assets/v1-pixel-art/icon-environment.png",
			"val": "125	   ",
			"color": "#388A15",
		},
		"ability": "Once per game, double a project's environmental score.",
	},
	"econ": {
		"name": "Green Economist",
		"texture": "res://assets/v1-pixel-art/player-econ.png",
		"goal": {
			"icon" : "res://assets/v1-pixel-art/icon-economy.png",
			"val": "125",
			"color": "#DB900D"
		},
		"ability": "Once per game, half the cost of a project.",
	},
	"farm": {
		"name": "Local Farmer",
		"texture": "res://assets/v1-pixel-art/player-farmer.png",
		"goal": {
			"icon" : "res://assets/v1-pixel-art/icon-farmvalue.png",
			"val": "175",
			"color": "#AD2727"
		},
		"ability": "Veto any project proposal on your land.",
	},
}

# get nodes for player info
@onready var p1_nodes = {
	"picture": $"4-person-display/player1/img",
	"panel": $"4-person-display/player1/Panel",
	"name": $"4-person-display/player1/Panel/VBoxContainer/name",
	"goal": {
		"icon": $"4-person-display/player1/Panel/VBoxContainer/goal/icon",
		"val": $"4-person-display/player1/Panel/VBoxContainer/goal/value"
	},
	"ability": $"4-person-display/player1/Panel/VBoxContainer/ability",
}
@onready var p2_nodes = {
	"picture": $"4-person-display/player2/img",
	"panel": $"4-person-display/player2/Panel",
	"name": $"4-person-display/player2/Panel/VBoxContainer/name",
	"goal": {
		"icon": $"4-person-display/player2/Panel/VBoxContainer/goal/icon",
		"val": $"4-person-display/player2/Panel/VBoxContainer/goal/value"
	},
	"ability": $"4-person-display/player2/Panel/VBoxContainer/ability",
}
@onready var p3_nodes = {
	"picture": $"4-person-display/player3/img",
	"panel": $"4-person-display/player3/Panel",
	"name": $"4-person-display/player3/Panel/VBoxContainer/name",
	"goal": {
		"icon": $"4-person-display/player3/Panel/VBoxContainer/goal/icon",
		"val": $"4-person-display/player3/Panel/VBoxContainer/goal/value"
	},
	"ability": $"4-person-display/player3/Panel/VBoxContainer/ability",
}
@onready var p4_nodes = {
	"picture": $"4-person-display/player4/img",
	"panel": $"4-person-display/player4/Panel",
	"name": $"4-person-display/player4/Panel/VBoxContainer/name",
	"goal": {
		"icon": $"4-person-display/player4/Panel/VBoxContainer/goal/icon",
		"val": $"4-person-display/player4/Panel/VBoxContainer/goal/value"
	},
	"ability": $"4-person-display/player4/Panel/VBoxContainer/ability",
}
@onready var all_player_nodes = [p1_nodes, p2_nodes, p3_nodes, p4_nodes]

# player info panel nodes
@onready var popup_info_nodes = {
	"base": $player_info_popup,
	"img": $player_info_popup/panel/VBoxContainer/HBoxContainer/TextureRect,
	"name": $player_info_popup/panel/VBoxContainer/HBoxContainer/name,
	"story": $player_info_popup/panel/VBoxContainer/story,
	"goal": $player_info_popup/panel/VBoxContainer/goal,
	"ability": $player_info_popup/panel/VBoxContainer/ability
}

# other nodes
@onready var top_label = $Label
@onready var roll_button = $Button
@onready var player_display = $"4-person-display"
@onready var next_button = $next

var players_assigned: bool = false
var assns = all_assignments.pick_random()

var script_queue = ["Give each player a number and then roll to assign roles!",
					"Assigning...",
					"Roles assigned! Click on a player to learn more about them."]
					
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# "give each player a number and roll"
	top_label.text = script_queue.pop_front()
	# hide character info panels
	for player in all_player_nodes:
		player["panel"].modulate.a = 0
	# hide next button
	next_button.visible = false
	# put display in center
	player_display.position = Vector2(87, 200)
	
# when roll button clicked, animate rolling, then go to roles_decided frame
func _on_roll() -> void:
	# animation loop choosing roles
	# change text "assigning..."
	top_label.text = script_queue.pop_front()
	# hide button
	roll_button.visible = false
	# randomly choose roles every 0.2 seconds x times
	for i in 15:
		roll_characters()
		await get_tree().create_timer(0.2).timeout
	roles_decided()

# 1 iteration of randomly choosing roles, will be called multiple times
func roll_characters() -> void:
	# get a random assignment
	assns = all_assignments.pick_random()
	# change all the textures
	p1_nodes["picture"].icon = load(all_player_info[assn_num_to_role[assns[0]]]["texture"])
	p2_nodes["picture"].icon = load(all_player_info[assn_num_to_role[assns[1]]]["texture"])
	p3_nodes["picture"].icon = load(all_player_info[assn_num_to_role[assns[2]]]["texture"])
	p4_nodes["picture"].icon = load(all_player_info[assn_num_to_role[assns[3]]]["texture"])

func roles_decided() -> void:
	# text: "roles decided!"
	top_label.text = script_queue.pop_front()
	
	# get random role assignments
	assns = all_assignments.pick_random() # array of a rand permutation of 1,2,3,4
	# set global variables
	Global.player1 = assn_num_to_role[assns[0]]
	Global.player2 = assn_num_to_role[assns[1]]
	Global.player3 = assn_num_to_role[assns[2]]
	Global.player4 = assn_num_to_role[assns[3]]
	# populate corresponding assignments
	for player_idx in range(4):
		# get the nodes and info for the player
		var player_info = all_player_info[assn_num_to_role[assns[player_idx]]]
		var player_nodes = all_player_nodes[player_idx]
		# populate text and textures
		player_nodes["picture"].icon = load(player_info["texture"])
		player_nodes["name"].text = player_info["name"]
		player_nodes["goal"]["icon"].texture = load(player_info["goal"]["icon"])
		player_nodes["goal"]["icon"].modulate = player_info["goal"]["color"]
		player_nodes["goal"]["val"].text = player_info["goal"]["val"]
		player_nodes["ability"].text = player_info["ability"]
	
	# tween to move display up and show panels
	var display_tween = create_tween()
	display_tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	display_tween.tween_property(player_display, "position", Vector2(87, 125), 0.6)
	# show player info panels
	# create tween for animating fade in of panels
	var tween1 = create_tween()
	var tween2 = create_tween()
	var tween3 = create_tween()
	var tween4 = create_tween()
	var panel_tweens = [tween1, tween2, tween3, tween4]
	# loop through list of tweens for animating fade in of panels
	for i in range(4):
		var panel_tween = all_player_nodes[i]
		panel_tweens[i].set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		panel_tweens[i].tween_property(panel_tween["panel"], "modulate", Color(1, 1, 1, 1), 0.6)
	
	# flip bool tracking if players have been assigned yet to activate hovering 
	players_assigned=true
	# show next button
	next_button.visible = true

func _on_next_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/Objective.tscn")

# show longer info popup of corresponding player when they're clicked
func show_popup(player_idx) -> void:
	# get player information 
	var role = assn_num_to_role[assns[player_idx-1]]
	var player_info = all_player_info[role]
	var text_info = all_player_text[role]
	# populate information
	popup_info_nodes["img"].texture = load(player_info["texture"])
	popup_info_nodes["name"].text = player_info["name"]
	popup_info_nodes["story"].text = text_info["story"]
	popup_info_nodes["goal"].text = text_info["goal"]
	popup_info_nodes["ability"].text = text_info["ability"]
	popup_info_nodes["goal"].modulate = player_info["goal"]["color"]
	popup_info_nodes["ability"].modulate = player_info["goal"]["color"]
	# show panel
	popup_info_nodes["base"].visible = true

# close the info popup
func _on_exit_button_pressed() -> void:
	popup_info_nodes["base"].visible = false


# button pressed for showing more info
func _on_p1_mouse_entered() -> void:
	if players_assigned:
		p1_nodes["picture"].modulate = Color(1.1,1.1,1.1)
		p1_nodes["panel"].modulate = Color(1.05,1.05,1.05)
func _on_p1_mouse_exited() -> void:
	if players_assigned:
		p1_nodes["picture"].modulate = Color(1,1,1)
		p1_nodes["panel"].modulate = Color(1,1,1)
func _on_p1_pressed() -> void:
	if players_assigned:
		show_popup(1)
	
func _on_p2_mouse_entered() -> void:
	if players_assigned:
		p2_nodes["picture"].modulate = Color(1.1,1.1,1.1)
		p2_nodes["panel"].modulate = Color(1.05,1.05,1.05)
func _on_p2_mouse_exited() -> void:
	if players_assigned:
		p2_nodes["picture"].modulate = Color(1,1,1)
		p2_nodes["panel"].modulate = Color(1,1,1)
func _on_p2_pressed() -> void:
	if players_assigned:
		show_popup(2)

func _on_p3_mouse_entered() -> void:
	if players_assigned:
		p3_nodes["picture"].modulate = Color(1.1,1.1,1.1)
		p3_nodes["panel"].modulate = Color(1.05,1.05,1.05)
func _on_p3_mouse_exited() -> void:
	if players_assigned:
		p3_nodes["picture"].modulate = Color(1,1,1)
		p3_nodes["panel"].modulate = Color(1,1,1)
func _on_p3_pressed() -> void:
	if players_assigned:
		show_popup(3)

func _on_p4_mouse_entered() -> void:
	if players_assigned:
		p4_nodes["picture"].modulate = Color(1.1,1.1,1.1)
		p4_nodes["panel"].modulate = Color(1.05,1.05,1.05)
func _on_p4_mouse_exited() -> void:
	if players_assigned:
		p4_nodes["picture"].modulate = Color(1,1,1)
		p4_nodes["panel"].modulate = Color(1,1,1)
func _on_p4_pressed() -> void:
	if players_assigned:
		show_popup(4)
		
# info panel text, put at bottom to get out of way
const all_player_text = {
	"env": {
		"story": "You strongly believe that we can all live in harmony: humans, technology, and the environment. And in Townsville, the biggest threat to this harmony is the increasing use of unsustainable farming practices. One thing you are hoping to provide in this project is a well-needed scientific and environmental background. You want to keep everyone on track to remember why we are here: to bring back fertile land and healthy air and water.",
		"goal": "Goal: Get the environment metric to 125",
		"ability": "Ability: Once per game, you can double a  projects’s environmental score."
	},
	"comm": {
		"story": "You were ecstatic when you could take over the community center for your hometown you love so much. Now it's time to use your authority for good by repurposing land around the town and bringing back spaces for kids to run and people to form connections, just like when you were growing up. We can also help bring back local agricultural culture by getting resources back in the hands of the town.",
		"goal": "Goal: Get the community well-being metric to 125",
		"ability": "Ability: Once per game, your vote counts as two votes",
	},
	"econ": {
		"story": "After graduating with your business degree many years ago, you couldn’t help but feel unease about the lack of focus on sustainability in your courses. Through Townsville’s struggling economy, we can see firsthand how unsustainable practices harm their business model. You firmly believe you can increase the quality of life for the residents by introducing new business and keeping things green.",
		"goal": "Goal: Get the economy metric to 125",
		"ability": "Ability: Once per game, you can half the cost of a project",
	},
	"farm": {
		"story": "You and your family have been here for generations now, and have quite the impressive farm to show for it if you do say so yourself. However, it has been getting a bit harder to get by as Big Farm Co. encroaches more and more on your land and resources. You would love to see a change for the better, and there need to be people who know what it actually means to run a business making these changes.",
		"goal": "Goal: Increase your land value to 150",
		"ability": "Ability: You can veto any land proposal on your land"
	}
}
