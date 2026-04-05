extends Node

#AudioStreamPlayer for each sound
@onready var button_click = $ButtonClick
@onready var button_click_back = $ButtonClickBack
@onready var panel_maximize = $PanelMaximize
@onready var panel_minimize = $PanelMinimize
@onready var boardicon_drag = $BoardIconDrag
@onready var boardicon_drop = $BoardIconDrop
@onready var button_hover = $ButtonHover
@onready var power_up = $PowerUp
@onready var dice_roll = $DiceRoll
@onready var fail = $Fail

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
		"fail": fail
	} 
		
	get_tree().node_added.connect(_on_node_added)
	# apparently there's some funky loading order stuff, so 
	# we need to scan the very first scene manually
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
		push_warning("AudioManager: no sound of group" + group)
	var node = sounds[group]
	if node:
		node.stop()
		node.play()
