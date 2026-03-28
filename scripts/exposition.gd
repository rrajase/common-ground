extends Control


var text_page = 1
@onready var story = $Panel/StoryPanel/Margin/Story
@onready var back_button = $Back
@onready var next_button = $Next
@onready var text_reader = story.create_tween()

func _ready() -> void:
	#next_button.visible = false
	back_button.visible = false
	text_reader.tween_property(story, "visible_characters", story.get_total_character_count(), story.text.length()*Global.CHAR_READ_RATE)
	#await text_reader.finished
	#next_button.visible = true

func _on_next_pressed() -> void:
	# reset tween
	if text_reader:
		text_reader.kill()
		text_reader = story.create_tween()
	text_page += 1
	#next_button.visible = false
	back_button.visible = true
	if text_page == 2:
		story.visible_characters = 0
		story.text = "[color=black]Therefore, in this game, you and your fellow community members will be exploring [color=indigo]Multibenefit Land Repurposing[/color] around your community.\n\nThis is a way of retiring cropland and replacing that land with something that will have more positive effects on the following: community, economy, environment, and land value.[/color]"
		text_reader.tween_property(story, "visible_characters", story.get_total_character_count(), story.text.length()*Global.CHAR_READ_RATE)
		next_button.text = "Next"
	if text_page == 3:
		story.visible_characters = 0
		story.text = "[color=black]You will be playing as one of the following [color=indigo]roles[/color]: [color=%s]Community Leader[/color], [color=%s]Environmentalist[/color], [color=%s]Green Economist[/color], or [color=%s]Local Farmer[/color]. Each of these roles has a unique [color=indigo]goal and ability[/color].\n\nAssign roles to find out more![/color]" %[Global.role_color('comm'), Global.role_color('env'), Global.role_color('econ'), Global.role_color('farm')]
		text_reader.tween_property(story, "visible_characters", story.get_total_character_count(), story.text.length()*Global.CHAR_READ_RATE)
		next_button.text = "Assign Roles"
	if text_page == 4:
		#get_tree().change_scene_to_file("res://scenes/chooseRoles.tscn")
		get_tree().change_scene_to_file("res://scenes/roles.tscn")
	#await text_reader.finished
	#next_button.visible = true
	
func _on_back_pressed() -> void:
	# reset tween
	next_button.visible = true
	if text_reader:
		text_reader.kill()
		text_reader = story.create_tween()
	
	text_page -= 1
	if text_page == 1:
		back_button.visible = false
		story.visible_characters = 0
		story.text = "[color=black]You currently live in [color=indigo]Townsville[/color], a small community in California’s Central Valley. [color=indigo]Agriculture[/color] currently dominates the local industry.\n\nHowever, current unsustainable agricultural practices, particularly perpetuated by large corporations, have led unlivable air quality and a severe lack of water. You and your community [color=indigo]cannot sustainably live[/color] under these conditions.[/color]"
		text_reader.tween_property(story, "visible_characters", story.get_total_character_count(), story.text.length()*Global.CHAR_READ_RATE)
		next_button.text = "Next"
		
	if text_page == 2:
		story.visible_characters = 0
		story.text = "[color=black]Therefore, in this game, you and your fellow community members will be exploring [color=indigo]Multibenefit Land Repurposing[/color] around your community.\n\nThis is a way of retiring cropland and replacing that land with something that will have more positive effects on the [color=indigo]success metrics[/color]: community, economy, environment, and land value.[/color]"
		next_button.text = "Next"
		text_reader.tween_property(story, "visible_characters", story.get_total_character_count(), story.text.length()*Global.CHAR_READ_RATE)
	if text_page == 3:
		story.text = "[color=black]You will be portraying one of the following [color=indigo]roles[/color]: Community Leader, Environmentalist, Green Economist, or Local Farmer. Each of these roles has a unique [b]goal and ability[/b].\n\nAssign roles to find out more![/color]"
		next_button.text = "Assign Roles"
		text_reader.tween_property(story, "visible_characters", story.get_total_character_count(), story.text.length()*Global.CHAR_READ_RATE)
