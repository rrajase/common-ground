extends Node2D

@onready var metricbox: Panel = $Background/metricbox
@onready var metrics_toggle_button: Button = $Background/MetricToggleButton
@onready var discussion_timer: Control = $Background/DiscussionTimer

@onready var cardbox = get_node("Background/cardbox")
@onready var cardbox_tab = get_node("Background/cardbox/tab/cardBoxTab")
@onready var gameboardBox = get_node("GridAnchor")
var cardbox_shown = false

var is_metrics_visible: bool = true
var slide_distance: float
var current_metrics_tween: Tween

# Store initial positions
var metricbox_shown_left: float
var metricbox_shown_right: float
var metrics_button_shown_left: float
var metrics_button_shown_right: float

func _ready() -> void:
	# Store the metrics positions
	metricbox_shown_left = metricbox.offset_left
	metricbox_shown_right = metricbox.offset_right
	metrics_button_shown_left = metrics_toggle_button.offset_left
	metrics_button_shown_right = metrics_toggle_button.offset_right
	slide_distance = (metricbox_shown_right - metricbox_shown_left)

	metrics_toggle_button.pressed.connect(_on_metrics_toggle_pressed)

	# Hide timer initially
	discussion_timer.visible = false

	# TODO: Remove after implementing discussion timer - shows timer on load
	# call_deferred("_test_show_timer")


#func _test_show_timer() -> void:
	#show_discussion_timer()
	#discussion_timer.start_timer()

func _on_metrics_toggle_pressed() -> void:
	# Kill any existing tween
	if current_metrics_tween and current_metrics_tween.is_valid():
		current_metrics_tween.kill()

	# Create tween
	current_metrics_tween = create_tween()
	current_metrics_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)

	if is_metrics_visible:
		# Hide the metrics - slide to the right
		current_metrics_tween.tween_property(metricbox, "offset_left", metricbox_shown_left + slide_distance, 0.5)
		current_metrics_tween.parallel().tween_property(metricbox, "offset_right", metricbox_shown_right + slide_distance, 0.5)
		current_metrics_tween.parallel().tween_property(metrics_toggle_button, "offset_left", metrics_button_shown_left + slide_distance, 0.5)
		current_metrics_tween.parallel().tween_property(metrics_toggle_button, "offset_right", metrics_button_shown_right + slide_distance, 0.5)
		# Rotate arrow to point left (indicating "click to show")
		current_metrics_tween.parallel().tween_property(metrics_toggle_button, "rotation_degrees", 180.0, 0.3)
	else:
		# Show the metrics - slide back
		current_metrics_tween.tween_property(metricbox, "offset_left", metricbox_shown_left, 0.5)
		current_metrics_tween.parallel().tween_property(metricbox, "offset_right", metricbox_shown_right, 0.5)
		current_metrics_tween.parallel().tween_property(metrics_toggle_button, "offset_left", metrics_button_shown_left, 0.5)
		current_metrics_tween.parallel().tween_property(metrics_toggle_button, "offset_right", metrics_button_shown_right, 0.5)
		# Rotate arrow to point right (indicating "click to hide")
		current_metrics_tween.parallel().tween_property(metrics_toggle_button, "rotation_degrees", 0.0, 0.3)

	is_metrics_visible = !is_metrics_visible


func show_discussion_timer() -> void:
	discussion_timer.visible = true


func hide_discussion_timer() -> void:
	discussion_timer.visible = false

# tweening to hide/show cardbox scroll
func _on_card_box_tab_pressed() -> void:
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
