'''
Script for the Game End Screen: End.tscn
'''

extends Control

# Text for team winning/losing game
var win = ["YOU WIN!","You build Multibenefit Land Repurposing Projects around Townsville and notice the benefits. The air and water is cleaner, the economy is healthier, and the community is happier! You look forward to many more years continuing to better your beloved town."]
var lose = ["YOU LOSE!","While you tried your best to help your community, detrimental effects from agricultural practices and extreme weather events have led you to have to leave your beloved town. You still dream about what Townsville could have been. Play again to try!"]

# Get nodes of crowns and individual win labels
@onready var commCrown: TextureRect = $Panel/crowns/comm_crown
@onready var envCrown: TextureRect = $Panel/crowns/env_crown
@onready var econCrown: TextureRect = $Panel/crowns/econ_crown
@onready var farmerCrown: TextureRect = $Panel/crowns/farmer_crown

@onready var commCrown2: TextureRect = $Panel/crowns/comm_crown2
@onready var envCrown2: TextureRect = $Panel/crowns/env_crown2
@onready var econCrown2: TextureRect = $Panel/crowns/econ_crown2
@onready var farmerCrown2: TextureRect = $Panel/crowns/farmer_crown2

@onready var commLabel: Panel = $Panel/crowns/comm_crown/Panel2
@onready var envLabel: Panel = $Panel/crowns/env_crown/Panel2
@onready var econLabel: Panel = $Panel/crowns/econ_crown/Panel2
@onready var farmerLabel: Panel = $Panel/crowns/farmer_crown/Panel2

@onready var win_text: Label = $Panel/win_text
@onready var explanation_text: Label = $Panel/explanation_panel/explanation
@onready var text_reader = explanation_text.create_tween()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Display metrics
	var commSum = get_node("Panel/Panel/Label7")
	var envSum = get_node("Panel/Panel/Label8")
	var landSum = get_node("Panel/Panel/Label9")
	var econSum = get_node("Panel/Panel/Label10")
	var fundSum = get_node("Panel/Panel/Label11")
	
	commSum.text = str(Global.community) + "/" + str(Global.community_goal)
	envSum.text = str(Global.environment) + "/" + str(Global.environment_goal)
	landSum.text = str(Global.landvalue) + "/" + str(Global.landvalue_goal)
	econSum.text = str(Global.economy) + "/" + str(Global.economy_goal)
	fundSum.text = str(Global.fund) + " coins"
	
	# Start with each individual win as invisible
	commCrown.visible = false
	envCrown.visible = false
	econCrown.visible = false
	farmerCrown.visible = false
	commCrown2.visible = false
	envCrown2.visible = false
	econCrown2.visible = false
	farmerCrown2.visible = false
	
	commLabel.visible = false
	envLabel.visible = false
	econLabel.visible = false
	farmerLabel.visible = false
	
	# Decide game and role win results
	if Global.community >= Global.community_goal and Global.economy >= Global.economy_goal and Global.environment >= Global.environment_goal and Global.landvalue >= Global.landvalue_goal:
		
		# Display win text
		win_text.text = "YOU WIN!"
		explanation_text.text = "You build Multibenefit Land Repurposing Projects around Townsville and notice the benefits. The air and water is cleaner, the economy is healthier, and the community is happier! You look forward to many more years continuing to better your beloved town."
		
		# Display individual wins
		if Global.community >= Global.ROLES["comm"]["goal_value"]:
			commCrown.visible = true
			commCrown2.visible = true
		if Global.economy >= Global.ROLES["econ"]["goal_value"]:
			econCrown.visible = true
			econCrown2.visible = true
		if Global.environment >= Global.ROLES["env"]["goal_value"]:
			envCrown.visible = true
			envCrown2.visible = true
		if Global.landvalue >= Global.ROLES["farm"]["goal_value"]:
			farmerCrown.visible = true
			farmerCrown2.visible = true
	else:
		# Display lose text, individual wins not possible
		win_text.text = "YOU LOSE"
		explanation_text.text = "While you tried your best to help your community, detrimental effects from agricultural practices and extreme weather events have led you to have to leave your beloved town. You still dream about what Townsville could have been. Play again to try!"
	
	text_reader.tween_property(explanation_text, "visible_characters", explanation_text.get_total_character_count(), explanation_text.text.length()*Global.CHAR_READ_RATE)
	
	# Animate crowns
	while true:
		# Create Tween Objects
		var commTween = get_tree().create_tween().set_ease(Tween.EASE_OUT)
		var envTween = get_tree().create_tween().set_ease(Tween.EASE_OUT)
		var econTween = get_tree().create_tween().set_ease(Tween.EASE_OUT)
		var farmTween = get_tree().create_tween().set_ease(Tween.EASE_OUT)
		
		# Pulse out
		commTween.tween_property(commCrown2, "scale", Vector2(1.1,1.1), 0.4) # get bigger 
		envTween.tween_property(envCrown2, "scale", Vector2(1.1,1.1), 0.4) # get bigger 
		econTween.tween_property(econCrown2, "scale", Vector2(1.1,1.1), 0.4) # get bigger 
		farmTween.tween_property(farmerCrown2, "scale", Vector2(1.1,1.1), 0.4) # get bigger 
		
		await get_tree().create_timer(0.5).timeout # wait for animation
		
		# Reset each tween object
		commTween.kill()
		envTween.kill()
		econTween.kill()	
		farmTween.kill()
		commTween = get_tree().create_tween().set_ease(Tween.EASE_OUT)
		envTween = get_tree().create_tween().set_ease(Tween.EASE_OUT)
		econTween = get_tree().create_tween().set_ease(Tween.EASE_OUT)
		farmTween = get_tree().create_tween().set_ease(Tween.EASE_OUT)
		
		# Pulse in
		commTween.tween_property(commCrown2, "scale", Vector2.ONE, 0.4) # get smaller
		envTween.tween_property(envCrown2, "scale", Vector2.ONE, 0.4) # get smaller
		econTween.tween_property(econCrown2, "scale", Vector2.ONE, 0.4) # get smaller
		farmTween.tween_property(farmerCrown2, "scale", Vector2.ONE, 0.4) # get smaller
		
		await get_tree().create_timer(0.5).timeout # wait for animation
		
		# Reset each tween object
		commTween.kill()
		envTween.kill()
		econTween.kill()
		farmTween.kill()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func playAgain() -> void:
	# RESET ALL GLOBAL VARS
	Global.player1 = ""
	Global.player2 = ""
	Global.player3 = ""
	Global.player4 = ""

	Global.community = 0
	Global.economy = 0
	Global.environment = 0
	Global.landvalue = 50

	Global.fund = 100

	Global.used_ability = Global.make_ability_dict()

	Global.winner = ["", "", ""]
	Global.chosen = []

	Global.current_round = 1

	# Proposals for the current round: Array of { "card_data": LandOptionCardData, "role_key": String, "role_name": String }
	Global.proposals = []

	# The winning LandOptionCardData for the current round
	Global.winning_card_data = null
	Global.winning_role_key = ""
	Global.winning_card_land = -1

	# Persisted winning cards across rounds: Array of { "card_data": LandOptionCardData, "local_position": Vector2 }
	Global.placed_cards = []

	Global.open_corp_tiles = 0
	Global.open_local_tiles = 0
	Global.open_abandoned_tiles = 0

	Global.double_environment = false
	Global.halve_cost = false
	
	# GO back to Main Menu
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")

