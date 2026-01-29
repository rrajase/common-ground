extends Control

signal timer_ended
signal timer_ended_early

@onready var time_label: Label = $TimerPanel/VBoxContainer/TimeLabel
@onready var end_early_button: Button = $TimerPanel/VBoxContainer/EndEarlyButton

var time_remaining: float = 120.0  # 2 minutes in seconds
var is_running: bool = false


func _ready() -> void:
	end_early_button.pressed.connect(_on_end_early_pressed)
	_update_display()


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


func reset_timer(duration: float = 120.0) -> void:
	time_remaining = duration
	is_running = false
	_update_display()


func _update_display() -> void:
	var minutes: int = int(time_remaining) / 60
	var seconds: int = int(time_remaining) % 60
	time_label.text = "%d:%02d" % [minutes, seconds]


func _on_end_early_pressed() -> void:
	is_running = false
	timer_ended_early.emit()
