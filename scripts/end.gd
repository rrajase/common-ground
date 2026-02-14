extends Control

var win = ["YOU WIN!","Good Job! \n\n Through your strategic planning,\nyou were able to improve the town\nto the required thresholds."]
var lose = ["YOU LOSE!","I'm Sorry. \n\n Unfortunately, you did not\nprioritize all of your metrics.\nPlay again to try!"]

@onready var commCrown: Button = $Panel/crowns/comm_crown
@onready var envCrown: Button = $Panel/crowns/env_crown
@onready var econCrown: Button = $Panel/crowns/econ_crown
@onready var farmerCrown: Button = $Panel/crowns/farmer_crown

@onready var commLabel: Panel = $Panel/crowns/comm_crown/Panel2
@onready var envLabel: Panel = $Panel/crowns/env_crown/Panel2
@onready var econLabel: Panel = $Panel/crowns/econ_crown/Panel2
@onready var farmerLabel: Panel = $Panel/crowns/farmer_crown/Panel2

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
	
	# Decide game and role win results
	commCrown.visible = false
	envCrown.visible = false
	econCrown.visible = false
	farmerCrown.visible = false
	
	commLabel.visible = false
	envLabel.visible = false
	econLabel.visible = false
	farmerLabel.visible = false
	
	# var community_goal = 25
	# var economy_goal = 25
	# var environment_goal = 25
	# var landvalue_goal = 60
	if Global.community >= Global.community_goal and Global.economy >= Global.economy_goal and Global.environment >= Global.environment_goal and Global.landvalue >= Global.landvalue_goal:
		get_node("Panel/Label3").text = win[0]
		get_node("Panel/Label2").text = win[1]
		#var communityLeader_goal = 30
		#var greenEconomist_goal = 30
		#var environmentalist_goal = 30
		#var localFarmer_goal = 60
		if Global.community >= Global.communityLeader_goal:
			commCrown.visible = true
		if Global.economy >= Global.greenEconomist_goal:
			econCrown.visible = true
		if Global.environment >= Global.environmentalist_goal:
			envCrown.visible = true
		if Global.landvalue >= Global.localFarmer_goal:
			farmerCrown.visible = true
	else:
		get_node("Panel/Label3").text = lose[0]
		get_node("Panel/Label2").text = lose[1]


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func playAgain() -> void:
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")


func pressCommCrown() -> void:
	$Panel/crowns/comm_crown/Panel2/Label.text = "YOU WIN!\n\nYou prioritized your community\nand improved their metrics to \n"+str(Global.community)+"/"+str(Global.communityLeader_goal)
	commLabel.visible = true
	envLabel.visible = false
	econLabel.visible = false
	farmerLabel.visible = false


func pressEnvCrown() -> void:
	$Panel/crowns/env_crown/Panel2/Label.text = "YOU WIN!\n\nYou used your scientific knowledge\nto improve the environment to "+str(Global.environment)+"/"+str(Global.environmentalist_goal)
	envLabel.visible = true
	commLabel.visible = false
	econLabel.visible = false
	farmerLabel.visible = false


func pressEconCrown() -> void:
	$Panel/crowns/econ_crown/Panel2/Label.text = "YOU WIN!\n\nYou made money-smart choices\nand got the local economy to "+str(Global.economy)+"/"+str(Global.greenEconomist_goal)
	econLabel.visible = true
	commLabel.visible = false
	envLabel.visible = false
	farmerLabel.visible = false


func pressFarmCrown() -> void:
	$Panel/crowns/farmer_crown/Panel2/Label.text = "YOU WIN!\n\nYou made right choices to\nimprove your land value to\n$"+str(Global.landvalue)+"/$"+str(Global.localFarmer_goal)
	farmerLabel.visible = true
	commLabel.visible = false
	envLabel.visible = false
	econLabel.visible = false


func onX() -> void:
	commLabel.visible = false
	envLabel.visible = false
	econLabel.visible = false
	farmerLabel.visible = false
