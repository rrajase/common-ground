extends Node

@onready var round_manager = $RoundManager

#Called when node enters the scene
func _ready():
	if Global.current_round == 1:
		AudioManager.play_music(AudioManager.TUTORIAL_MUSIC)
		# wait until objective and explore is finished
		await show_objective_and_explore()
	start_game()


func start_game():
	#print("Game started – round %d" % Global.current_round)
	round_manager.start_round(Global.current_round)


func show_objective_and_explore():
	# Show objective
	#print("Showing game Objective")
	# Make objective visible in game_screen
	var objective = get_node("GameScreen/ObjectiveBox")
	var start = get_node("GameScreen/ObjectiveBox/MarginContainer/Objective/Start")
	var round_label = get_node("GameScreen/Background/RoundLabel")
	var textbox_text = get_node("GameScreen/Background/textbox/top_text")
	var textbox_next = get_node("GameScreen/Background/textbox/next_button")
	var grayed_card = get_node("GameScreen/Background/select_card_panel")
	var grayed_card_text = get_node("GameScreen/Background/select_card_panel/select_card_text")
	var abstain_button = get_node("GameScreen/Background/AbstainButton")
	var explore = get_node("GameScreen/ExploreScreen")
	var grid_scene = get_node("GameScreen/GridAnchor/GridScene")
	var layer_highlighter = get_node("GameScreen/GridAnchor/GridScene/LayerHighlighter")
	var cardboxtab = get_node("GameScreen/cardbox/tab")
	
	cardboxtab.visible = false
	textbox_next.disabled = false
	abstain_button.visible = false

	round_label.visible = false # hide round label since it'll say "x out of 4"
	#objective.visible = true
	#objective = false # no longer need to see objective
	# Wait for button to continue
	#await start.pressed  
	
	print("in Explore phase")
	explore.visible = true
	explore.set_explore_active(true)
	layer_highlighter.set_hover_enabled(true)
	# show explore page
	const explore_text = "Welcome to Townsville! Hover and click on the land around your town to explore it. Click 'Next' when you're ready to start the game!"
	textbox_text.text = explore_text
	grayed_card_text.text = "Click on an area of land to learn more about it"
	grayed_card.size = Vector2(278, 480)
	var text_reader = textbox_text.create_tween()
	text_reader.tween_property(textbox_text, "visible_characters", textbox_text.get_total_character_count(), textbox_text.text.length()*Global.CHAR_READ_RATE)
	textbox_next.visible = true

	await textbox_next.pressed
	print("textbox_next pressed")
	# hide and show the right things
	explore.set_explore_active(false)
	cardboxtab.visible = true
	explore.visible = false
	textbox_next.visible = false 
	round_label.visible = true 
	abstain_button.visible = true
	objective.visible = false
	# reset grayed card text and position
	grayed_card_text.text = "Select a land repurposing card to see more info"
	grayed_card.size = Vector2(278,350)
	
