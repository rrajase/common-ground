extends Control


var page_num = 1
@onready var story = $MarginContainer/VBoxContainer/Textbox/MarginContainer/VBoxContainer/Story
@onready var back_page_button = $MarginContainer/VBoxContainer/Textbox/MarginContainer/VBoxContainer/HBoxContainer/BackButton
@onready var next_page_button = $MarginContainer/VBoxContainer/Textbox/MarginContainer/VBoxContainer/HBoxContainer/NextButton
@onready var page_label = $MarginContainer/VBoxContainer/Textbox/MarginContainer/VBoxContainer/HBoxContainer/PageNum
@onready var next_button = $MarginContainer/VBoxContainer/Next
@onready var text_reader = story.create_tween()

var expo_text = ["null", # null to make text index line up with page numbers
				"[color=black]You currently live in [color=brown]Townsville[/color], a small community in California’s Central Valley. [color=brown]Agriculture[/color] currently dominates the local industry.\n\nHowever, current unsustainable agricultural practices, particularly perpetuated by large corporations, have led unlivable air quality and a severe lack of water. You and your community [color=brown]cannot sustainably live[/color] under these conditions.[/color]",
				"[color=black]Therefore, in this game, you and your fellow community members will be exploring [color=brown]Multibenefit Land Repurposing[/color] by building projects around your community.\n\nThis retires cropland and replaces it with something that will have positive effects on the following aspects: [color=%s]community well-being[/color], [color=%s]environment[/color], [color=%s]economy[/color], and [color=%s]land value[/color]. It can also alleviate the effects of [color=brown]severe weather[/color]—such as floods, droughts, and heatwaves—that Townsville may face.[/color]" %[Global.role_color('comm'), Global.role_color('env'), Global.role_color('econ'), Global.role_color('farm')],
				"[color=black]You will be playing as one of the following [color=brown]roles[/color]: [color=%s]Community Leader[/color], [color=%s]Environmentalist[/color], [color=%s]Green Economist[/color], or [color=%s]Local Farmer[/color]. Each of these roles has a unique [color=brown]goal and ability[/color].\n\n[color=black]Achieve your personal goal by the end of [color=brown]four rounds[/color]. However, keep a careful eye on all of the metrics! If any of them are [color=brown]below 50[/color] at the end of the game, then [color=brown]everybody loses! [/color] Also, watch out for [color=brown]floods, droughts, and heatwaves!" %[Global.role_color('comm'), Global.role_color('env'), Global.role_color('econ'), Global.role_color('farm')],
]

var page_visited = [null, false, false, false, false]

func _ready() -> void:
	#next_button.visible = false
	# hide next_scene button
	next_button.modulate.a = 0
	next_button.disabled = true
	page_visited[page_num] = true
	back_page_button.disabled = true
	text_reader.tween_property(story, "visible_characters", story.get_total_character_count(), story.text.length()*Global.CHAR_READ_RATE)
	AudioManager.play("exposition1")
	# disable howto button
	#var howto_button = get_node("MenuButtons/menu-buttons/help_button")
	#howto_button.disabled = true
	#await text_reader.finished
	#next_button.visible = true

func update_page() -> void:
	AudioManager.stop_vo()
	# play voiceover
	if page_num == 1:
		AudioManager.play("exposition1")
	elif page_num == 2:
		AudioManager.play("exposition2")
	elif page_num == 3:
		AudioManager.play("exposition3")
	page_label.text = "%d/3" % page_num
	story.text = expo_text[page_num]
	
	# tween text if not visited yet
	if page_visited[page_num] == false:
		# reset tween
		if text_reader:
			text_reader.kill()
			text_reader = story.create_tween()
		# tween text
		story.visible_characters = 0
		text_reader.tween_property(story, "visible_characters", story.get_total_character_count(), story.text.length()*Global.CHAR_READ_RATE)
		page_visited[page_num] = true
	else:
		if text_reader:
			text_reader.kill()
		story.visible_characters = -1
	
	# update page buttons based on current page
	# disable back button on first page
	if page_num == 1:
		back_page_button.disabled = true
	else:
		back_page_button.disabled = false
	# disable next button on last page
	if page_num == 3:
		next_page_button.disabled = true
	else:
		next_page_button.disabled = false
	
	# show Assign Roles on last page
	if page_num == 3:
		next_button.disabled = false
		next_button.modulate.a = 1