# Show individual labels when each crown is hovered over
func pressCommCrown() -> void:
	$Panel/crowns/comm_crown/Panel2/Label.text = "YOU WIN!\nYou prioritized your community and improved their metrics to "+str(Global.community)+"/"+str(Global.ROLES["comm"]["goal_value"])
	commLabel.visible = true
	envLabel.visible = false
	econLabel.visible = false
	farmerLabel.visible = false


func pressEnvCrown() -> void:
	$Panel/crowns/env_crown/Panel2/Label.text = "YOU WIN!\nYou used your scientific knowledge to improve the environment to "+str(Global.environment)+"/"+str(Global.ROLES["env"]["goal_value"])
	envLabel.visible = true
	commLabel.visible = false
	econLabel.visible = false
	farmerLabel.visible = false


func pressEconCrown() -> void:
	$Panel/crowns/econ_crown/Panel2/Label.text = "YOU WIN!\nYou made money-smart choices and got the local economy to "+str(Global.economy)+"/"+str(Global.ROLES["econ"]["goal_value"])
	econLabel.visible = true
	commLabel.visible = false
	envLabel.visible = false
	farmerLabel.visible = false


func pressFarmCrown() -> void:
	$Panel/crowns/farmer_crown/Panel2/Label.text = "YOU WIN!\nYou made right choices to improve your land value to $"+str(Global.landvalue)+"/$"+str(Global.ROLES["farm"]["goal_value"])
	farmerLabel.visible = true
	commLabel.visible = false
	envLabel.visible = false
	econLabel.visible = false

func onX() -> void:
	commLabel.visible = false
	envLabel.visible = false
	econLabel.visible = false
	farmerLabel.visible = false
