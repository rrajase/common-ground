extends Control

@onready var winning_card: Button = $VBoxContainer/HBoxContainer/MarginContainer/WinningCard
@onready var story_label:Label  = $VBoxContainer/HBoxContainer/StoryPanel/Story
@onready var land_label: Label = $VBoxContainer/LandLabel

var card_data = Global.winning_card_data

func _ready() -> void:
	AudioManager.play_music(AudioManager.SUMMARY_MUSIC)
	winning_card.populate(card_data)
	set_text()
	#get_tree().change_scene_to_file("res://scenes/Summary.tscn")

func set_text() -> void:
	AudioManager.stop()
	if Global.winning_card_land == 2:
		land_label.text = "On Big Ag & Co. land"
	if Global.winning_card_land == 3:
		land_label.text = "On Local Farmland"
	if Global.winning_card_land == 4:
		land_label.text = "On Abandoned Land"
	
	if card_data.name == "Agroecology Practices":
		AudioManager.play("agroecology_practices")
		story_label.text = "You start to implement more sustainable farming practices in Townsville and immediately see a difference in the community and its residents. \nThe air quality is better with reduced pesticides and the soil is richer and more nutrient filled from the compost you laid down, leading to healthier crops."
	elif card_data.name == "Floodplain Restoration":
		AudioManager.play("floodplain_restoration")
		story_label.text = "Townsville was built adjacent to a historic floodplain that has more recently been used for agricultural land. However, that doesn’t mean the area isn’t still prone to flooding.\nRestoring this floodplain improves water security and proves a buffer for any potential floods!"
	elif card_data.name == "Green Areas / Parks":
		AudioManager.play("green_areas_parks")
		story_label.text = "A new park built in Townsville provides the community with an area in which children can play and adults can spend quality time outside of work or the home.\nThis leads to both mental and physical health benefits for the community. The increase of green areas around the community also provide relief from heatwaves in the summer!"
	elif card_data.name == "Rangeland":
		AudioManager.play("rangeland")
		story_label.text = "You decide to set aside some land in Townsville for livestock to graze on. This is a cheap and sustainable way to feed livestock and save water in the community.\nBecause you don’t have to irrigate this land anymore, you have more water in reserve in case of a drought!"
	elif card_data.name == "Solar Panels & Energy Storage":
		AudioManager.play("solar_panels")
		story_label.text = "Community solar panels in the sunny Central Valley creates more affordable and more sustainable energy for the community in Townsville.\nThe shade provided by the panels can help crops and other plants survive the worst of the heat, mitigating heatwaves in the community."
	elif card_data.name == "Stormwater Basin":
		AudioManager.play("stormwater_basin")
		story_label.text = "Building a stormwater basin in Townsville allows you to capture water when it does rain and releases the water at a slower rate.\nNot only does this help recharge some of the groundwater in the community, but it helps prevent damage occurring when floods do happen."
	elif card_data.name == "Water Treatment Facility":
		AudioManager.play("water_treatment_facility")
		story_label.text = "Building a water treatment facility in Townsville cost a lot, but with big benefits! Now the town has access to a reliable source of pure drinking water.\nThe facility also creates new job opportunities for the residents of Townsville, expanding economic diversity in the community."
	elif card_data.name == "Wetland Restoration":
		AudioManager.play("wetland_restoration")
		story_label.text = "You restore some of the wetlands surrounding Townsville and notice that it provides habitat for local wildlife such as herons, turtles, and frogs.\nIt also helps retain water in the community, providing protection against droughts."
	 
	var text_reader = story_label.create_tween()
	text_reader.tween_property(story_label, "visible_characters", story_label.get_total_character_count(), story_label.text.length()*Global.CHAR_READ_RATE)

func _on_summary_pressed() -> void:
	AudioManager.stop()
	get_tree().change_scene_to_file("res://scenes/events/EventScene.tscn")
