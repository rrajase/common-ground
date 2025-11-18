extends Control

@onready var name_label := $CardContainer/Header/NameLabel
@onready var desc_label := $CardContainer/Header/DescriptionLabel
@onready var image_rect := $CardContainer/ImageRect
@onready var metrics_container := $CardContainer/MetricsContainer

func set_data(data: EventCardData) -> void:
	name_label.text = data.name
	desc_label.text = data.description
	image_rect.texture = data.image

	# clear any old metric rows
	for child in metrics_container.get_children():
		child.queue_free()

	# add only non-zero metrics
	_add_metric_row("Environment", data.env0, data.env1, data.env2)
	_add_metric_row("Community",  data.comm0, data.comm1, data.comm2)
	_add_metric_row("Economy",    data.econ0, data.econ1, data.econ2)
	_add_metric_row("Land Value", data.land_value0, data.land_value1, data.land_value2)
	_add_metric_row("Money",      data.money0, data.money1, data.money2)


func _add_metric_row(metric: String, v0: int, v1: int, v2: int) -> void:
	# skip metrics that have no effect at any level
	if v0 == 0 and v1 == 0 and v2 == 0:
		return

	var hbox := HBoxContainer.new()
	hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.alignment = BoxContainer.ALIGNMENT_BEGIN

	var label := Label.new()
	label.text = "%s:" % metric.capitalize()
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(label)

	var text := ""
	if v0 != 0:
		text += "0 Prot: %d  " % v0
	if v1 != 0:
		text += "1 Prot: %d  " % v1
	if v2 != 0:
		text += "2+ Prot: %d" % v2

	var value_label := Label.new()
	value_label.text = text
	hbox.add_child(value_label)

	metrics_container.add_child(hbox)
