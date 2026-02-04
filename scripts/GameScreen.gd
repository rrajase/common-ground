extends Node2D

@onready var metricbox: Panel = $Background/metricbox
@onready var metrics_toggle_button: Button = $Background/MetricToggleButton
@onready var metrics_table: Control = $Background/metricbox/MetricsTable
@onready var discussion_timer: Control = $Background/DiscussionTimer

# Voting UI references
@onready var voting_ui: Control = $VotingUI
@onready var top_text: Label = $Background/textbox/top_text
@onready var next_button_voting: Button = $Background/textbox/next_button
@onready var summary_button: Button = $Background/textbox/summary_button

const COMPACT_WIDTH: float = 80.0  # Width showing icons + values in compact mode
const COMPACT_HEIGHT: float = 220.0  # Height for compact mode (4 metrics + fund)

@onready var cardbox = get_node("Background/cardbox")
@onready var cardbox_tab = get_node("Background/cardbox/tab/cardBoxTab")
@onready var cardbox_players = get_node("Background/cardbox/players")
@onready var gameboardBox = get_node("GridAnchor")
var cardbox_shown = false
var voting_active = false

var is_metrics_visible: bool = true
var slide_distance: float
var current_metrics_tween: Tween

# Store initial positions
var metricbox_shown_left: float
var metricbox_shown_right: float
var metricbox_shown_top: float
var metricbox_shown_bottom: float
var metrics_button_shown_left: float
var metrics_button_shown_right: float

func _ready() -> void:
	# Store the metrics positions
	metricbox_shown_left = metricbox.offset_left
	metricbox_shown_right = metricbox.offset_right
	metricbox_shown_top = metricbox.offset_top
	metricbox_shown_bottom = metricbox.offset_bottom
	metrics_button_shown_left = metrics_toggle_button.offset_left
	metrics_button_shown_right = metrics_toggle_button.offset_right
	slide_distance = (metricbox_shown_right - metricbox_shown_left)

	metrics_toggle_button.pressed.connect(_on_metrics_toggle_pressed)

	# Hide timer initially
	discussion_timer.visible = false

	# Connect discussion timer signals to transition to voting
	discussion_timer.timer_ended.connect(_on_discussion_timer_ended)
	discussion_timer.timer_ended_early.connect(_on_discussion_timer_ended)

	# Connect voting completed signal
	voting_ui.voting_completed.connect(_on_voting_completed)

	# TODO: Remove after implementing discussion timer - shows timer on load
	call_deferred("_test_show_timer")
#
#
func _test_show_timer() -> void:
	show_discussion_timer()
	discussion_timer.start_timer()

func _on_metrics_toggle_pressed() -> void:
	# Kill any existing tween
	if current_metrics_tween and current_metrics_tween.is_valid():
		current_metrics_tween.kill()

	# Create tween
	current_metrics_tween = create_tween()
	current_metrics_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)

	if is_metrics_visible:
		# Collapse to compact mode - shrink width and height
		var compact_left = metricbox_shown_right - COMPACT_WIDTH
		var compact_bottom = metricbox_shown_top + COMPACT_HEIGHT
		var button_offset = compact_left - metricbox_shown_left

		# Set compact mode immediately (before tween starts)
		metrics_table.set_compact_mode(true)

		# Tween the metricbox size
		current_metrics_tween.tween_property(metricbox, "offset_left", compact_left, 0.5)
		current_metrics_tween.parallel().tween_property(metricbox, "offset_bottom", compact_bottom, 0.5)
		# Move the toggle button with the metricbox
		current_metrics_tween.parallel().tween_property(metrics_toggle_button, "offset_left", metrics_button_shown_left + button_offset, 0.5)
		current_metrics_tween.parallel().tween_property(metrics_toggle_button, "offset_right", metrics_button_shown_right + button_offset, 0.5)
		# Rotate arrow to point left (indicating "click to expand")
		current_metrics_tween.parallel().tween_property(metrics_toggle_button, "rotation_degrees", 180.0, 0.3)
	else:
		# Expand to full mode - restore full size
		# Restore compact mode first
		metrics_table.set_compact_mode(false)

		current_metrics_tween.tween_property(metricbox, "offset_left", metricbox_shown_left, 0.5)
		current_metrics_tween.parallel().tween_property(metricbox, "offset_bottom", metricbox_shown_bottom, 0.5)
		current_metrics_tween.parallel().tween_property(metrics_toggle_button, "offset_left", metrics_button_shown_left, 0.5)
		current_metrics_tween.parallel().tween_property(metrics_toggle_button, "offset_right", metrics_button_shown_right, 0.5)
		# Rotate arrow to point right (indicating "click to collapse")
		current_metrics_tween.parallel().tween_property(metrics_toggle_button, "rotation_degrees", 0.0, 0.3)

	is_metrics_visible = !is_metrics_visible


func show_discussion_timer() -> void:
	discussion_timer.visible = true


func hide_discussion_timer() -> void:
	discussion_timer.visible = false


func _on_discussion_timer_ended() -> void:
	voting_active = true
	# Disable cardbox tab during voting
	cardbox_tab.disabled = true

	var tween = create_tween()
	tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)

	# If cardbox is shown, slide it down offscreen
	if cardbox_shown:
		tween.tween_property(cardbox, "position", Vector2(0, 625), 0.5)
		tween.parallel().tween_property(gameboardBox, "scale", Vector2(1, 1), 0.5)
		tween.parallel().tween_property(gameboardBox, "position", Vector2(570.0, 370.0), 0.5)
		cardbox_shown = false

	# Fade out discussion timer
	tween.parallel().tween_property(discussion_timer, "modulate:a", 0.0, 0.5)

	# After fade out: hide timer, set up voting UI
	tween.tween_callback(func():
		discussion_timer.visible = false
		discussion_timer.modulate.a = 1.0
		# Hide decorative cardbox player icons before voting buttons appear
		cardbox_players.visible = false
		# Initialize voting UI with shared textbox nodes
		voting_ui.reset()
		voting_ui.initialize(top_text, next_button_voting, summary_button)
		voting_ui.visible = true
		voting_ui.modulate.a = 0.0
	)

	# Fade/slide voting UI in
	tween.tween_property(voting_ui, "modulate:a", 1.0, 0.5)


func _on_voting_completed() -> void:
	get_tree().change_scene_to_file("res://scenes/summary.tscn")


# tweening to hide/show cardbox scroll
func _on_card_box_tab_pressed() -> void:
	if voting_active:
		return
	if cardbox_shown == false: # show card panel
		var cardbox_tween = create_tween()
		var game_pos_tween = create_tween()
		var game_size_tween = create_tween()
		cardbox_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
		game_pos_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
		game_size_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
		cardbox_tween.tween_property(cardbox, "position", Vector2(0, 474.0), 0.5)
		game_pos_tween.tween_property(gameboardBox, "scale", Vector2(0.7,0.7), 0.5)
		game_size_tween.tween_property(gameboardBox, "position", Vector2(570,300), 0.5)
		cardbox_shown = true
	else: # hide card panel
		var cardbox_tween = create_tween()
		var game_pos_tween = create_tween()
		var game_size_tween = create_tween()
		cardbox_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
		game_pos_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
		game_size_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
		cardbox_tween.tween_property(cardbox, "position", Vector2(0, 625), 0.5)
		game_pos_tween.tween_property(gameboardBox, "scale", Vector2(1,1), 0.5)
		game_size_tween.tween_property(gameboardBox, "position", Vector2(570.0,370.0), 0.5)
		cardbox_shown = false
