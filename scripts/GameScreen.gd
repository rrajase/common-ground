extends Node2D

@onready var metricbox: NinePatchRect = $Background/metricbox
@onready var metrics_toggle_button: Button = $Background/MetricToggleButton
@onready var discussion_timer: Control = $Background/DiscussionTimer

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
