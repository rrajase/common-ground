extends Node

# ACCESS THESE music tracks
const MENU_MUSIC = preload("res://assets/audio/music/SweetTrees.ogg")
const SUMMARY_MUSIC = preload("res://assets/audio/music/BackHome.ogg")
const TUTORIAL_MUSIC = preload("res://assets/audio/music/ReadyForAdventure.ogg")
const PROPOSAL_MUSIC = preload("res://assets/audio/music/BehindTheHouse.ogg")
const VOTING_MUSIC = preload("res://assets/audio/music/TimeToWork.ogg")
const WIN_MUSIC = preload("res://assets/audio/music/FarFromHome.ogg")
const LOSE_MUSIC = preload("res://assets/audio/music/BrightMorning.ogg")

var MUSIC_ON = true
var VO_ON = true
var SFX_ON = true

# Music
@onready var music1 = $MUSIC/Music1
@onready var music2 = $MUSIC/Music2

var current_music : AudioStreamPlayer
var fade_duration = 1.5
var music_down = false

var sounds = {}
var vos = {}

var connected_buttons = []

func _ready():
	#assign any new sounds here
	sounds = {
		"no_sound": null,
		"button_click": $SFX/ButtonClick,
		"button_click_back": $SFX/ButtonClickBack,
		"panel_maximize": $SFX/PanelMaximize,
		"panel_minimize": $SFX/PanelMinimize,
		"boardicon_drag": $SFX/BoardIconDrag,
		"boardicon_drop": $SFX/BoardIconDrop,
		"button_hover": $SFX/ButtonHover,
		"power_up": $SFX/PowerUp,
		"dice_roll": $SFX/DiceRoll,
		"dice_roll_chord": $SFX/DiceRollChord,
		"fail": $SFX/Fail,
		"heatwave": $SFX/Heatwave,
		"flood": $SFX/Flood,
		"drought": $SFX/Drought
	}
	
	vos = {
		"no_sound": null,
		"exposition1": $VO/Exposition1,
		"exposition2": $VO/Exposition2,
		"exposition3": $VO/Exposition3,
		"community_leader_bio": $VO/CommunityLeaderBio,
		"local_farmer_bio": $VO/LocalFarmerBio,
		"green_economist_bio": $VO/GreenEconomistBio,
		"environmentalist_bio": $VO/EnvironmentalistBio,
		"agroecology_practices": $VO/AgroecologyPractices,
		"floodplain_restoration": $VO/FloodplainRestoration,
		"green_areas_parks": $VO/GreenAreasParks,
		"rangeland": $VO/Rangeland,
		"solar_panels": $VO/SolarPanels,
		"stormwater_basin": $VO/StormwaterBasin,
		"water_treatment_facility": $VO/WaterTreatmentFacility,
		"wetland_restoration": $VO/WetlandRestoration,
		"end_lose": $VO/EndLose,
		"end_win": $VO/EndWin,
		"severe_weather_event": $VO/SevereWeatherEvent,
		"roll_to_negotiate": $VO/RollToNegotiate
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
	if group == "no_sound":
		return
	
	var is_vo = false
	var node = null
	if sounds.has(group):
		node = sounds[group]
	elif vos.has(group):
		is_vo = true
		node = vos[group]
	
	if not node:
		push_error("AudioManager: no sound or VO of type ", group)
	# Now that we know the node exists, check if that group is enabled
	# This function handles SFX and VO audio
	if not SFX_ON and not is_vo:
		return
	if not VO_ON and is_vo:
		return
	
	if is_vo:
		turn_music_down()
	# Now play the sound. Stop previous audio to avoid reverb
	node.stop()
	node.play()
	if is_vo:
		await node.finished
		turn_music_up()

# SFX and VO specific stop
func stop_sfx():
	for sound in sounds.keys():
		if sound != "no_sound":
			sounds[sound].stop()
	turn_music_up()

func stop_vo():
	for vo in vos.keys():
		if vo != "no_sound":
			vos[vo].stop()
	turn_music_up()

func turn_music_down():
	if not current_music or not VO_ON:
		return
	music_down = true
	if not MUSIC_ON:
		return
	var fade_out = create_tween()
	fade_out.tween_property(current_music, "volume_db", -15.0, 1.0)

func turn_music_up():
	if not current_music or not VO_ON:
		return
	music_down = false
	if not MUSIC_ON:
		return
	var fade_in = create_tween()
	fade_in.tween_property(current_music, "volume_db", 0.0, 1.0)

func play_music(stream, fade = true):
	var next = music2 if current_music == music1 else music1
	next.stream = stream
	next.play()
	
	var target_volume = -80.0 if not MUSIC_ON else (-15.0 if music_down else 0.0)
	
	if fade:
		next.volume_db = -40.0
		var tween_in = create_tween()
		tween_in.tween_property(next, "volume_db", target_volume, fade_duration)
		
		if current_music and current_music.playing:
			var old = current_music
			var tween_out = create_tween()
			tween_out.tween_property(old, "volume_db", -40.0, fade_duration)
			tween_out.tween_callback(old.stop)
	else:
		next.volume_db = target_volume
		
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
	
