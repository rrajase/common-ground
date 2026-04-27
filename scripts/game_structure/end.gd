'''
Script for the Game End Screen: End.tscn
'''

extends Control

const StartScreen = preload("res://scripts/game_structure/start.gd")

# Text for team winning/losing game
var win = ["YOU WIN!","You build Multibenefit Land Repurposing projects around Townsville and notice the benefits. Agricultural practices are now more sustainable. The air and water are cleaner, the local economy is transformed and thriving, and the community is happier and healthier! You look forward to many more years continuing to better your beloved town."]
var lose = ["YOU LOSE!","While you tried your best to help your community, unsustainable agricultural practices and extreme weather events have led you to have to leave your beloved town. You still dream about what Townsville could have been. Play again to try!"]

# Get nodes of crowns and individual win labels
@onready var commCrown: TextureRect = $Panel/crowns/comm_crown
@onready var envCrown: TextureRect = $Panel/crowns/env_crown
@onready var econCrown: TextureRect = $Panel/crowns/econ_crown
@onready var farmerCrown: TextureRect = $Panel/crowns/farmer_crown

@onready var commLabel: Panel = $Panel/crowns/comm_crown/Panel2
@onready var envLabel: Panel = $Panel/crowns/env_crown/Panel2
@onready var econLabel: Panel = $Panel/crowns/econ_crown/Panel2
@onready var farmerLabel: Panel = $Panel/crowns/farmer_crown/Panel2

# Get nodes of crown shadows
@onready var commCrown2: TextureRect = $Panel/crowns/comm_crown2
@onready var envCrown2: TextureRect = $Panel/crowns/env_crown2
@onready var econCrown2: TextureRect = $Panel/crowns/econ_crown2
@onready var farmerCrown2: TextureRect = $Panel/crowns/farmer_crown2

# Get nodes of text
@onready var win_text: Label = $Panel/win_text
@onready var explanation_text: Label = $Panel/explanation_panel/explanation
@onready var text_reader = explanation_text.create_tween()

# Get node of metric table
@onready var metrics_panel: Panel = $Panel/MetricsPanel
@onready var metrics_vbox: VBoxContainer = $Panel/MetricsPanel/PanelMargin/MetricsVBox

# Kepp track of metric values
var _metric_rows: Array[Control] = []
var _progress_bars: Array[Dictionary] = []
var _bar_overlays: Array[Dictionary] = []

func _ready() -> void:
	# Display metric values
	_build_metric_rows()
	StartScreen.position_all_bar_extras.bind(_bar_overlays).call_deferred()
	_animate_metrics_entrance()

	# Start with each individual win crown and label as invisible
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

	### Decide game and role win results
	
	# Game win!
	if Global.community >= Global.community_goal and Global.economy >= Global.economy_goal and Global.environment >= Global.environment_goal and Global.landvalue >= Global.landvalue_goal:
		# Win music
		
		AudioManager.music_down = true
		AudioManager.play_music(AudioManager.WIN_MUSIC)
		AudioManager.play("end_win")
		
		# Display win text
		win_text.text = "YOU WIN!"
		explanation_text.text = "You build Multibenefit Land Repurposing projects around Townsville and notice the benefits. Agricultural practices are now more sustainable. The air and water are cleaner, the local economy is transformed and thriving, and the community is happier and healthier! You look forward to many more years continuing to better your beloved town."
		
		## Display individual wins
		# Comm win!
		if Global.community >= Global.ROLES["comm"]["goal_value"]:
			commCrown.visible = true
			commCrown2.visible = true
		# Econ win!
		if Global.economy >= Global.ROLES["econ"]["goal_value"]:
			econCrown.visible = true
			econCrown2.visible = true
		# Env win!
		if Global.environment >= Global.ROLES["env"]["goal_value"]:
			envCrown.visible = true
			envCrown2.visible = true
		# Farm win!
		if Global.landvalue >= Global.ROLES["farm"]["goal_value"]:
			farmerCrown.visible = true
			farmerCrown2.visible = true
	# Game lose :(
	else:
		# Lose music
		AudioManager.music_down = true
		AudioManager.play_music(AudioManager.LOSE_MUSIC)
		AudioManager.play("end_lose")
		
		# Display lose text, individual wins not possible
		win_text.text = "YOU LOSE"
		explanation_text.text = "While you tried your best to help your community, detrimental effects from agricultural practices and extreme weather events have led you to have to leave your beloved town. You still dream about what Townsville could have been. Play again to try!"
	
	# Add text scroll
	text_reader.tween_property(explanation_text, "visible_characters", explanation_text.get_total_character_count(), explanation_text.text.length()*Global.CHAR_READ_RATE)

	### Animate crowns
	while true:
		# Add tweens (animations)
		var commTween = get_tree().create_tween().set_ease(Tween.EASE_OUT)
		var envTween = get_tree().create_tween().set_ease(Tween.EASE_OUT)
		var econTween = get_tree().create_tween().set_ease(Tween.EASE_OUT)
		var farmTween = get_tree().create_tween().set_ease(Tween.EASE_OUT)
		
		# Pulse larger
		commTween.tween_property(commCrown2, "scale", Vector2(1.1,1.1), 0.4)
		envTween.tween_property(envCrown2, "scale", Vector2(1.1,1.1), 0.4)
		econTween.tween_property(econCrown2, "scale", Vector2(1.1,1.1), 0.4)
		farmTween.tween_property(farmerCrown2, "scale", Vector2(1.1,1.1), 0.4)
		
		# Wait for pulse to finish
		await get_tree().create_timer(0.5).timeout
		
		# Reset animation
		commTween.kill()
		envTween.kill()
		econTween.kill()
		farmTween.kill()
		commTween = get_tree().create_tween().set_ease(Tween.EASE_OUT)
		envTween = get_tree().create_tween().set_ease(Tween.EASE_OUT)
		econTween = get_tree().create_tween().set_ease(Tween.EASE_OUT)
		farmTween = get_tree().create_tween().set_ease(Tween.EASE_OUT)
		
		# Pulse smaller
		commTween.tween_property(commCrown2, "scale", Vector2.ONE, 0.4)
		envTween.tween_property(envCrown2, "scale", Vector2.ONE, 0.4)
		econTween.tween_property(econCrown2, "scale", Vector2.ONE, 0.4)
		farmTween.tween_property(farmerCrown2, "scale", Vector2.ONE, 0.4)
		
		# Wait for pulse to finish
		await get_tree().create_timer(0.5).timeout
		
		# Reset animation
		commTween.kill()
		envTween.kill()
		econTween.kill()
		farmTween.kill()

