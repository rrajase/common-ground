extends Control

@onready var weatherIcon = $MarginContainer/VBoxContainer/HboxInfo/WeatherIcon
@onready var grid = $MarginContainer/VBoxContainer/HboxInfo/GridAnchor
@onready var projectCard = $MarginContainer/VBoxContainer/HboxInfo/ProjectCard
@onready var subtitle = $MarginContainer/VBoxContainer/Subtitle/MarginContainer/Label
@onready var story = $MarginContainer/VBoxContainer/HboxInfo/StoryPanel/Margin/VBox/Story
@onready var nextButton = $MarginContainer/VBoxContainer/Next

# shared tween for text scrolling
var subtitle_tween: Tween = null
var story_tween: Tween = null
var projectVisited: bool = true
var weatherVisited: bool = false
var unrepVisited: bool = false

func _ready() -> void:
	nextButton.modulate.a = 0
	scroll_text(subtitle, subtitle_tween)
	scroll_text(story, story_tween)
	
func _on_project_button_pressed() -> void:
	projectCard.visible = true
	weatherIcon.visible = false
	grid.visible = false
	
	subtitle.text = "You built a Water Treatment Facility on Big Ag & Co. land"
	story.text = "Building a water treatment facility in Townsville cost a lot, but with big benefits! Now the town has access to a reliable source of pure drinking water. The facility also creates new job opportunities for the residents of Townsville, expanding economic diversity in the community."
	if projectVisited:
		subtitle.visible_characters = -1
		story.visible_characters = -1
	else:
		scroll_text(subtitle, subtitle_tween)
		scroll_text(story, story_tween)
		projectVisited = true
		update_next_button()

func _on_weather_button_pressed() -> void:
	projectCard.visible = false
	weatherIcon.visible = true
	grid.visible = false
	
	subtitle.text = "Townsville had a flood this year"
	story.text = "The few rains Townsville gets have been getting heavier and longer. The current infrastructure can’t handle these rains, so we see floods every now and then."
	if weatherVisited:
		subtitle.visible_characters = -1
		story.visible_characters = -1
	else:
		scroll_text(subtitle, subtitle_tween)
		scroll_text(story, story_tween)
		weatherVisited = true
		update_next_button()

func _on_land_button_pressed() -> void:
	projectCard.visible = false
	weatherIcon.visible = false
	grid.visible = true
	
	subtitle.text = "There remain 20 tiles of unrepurposed land."
	story.text = "4 tiles of Abandoned Land \nwith no per-round effects \n\n8 tiles of Local Farmer's Land \nwith per-round effects of -1 to community and environment, +1 to economy and farmer's land value \n\n12 tiles of Big Ag & Co. Land \nwith per-round effects of -1 to all metrics"
	if unrepVisited:
		subtitle.visible_characters = -1
		story.visible_characters = -1
	else:
		scroll_text(subtitle, subtitle_tween)
		scroll_text(story, story_tween)
		unrepVisited = true
		update_next_button()

func scroll_text(node, tween) -> void:
   	# cancel previous scroll so it doesn't interfere with new scroll
	if tween:
		tween.kill()  
	node.visible_characters = 0
	tween = node.create_tween()
	tween.tween_property(node, "visible_characters", node.get_total_character_count(), node.text.length() * Global.CHAR_READ_RATE)

# make next button visible only if all effect types have been seen
func update_next_button() -> void:
	if projectVisited and weatherVisited and unrepVisited:
		nextButton.modulate.a = 1
	#nextButton.visible = projectVisited and weatherVisited and unrepVisited
