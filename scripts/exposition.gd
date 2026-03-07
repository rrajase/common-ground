extends Control


var text_page = 1
@onready var story_panel = $Panel/Story
@onready var text_reader = story_panel.create_tween()

func _ready() -> void:
	$Back.visible = false
	text_reader.tween_property(story_panel, "visible_characters", story_panel.get_total_character_count(), story_panel.text.length()*Global.CHAR_READ_RATE)

func _on_next_pressed() -> void:
	# reset tween
	if text_reader:
		text_reader.kill()
		text_reader = story_panel.create_tween()

	text_page += 1
	$Back.visible = true
	if text_page == 2:
		story_panel.visible_characters = 0
		story_panel.text = "[color=black]Therefore, in this game, you and your fellow community members will be exploring [color=brown]Multibenefit Land Repurposing[/color] around your community.\n\nThis is a way of retiring cropland and replacing that land with something that will have more positive effects on the [color=brown]success metrics[/color]: community, economy, environment, and land value.[/color]"
		text_reader.tween_property(story_panel, "visible_characters", story_panel.get_total_character_count(), story_panel.text.length()*Global.CHAR_READ_RATE)
		$Next.text = "Next"
	if text_page == 3:
		story_panel.visible_characters = 0
		story_panel.text = "[color=black]You will be portraying one of the following [color=brown]roles[/color]: Community Leader, Environmentalist, Green Economist, or Local Farmer. Each of these roles has a unique [b]goal and ability[/b].\n\nAssign roles to find out more![/color]"
		text_reader.tween_property(story_panel, "visible_characters", story_panel.get_total_character_count(), story_panel.text.length()*Global.CHAR_READ_RATE)
		$Next.text = "Assign Roles"
	if text_page == 4:
		#get_tree().change_scene_to_file("res://scenes/chooseRoles.tscn")
		get_tree().change_scene_to_file("res://scenes/roles.tscn")
	
func _on_back_pressed() -> void:
	# reset tween
	if text_reader:
		text_reader.kill()
		text_reader = story_panel.create_tween()
	
	text_page -= 1
	if text_page == 1:
		$Back.visible = false
		story_panel.visible_characters = 0
		story_panel.text = "[color=black]You currently live in [color=brown]Townsville[/color], a small community in California’s Central Valley. [color=brown]Agriculture[/color] currently dominates the local industry.\n\nHowever, current unsustainable agricultural practices, particularly perpetuated by large corporations, have led unlivable air quality and a severe lack of water. You and your community [color=brown]cannot sustainably live[/color] under these conditions.[/color]"
		text_reader.tween_property(story_panel, "visible_characters", story_panel.get_total_character_count(), story_panel.text.length()*Global.CHAR_READ_RATE)
		$Next.text = "Next"
		
	if text_page == 2:
		story_panel.visible_characters = 0
		story_panel.text = "[color=black]Therefore, in this game, you and your fellow community members will be exploring [color=brown]Multibenefit Land Repurposing[/color] around your community.\n\nThis is a way of retiring cropland and replacing that land with something that will have more positive effects on the [color=brown]success metrics[/color]: community, economy, environment, and land value.[/color]"
		$Next.text = "Next"
		text_reader.tween_property(story_panel, "visible_characters", story_panel.get_total_character_count(), story_panel.text.length()*Global.CHAR_READ_RATE)
	if text_page == 3:
		story_panel.text = "[color=black]You will be portraying one of the following [color=brown]roles[/color]: Community Leader, Environmentalist, Green Economist, or Local Farmer. Each of these roles has a unique [b]goal and ability[/b].\n\nAssign roles to find out more![/color]"
		$Next.text = "Assign Roles"
		text_reader.tween_property(story_panel, "visible_characters", story_panel.get_total_character_count(), story_panel.text.length()*Global.CHAR_READ_RATE)
