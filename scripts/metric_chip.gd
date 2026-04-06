extends PanelContainer

@onready var icon: TextureRect = $HBox/Icon
@onready var value_label: Label = $HBox/Value


func setup(def: Dictionary, val: int) -> void:
	# Style the panel
	var sb := StyleBoxFlat.new()
	sb.bg_color = def["bg"]
	sb.border_width_left = 2
	sb.border_width_top = 2
	sb.border_width_right = 2
	sb.border_width_bottom = 2
	sb.border_color = def["border"]
	sb.corner_radius_top_left = 6
	sb.corner_radius_top_right = 6
	sb.corner_radius_bottom_right = 6
	sb.corner_radius_bottom_left = 6
	sb.content_margin_left = 8
	sb.content_margin_top = 4
	sb.content_margin_right = 8
	sb.content_margin_bottom = 4
	add_theme_stylebox_override("panel", sb)

	# Icon
	icon.texture = load(def["icon_tex"])
	icon.modulate = def["border"]

	# Value label
	value_label.add_theme_color_override("font_color", def["border"])
	if val > 0:
		value_label.text = "+%d" % val
	elif val < 0:
		value_label.text = "%d" % val
	else:
		value_label.text = "0"