func playAgain() -> void:
	# RESET ALL GLOBAL VARS
	Global.player1 = ""
	Global.player2 = ""
	Global.player3 = ""
	Global.player4 = ""

	Global.community = 0
	Global.economy = 0
	Global.environment = 0
	Global.landvalue = 25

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
	get_tree().change_scene_to_file("res://scenes/game_structure/MainMenu.tscn")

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

# Build metric table
func _build_metric_rows() -> void:
	var values := {
		"comm": {"v": Global.community, "g": Global.community_goal, "rg": Global.ROLES["comm"]["goal_value"]},
		"env":  {"v": Global.environment, "g": Global.environment_goal, "rg": Global.ROLES["env"]["goal_value"]},
		"econ": {"v": Global.economy, "g": Global.economy_goal, "rg": Global.ROLES["econ"]["goal_value"]},
		"lv":   {"v": Global.landvalue, "g": Global.landvalue_goal, "rg": Global.ROLES["farm"]["goal_value"]},
	}
	var font = load("res://assets/fonts/Terminal-Grotesque-master/terminal-grotesque.ttf")

	for def in StartScreen.METRIC_DEFS:
		var d = values[def["key"]]
		var row = StartScreen.create_metric_row(def, font, d["v"], d["g"], d["rg"], _progress_bars, _bar_overlays)
		# Compact row height for end screen
		var hbox = row.get_child(0)
		if hbox:
			hbox.custom_minimum_size.y = 42
		metrics_vbox.add_child(row)
		_metric_rows.append(row)

	# Divider before fund
	var divider := ColorRect.new()
	divider.custom_minimum_size = Vector2(0, 2)
	divider.color = Color(0.549, 0.251, 0.125, 0.35)
	metrics_vbox.add_child(divider)
	_metric_rows.append(divider)

	# Fund row
	var fund_row = StartScreen.create_fund_row(font)
	fund_row.custom_minimum_size.y = 42
	metrics_vbox.add_child(fund_row)
	_metric_rows.append(fund_row)


func _animate_metrics_entrance() -> void:
	# Hide rows initially
	metrics_panel.self_modulate.a = 0
	for row in _metric_rows:
		row.modulate.a = 0

	var tw := create_tween()

	# Panel background fades in
	tw.tween_property(metrics_panel, "self_modulate:a", 1.0, 0.3).set_delay(0.2)
	# Each metric row fades in, staggered
	for i in _metric_rows.size():
		var row = _metric_rows[i]
		tw.parallel().tween_property(row, "modulate:a", 1.0, 0.25) \
			.set_delay(0.35 + 0.06 * i) \
			.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	# Progress bars fill up
	var bar_start_delay := 0.35 + 0.06 * _metric_rows.size()
	for i in _progress_bars.size():
		var info = _progress_bars[i]
		tw.parallel().tween_property(info["bar"], "value", info["target"], 0.5) \
			.set_delay(bar_start_delay + 0.08 * i) \
			.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