func _on_next_pressed() -> void:
	# update page and text
	page_num += 1
	update_page()
	
	#if text_page == 2:
		#story.visible_characters = 0
		#story.text = "[color=black]Therefore, in this game, you and your fellow community members will be exploring [color=brown]Multibenefit Land Repurposing[/color] around your community.\n\nThis is a way of retiring cropland and replacing that land with something that will have more positive effects on the following: community, economy, environment, and land value.[/color]"
		#text_reader.tween_property(story, "visible_characters", story.get_total_character_count(), story.text.length()*Global.CHAR_READ_RATE)
		#next_button.text = "Next"
	#
	#if text_page == 3:
		#story.visible_characters = 0
		#story.text = "[color=black]You will be playing as one of the following [color=brown]roles[/color]: [color=%s]Community Leader[/color], [color=%s]Environmentalist[/color], [color=%s]Green Economist[/color], or [color=%s]Local Farmer[/color]. Each of these roles has a unique [color=brown]goal and ability[/color].\n\nAssign roles to find out more![/color]" %[Global.role_color('comm'), Global.role_color('env'), Global.role_color('econ'), Global.role_color('farm')]
		#text_reader.tween_property(story, "visible_characters", story.get_total_character_count(), story.text.length()*Global.CHAR_READ_RATE)
		#next_button.text = "Assign Roles"

func _on_back_pressed() -> void:
	page_num -= 1
	update_page()
	## reset tween
	#next_button.visible = true
	#if text_reader:
		#text_reader.kill()
		#text_reader = story.create_tween()
	#
	#page_num -= 1
	#if page_num == 1:
		#back_page_button.disabled = true
		#story.visible_characters = 0
		#story.text = "[color=black]You currently live in [color=brown]Townsville[/color], a small community in California’s Central Valley. [color=brown]Agriculture[/color] currently dominates the local industry.\n\nHowever, current unsustainable agricultural practices, particularly perpetuated by large corporations, have led unlivable air quality and a severe lack of water. You and your community [color=brown]cannot sustainably live[/color] under these conditions.[/color]"
		#text_reader.tween_property(story, "visible_characters", story.get_total_character_count(), story.text.length()*Global.CHAR_READ_RATE)
		#next_button.text = "Next"
		#
	#if page_num == 2:
		#story.visible_characters = 0
		#story.text = "[color=black]Therefore, in this game, you and your fellow community members will be exploring [color=brown]Multibenefit Land Repurposing[/color] around your community.\n\nThis is a way of retiring cropland and replacing that land with something that will have more positive effects on the [color=brown]success metrics[/color]: community, economy, environment, and land value.[/color]"
		#next_button.text = "Next"
		#text_reader.tween_property(story, "visible_characters", story.get_total_character_count(), story.text.length()*Global.CHAR_READ_RATE)
	#
	#if page_num == 3:
		#story.text = "[color=black]You will be portraying one of the following [color=brown]roles[/color]: Community Leader, Environmentalist, Green Economist, or Local Farmer. Each of these roles has a unique [b]goal and ability[/b].\n\nAssign roles to find out more![/color]"
		#next_button.text = "Assign Roles"
		#text_reader.tween_property(story, "visible_characters", story.get_total_character_count(), story.text.length()*Global.CHAR_READ_RATE)


func _on_next_scene_pressed():
	AudioManager.stop_vo()
	#get_tree().change_scene_to_file("res://scenes/chooseRoles.tscn")
	get_tree().change_scene_to_file("res://scenes/exposition/roles.tscn")
	#await text_reader.finished
	#next_button.visible = true
