extends Node

# ACCESS THESE music tracks
const MENU_MUSIC = preload("res://assets/audio/music/SweetTrees.ogg")
const SUMMARY_MUSIC = preload("res://assets/audio/music/BackHome.ogg")
const TUTORIAL_MUSIC = preload("res://assets/audio/music/ReadyForAdventure.ogg")
const PROPOSAL_MUSIC = preload("res://assets/audio/music/BehindTheHouse.ogg")
const VOTING_MUSIC = preload("res://assets/audio/music/TimeToWork.ogg")


#AudioStreamPlayer for each sound
@onready var button_click = $SFX/ButtonClick
@onready var button_click_back = $SFX/ButtonClickBack
@onready var panel_maximize = $SFX/PanelMaximize
@onready var panel_minimize = $SFX/PanelMinimize
@onready var boardicon_drag = $SFX/BoardIconDrag
@onready var boardicon_drop = $SFX/BoardIconDrop
@onready var button_hover = $SFX/ButtonHover
@onready var power_up = $SFX/PowerUp
@onready var dice_roll = $SFX/DiceRoll
@onready var fail = $SFX/Fail
@onready var flood = $SFX/Flood
@onready var heatwave = $SFX/Heatwave

# Voiceovers
@onready var exposition1 = $VO/Exposition1
@onready var exposition2 = $VO/Exposition2
@onready var exposition3 = $VO/Exposition3
@onready var community_leader_bio = $VO/CommunityLeaderBio
@onready var local_farmer_bio = $VO/LocalFarmerBio
@onready var green_economist_bio = $VO/GreenEconomistBio
@onready var environmentalist_bio = $VO/EnvironmentalistBio
@onready var agroecology_practices = $VO/AgroecologyPractices
@onready var floodplain_restoration = $VO/FloodplainRestoration
@onready var green_areas_parks = $VO/GreenAreasParks
@onready var rangeland = $VO/Rangeland
@onready var solar_panels = $VO/SolarPanels
@onready var stormwater_basin = $VO/StormwaterBasin
@onready var water_treatment_facility = $VO/WaterTreatmentFacility
@onready var wetland_restoration = $VO/WetlandRestoration

# Music
@onready var music1 = $MUSIC/Music1
@onready var music2 = $MUSIC/Music2

var current_music : AudioStreamPlayer
var fade_duration = 1.5

var sounds = {}

var connected_buttons = []

func _ready():
	#assign any new sounds here
	sounds = {
		"no_sound": null,
		"button_click": button_click,
		"button_click_back": button_click_back,
		"panel_maximize": panel_maximize,
		"panel_minimize": panel_minimize,
		"boardicon_drag": boardicon_drag,
		"boardicon_drop": boardicon_drop,
		"button_hover": button_hover,
		"power_up": power_up,
		"dice_roll": dice_roll,
		"fail": fail,
		"heatwave": heatwave,
		"flood": flood,
		"exposition1": exposition1,
		"exposition2": exposition2,
		"exposition3": exposition3,
		"community_leader_bio": community_leader_bio,
		"local_farmer_bio": local_farmer_bio,
		"green_economist_bio": green_economist_bio,
		"environmentalist_bio": environmentalist_bio,
		"agroecology_practices": agroecology_practices,
		"floodplain_restoration": floodplain_restoration,
		"green_areas_parks": green_areas_parks,
		"rangeland": rangeland,
		"solar_panels": solar_panels,
		"stormwater_basin": stormwater_basin,
		"water_treatment_facility": water_treatment_facility,
		"wetland_restoration": wetland_restoration
	}
		
	get_tree().node_added.connect(_on_node_added)
	# apparently there's some funky loading order stuff, so 
	# we need to scan the very first scene manually
	await get_tree().process_frame
	scan_current_scene(get_tree().root)

func scan_current_scene(node):
	if not node is BaseButton:
		return
	connect_button(node)
	for child in node.get_children():
		scan_current_scene(child)

func _on_node_added(node):
	if not node is BaseButton:
		return
	connect_button(node)
	
func connect_button(node):
	if node in connected_buttons:
		return
	for group in sounds:
		if node.is_in_group(group):
			node.pressed.connect(func(): play(group))
			connected_buttons.append(node)
			return
	node.pressed.connect(func(): play("button_click"))

func play(group):
	if not sounds.has(group):
		push_error("AudioManager: no sound of group " + group)
	var node = sounds[group]
	if node:
		node.stop()
		node.play()

# SFX and VO specific stop
func stop():
	for sound in sounds.keys():
		if sound != "no_sound":
			sounds[sound].stop()
			

# MUSIC FUNCTIONS 	
func play_music(stream, fade = true):
	var next = music2 if current_music == music1 else music1
	next.stream = stream
	next.play()
	if fade:
		next.volume_db = -40.0
		var tween_in = create_tween()
		tween_in.tween_property(next, "volume_db", 0.0, fade_duration)
		if current_music and current_music.playing:
			var old = current_music
			var tween_out = create_tween()
			tween_out.tween_property(old, "volume_db", -40.0, fade_duration)
			tween_out.tween_callback(old.stop)
	else:
		next.volume_db = 0.0
		if current_music and current_music.playing:
			current_music.stop()
	current_music = next

func stop_music():
	if not current_music:
		return
	var tween = create_tween()
	tween.tween_property(current_music, "volume_db", -40.0, fade_duration)
	tween.tween_callback(current_music.stop)
	tween.tween_callback(func(): current_music = null)
	
