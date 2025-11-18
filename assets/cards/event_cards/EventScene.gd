extends Control

const DATA_PATH := "res://assets/cards/event_cards/data/"

var all_events: Array = []
var chosen_event: EventCardData
var protection_count: int = 1   # TODO: set from your main game

@onready var loading_box      := $Background/Content/LoadingBox
@onready var chosen_box       := $Background/Content/ChosenBox
@onready var effects_box      := $Background/Content/EffectsBox
@onready var loading_label    := $Background/Content/LoadingBox/VBox/LoadingLabel
@onready var shuffle_label    := $Background/Content/LoadingBox/VBox/ShuffleLabel
@onready var chosen_desc      := $Background/Content/ChosenBox/VBox/ChosenDesc
@onready var event_name_label := $Background/Content/ChosenBox/VBox/EventNameLabel
@onready var protection_label := $Background/Content/EffectsBox/VBox/ProtectionLabel
@onready var effect_label     := $Background/Content/EffectsBox/VBox/EffectLabel
@onready var main_timer       := $MainTimer
@onready var shuffle_timer    := $ShuffleTimer

func _ready() -> void:
	randomize()
	_load_events()
	_show_loading_state()


# ------------ DATA LOADING ------------

func _load_events() -> void:
	all_events.clear()
	var dir := DirAccess.open(DATA_PATH)
	if dir:
		dir.list_dir_begin()
		var file_name := dir.get_next()
		while file_name != "":
			if file_name.ends_with(".tres"):
				var ev := load(DATA_PATH + file_name)
				if ev != null:
					all_events.append(ev)
			file_name = dir.get_next()
		dir.list_dir_end()
	else:
		push_error("Could not open event data folder: " + DATA_PATH)


# ------------ STATE 1: LOADING / SHUFFLE ------------

func _show_loading_state() -> void:
	loading_box.visible = true
	chosen_box.visible = false
	effects_box.visible = false

	loading_box.modulate.a = 1.0
	chosen_box.modulate.a = 0.0
	effects_box.modulate.a = 0.0

	loading_label.text = "Deciding..."
	shuffle_label.text = ""

	main_timer.wait_time = 4.0
	main_timer.start()

	shuffle_timer.wait_time = 0.12
	shuffle_timer.start()

func _on_ShuffleTimer_timeout() -> void:
	if all_events.is_empty():
		return
	# flicker random event names while deciding
	var ev = all_events[randi() % all_events.size()]
	shuffle_label.text = ev.name


# ------------ MAIN TIMER: TRANSITION TO CHOSEN ------------

func _on_MainTimer_timeout() -> void:
	shuffle_timer.stop()
	if all_events.is_empty():
		return

	chosen_event = all_events[randi() % all_events.size()]
	await _fade_between(loading_box, chosen_box)

	_populate_chosen_screen()

	# pause so players can read the chosen event
	await get_tree().create_timer(4.0).timeout

	await _fade_between(chosen_box, effects_box)
	_populate_effects_screen()


# ------------ STATE 2: EVENT CHOSEN ------------

func _populate_chosen_screen() -> void:
	event_name_label.text = chosen_event.name


# ------------ STATE 3: EFFECTS SCREEN ------------

func _populate_effects_screen() -> void:
	var event_name_lower := chosen_event.name.to_lower()
	protection_label.text = "Townsville has %d %s protection(s)." % [
		protection_count, event_name_lower
	]
	effect_label.text = _build_effect_text(event_name_lower)


func _build_effect_text(event_name_lower: String) -> String:
	var suffix := 0
	if protection_count == 1:
		suffix = 1
	elif protection_count >= 2:
		suffix = 2

	var text := "This means the %s has:\n\n" % event_name_lower

	match suffix:
		0:
			text = _add_line(text, "Environment", chosen_event.env0)
			text = _add_line(text, "Community",  chosen_event.comm0)
			text = _add_line(text, "Economy",    chosen_event.econ0)
			text = _add_line(text, "Land value", chosen_event.land_value0)
			text = _add_line(text, "Money",      chosen_event.money0)
		1:
			text = _add_line(text, "Environment", chosen_event.env1)
			text = _add_line(text, "Community",  chosen_event.comm1)
			text = _add_line(text, "Economy",    chosen_event.econ1)
			text = _add_line(text, "Land value", chosen_event.land_value1)
			text = _add_line(text, "Money",      chosen_event.money1)
		_:
			text = _add_line(text, "Environment", chosen_event.env2)
			text = _add_line(text, "Community",  chosen_event.comm2)
			text = _add_line(text, "Economy",    chosen_event.econ2)
			text = _add_line(text, "Land value", chosen_event.land_value2)
			text = _add_line(text, "Money",      chosen_event.money2)

	return text

func _add_line(text: String, label: String, value: int) -> String:
	if value != 0:
		text += "• %+d to %s\n" % [value, label.to_lower()]
	return text


# ------------ FADING HELPERS (Tween) ------------

func _fade_between(from: CanvasItem, to: CanvasItem) -> void:
	to.visible = true
	var tw := create_tween()
	tw.tween_property(from, "modulate:a", 0.0, 0.4)
	tw.parallel().tween_property(to, "modulate:a", 1.0, 0.4)
	await tw.finished
	from.visible = false
