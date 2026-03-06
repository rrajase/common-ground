extends Node

@onready var round_manager = $RoundManager

# get nodes for exploration highlights
@onready var aband_land_area = get_node("GameScreen/GridAnchor/GridScene/abandlandarea")
@onready var local_farm_area = get_node("GameScreen/GridAnchor/GridScene/localfarmarea")
@onready var bigag_area = get_node("GameScreen/GridAnchor/GridScene/bigagarea")
@onready var town_area = get_node("GameScreen/GridAnchor/GridScene/townarea")
@onready var all_areas = [aband_land_area, local_farm_area, bigag_area, town_area]
@onready var select_card_panel = get_node("GameScreen/Background/select_card_panel")

func _ready():
	for area in all_areas:
		area.visible = false
	select_card_panel.visible = false
	if Global.current_round == 1:
		await show_objective_and_explore()
		print("ended obj and explore")
	start_game()


func start_game():
	print("Game started – round %d" % Global.current_round)
	round_manager.start_round(Global.current_round)


func show_objective_and_explore():
	# Show objective
	print("Showing game Objective")
	# Make objective visible in game_screen
	var objective = get_node("GameScreen/ObjectiveBox")
	var start = get_node("GameScreen/ObjectiveBox/MarginContainer/Objective/Start")
	var round_label = get_node("GameScreen/Background/RoundLabel")
	var textbox_text = get_node("GameScreen/Background/textbox/top_text")
	var textbox_next = get_node("GameScreen/Background/textbox/next_button")
	var abstain_button = get_node("GameScreen/Background/AbstainButton")
	textbox_next.disabled = false
	abstain_button.visible = false

	round_label.visible = false # hide round label since it'll say "x out of 4"
	objective.visible = true
	#objective = false # no longer need to see objective
	# Wait for button to continue
	await start.pressed  
	
	print("in Explore phase")
	# show explore page
	const explore_text = "Welcome to Townsville! Hover on the land around your town to explore it. Click 'Next' when you're ready to start the game!"
	textbox_text.text = explore_text
	var text_reader = textbox_text.create_tween()
	text_reader.tween_property(textbox_text, "visible_characters", textbox_text.get_total_character_count(), textbox_text.text.length()*Global.CHAR_READ_RATE)
	textbox_next.visible = true
	for area in all_areas:
		area.visible = true

	await textbox_next.pressed
	print("textbox_next pressed")
	# hide and show the right things
	for area in all_areas:
		area.visible = false
	textbox_next.visible = false 
	round_label.visible = true 
	select_card_panel.visible = true
	abstain_button.visible = true
	objective.visible = false
	
