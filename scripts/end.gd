extends Control

var win = ["YOU WIN!","Good Job! \n\n Through your strategic planning,\nyou were able to improve the town\nto the required thresholds."]
var lose = ["YOU LOSE!","I'm Sorry. \n\n Unfortunately, you did not\nprioritize all of your metrics.\nPlay again to try!"]

@onready var commCrown: Button = $Panel/crowns/comm_crown
@onready var envCrown: Button = $Panel/crowns/env_crown
@onready var econCrown: Button = $Panel/crowns/econ_crown
@onready var farmerCrown: Button = $Panel/crowns/farmer_crown

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	commCrown.visible = false
	envCrown.visible = false
	econCrown.visible = false
	farmerCrown.visible = false
	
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
