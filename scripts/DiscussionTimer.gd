extends Control

signal timer_ended
signal timer_ended_early

@onready var time_label: Label = $VBoxContainer/TimerPanel/TimeLabel
@onready var end_early_button: Button = $VBoxContainer/EndEarlyButton
@onready var timer_panel: Panel = $VBoxContainer/TimerPanel

var time_remaining: float = 120.0  # 2 minutes in seconds
var is_running: bool = false
var _original_color: Color
var _pulse_tween: Tween = null


func _ready() -> void:
	end_early_button.pressed.connect(_on_end_early_pressed)
	_original_color = time_label.label_settings.font_color
	_update_display()
	# Wait one frame for layout, then set pivot to center for pulse scaling
	await get_tree().process_frame
	time_label.pivot_offset = time_label.size / 2.0


func _process(delta: float) -> void:
	if is_running:
		time_remaining -= delta
		if time_remaining <= 0:
			time_remaining = 0
			is_running = false
			_update_display()
			timer_ended.emit()
		else:
			_update_display()


func start_timer(duration: float = 120.0) -> void:
	time_remaining = duration
	is_running = true
	_update_display()


func stop_timer() -> void:
	is_running = false
	_stop_pulse()
	time_label.label_settings.font_color = _original_color


func reset_timer(duration: float = 120.0) -> void:
	time_remaining = duration
	is_running = false
	_stop_pulse()
	time_label.label_settings.font_color = _original_color
	_update_display()


func _update_display() -> void:
	var minutes: int = int(time_remaining) / 60
	var seconds: int = int(time_remaining) % 60
	time_label.text = "%d:%02d" % [minutes, seconds]

	# Color urgency
	if time_remaining <= 10.0:
		time_label.label_settings.font_color = Color(0.9, 0.1, 0.1)  # bright red
		_start_pulse()
	elif time_remaining <= 30.0:
		time_label.label_settings.font_color = Color(0.9, 0.1, 0.1)  # bright red
		_stop_pulse()
	else:
		time_label.label_settings.font_color = _original_color
		_stop_pulse()


func _start_pulse() -> void:
	if _pulse_tween and _pulse_tween.is_running():
		return  # already pulsing
	_pulse_tween = create_tween().set_loops()
	_pulse_tween.tween_property(time_label, "scale", Vector2(1.08, 1.08), 0.4) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_pulse_tween.tween_property(time_label, "scale", Vector2(1.0, 1.0), 0.4) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _stop_pulse() -> void:
	if _pulse_tween:
		_pulse_tween.kill()
		_pulse_tween = null
	time_label.scale = Vector2(1.0, 1.0)


func _on_end_early_pressed() -> void:
	is_running = false
	_stop_pulse()
	time_label.label_settings.font_color = _original_color
	timer_ended_early.emit()
