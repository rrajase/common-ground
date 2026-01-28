extends Node


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.chosen.append(Global.winner) # add card to previous winners
	
	var win # get initial changes of winner
	# add effects of each card
	for project in Global.chosen:
		var card # get card info of current projects
		if project == "Agroecology":
			card = preload("res://assets/cards/option_cards/data/Agroecology.tres")
		elif project == "FloodplainRestoration":
			card = preload("res://assets/cards/option_cards/data/FloodplainRestoration.tres")
		elif project == "GreenAreasParks":
			card = preload("res://assets/cards/option_cards/data/GreenAreasParks.tres")
		elif project == "Rangeland":
			card = preload("res://assets/cards/option_cards/data/Rangeland.tres")
		elif project == "SolarPanelsEnergyStorage":
			card = preload("res://assets/cards/option_cards/data/SolarPanelsEnergyStorage.tres")
		elif project == "StormwaterBasin":
			card = preload("res://assets/cards/option_cards/data/StormwaterBasin.tres")
		elif project == "WaterTreatmentFacility":
			card = preload("res://assets/cards/option_cards/data/WaterTreatmentFacility.tres")
		elif project == "WetlandRestoration":
			card = preload("res://assets/cards/option_cards/data/WetlandRestoration.tres")
		else:
			print("No proposal chosen.")
			return
			
		if project == Global.winner:
			win = card
		
		# Update metrics		
		Global.env += card.per_round_env
		Global.comm += card.per_round_comm
		Global.econ += card.per_round_econ
		
	Global.env += win.env
	Global.comm += win.comm
	Global.econ += win.econ
	Global.land += win.land_value
	Global.coins -= win.cost
	
	var commSum = get_node("Panel/Panel/Label7")
	var envSum = get_node("Panel/Panel/Label8")
	var landSum = get_node("Panel/Panel/Label9")
	var econSum = get_node("Panel/Panel/Label10")
	var fundSum = get_node("Panel/Panel/Label11")
	
	commSum.text = str(Global.comm) + "/25"
	envSum.text = str(Global.env) + "/25"
	landSum.text = str(Global.land) + "/60"
	econSum.text = str(Global.econ) + "/25"
	fundSum.text = str(Global.coins) + " coins"

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func next() -> void:
	get_tree().change_scene_to_file("res://scenes/start.tscn")
