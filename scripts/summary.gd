extends Node


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	get_node("Panel/Button3").visible = false
	if Global.current_round == Global.MAX_ROUNDS:
		get_node("Panel/Button2").visible = false
		get_node("Panel/Button3").visible = true
	Global.chosen.append(Global.winner) # add card to previous winners
	var win = Global.winning_card_data
	
	if win == null:
		print("No proposal chosen.")
		return

	# Per-round effects from ALL previously placed cards (not this round's winner)
	for i in range(Global.placed_cards.size() - 1):
		var card = Global.placed_cards[i]["card_data"]
		Global.environment += card.per_round_env
		Global.community += card.per_round_comm
		Global.economy += card.per_round_econ

	# One-time effects of this round's winner
	Global.environment += win.env
	Global.community += win.comm
	Global.economy += win.econ
	Global.landvalue += win.land_value
	Global.fund -= win.cost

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

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func next() -> void:
	Global.current_round += 1
	get_tree().change_scene_to_file("res://scenes/start.tscn")


func end() -> void:
	get_tree().change_scene_to_file("res://scenes/End.tscn")
