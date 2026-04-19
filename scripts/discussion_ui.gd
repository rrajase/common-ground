extends Control

signal discussion_ended  # tells GameScreen to transition to voting

# Injected references (set via initialize())
var top_text: RichTextLabel
var proposal_detail: Control  # ProposalDetailCard
var metrics_table: Control
var grid_scene: Node2D
var proposal_board_icons: Dictionary  # shared ref — reads and writes local_pos
var finalize_button: Button
var cancel_button: Button
var discussion_timer: Control

# Edit position button — created dynamically as child of Background
var edit_position_button: Button

# Discussion state
var discussion_preview_buttons: Array = []
var discussion_detail_visible: bool = false

# Edit-position state
var _editing_position: bool = false
var _editing_role_key: String = ""
var _editing_original_pos: Vector2 = Vector2.ZERO
var _editing_card_data: LandOptionCardData = null

# Saved button layout (restored after edit-position mode)
var _saved_finalize_layout: Dictionary = {}
var _saved_cancel_layout: Dictionary = {}

# Phase guard — true only while discussion is running
var _discussion_active: bool = false

# Glow tracking
var _glowing_icon: Node2D = null

@onready var text_reader


func initialize(p_top_text: RichTextLabel, p_proposal_detail: Control, p_metrics_table: Control,
		p_grid_scene: Node2D, p_proposal_board_icons: Dictionary, p_finalize_button: Button,
		p_cancel_button: Button, p_discussion_timer: Control) -> void:
	top_text = p_top_text
	proposal_detail = p_proposal_detail
	metrics_table = p_metrics_table
	grid_scene = p_grid_scene
	proposal_board_icons = p_proposal_board_icons
	finalize_button = p_finalize_button
	cancel_button = p_cancel_button
	discussion_timer = p_discussion_timer

	# Connect timer signals
	if not discussion_timer.timer_ended.is_connected(_on_discussion_timer_ended):
		discussion_timer.timer_ended.connect(_on_discussion_timer_ended)
	if not discussion_timer.timer_ended_early.is_connected(_on_discussion_timer_ended):
		discussion_timer.timer_ended_early.connect(_on_discussion_timer_ended)

	# Reset editing state from any previous round
	_editing_position = false
	_editing_role_key = ""
	_editing_original_pos = Vector2.ZERO
	_editing_card_data = null
	discussion_detail_visible = false
	_discussion_active = false
	_glowing_icon = null

	# Create edit position button as a child of Background (same parent as timer)
	_create_edit_position_button()
	text_reader = top_text.create_tween()

func start() -> void:
	if text_reader:
		text_reader.kill()
		text_reader = top_text.create_tween()
	_discussion_active = true
	# Lock all board icons to prevent dragging during discussion
	for role_key in proposal_board_icons:
		var node = proposal_board_icons[role_key]["node"]
		if is_instance_valid(node):
			node.locked = true
	top_text.visible_characters = 0
	top_text.text = "Discussion Time: Convince your teammates that your proposal is best! Click on a proposed project to learn more about it."
	text_reader.tween_property(top_text, "visible_characters", top_text.get_total_character_count(), top_text.text.length()*Global.CHAR_READ_RATE)
	top_text.visible = true
	discussion_timer.visible = true
	discussion_timer.start_timer()
	_create_discussion_preview_buttons()


# Returns the anchor rect for positioning buttons below the timer (shifted left+down)
func _get_button_anchor() -> Dictionary:
	var timer_rect = discussion_timer.get_global_rect()
	var left = timer_rect.position.x - 80.0
	var top = timer_rect.end.y + 50.0
	var right = timer_rect.end.x - 80.0
	return { "left": left, "top": top, "right": right }


func _create_edit_position_button() -> void:
	if edit_position_button and is_instance_valid(edit_position_button):
		return  # already created

	var bg = get_parent()  # Background node
	edit_position_button = Button.new()
	edit_position_button.name = "EditPositionButton"
	edit_position_button.text = "Edit Position"
	edit_position_button.visible = false
	edit_position_button.theme = load("res://assets/themes/button.tres")
	edit_position_button.add_theme_font_size_override("font_size", 32)
	edit_position_button.pressed.connect(_on_edit_position_pressed)
	bg.add_child(edit_position_button)


func _save_button_layout(btn: Button) -> Dictionary:
	return {
		"anchors_preset": btn.anchors_preset,
		"anchor_left": btn.anchor_left, "anchor_top": btn.anchor_top,
		"anchor_right": btn.anchor_right, "anchor_bottom": btn.anchor_bottom,
		"offset_left": btn.offset_left, "offset_top": btn.offset_top,
		"offset_right": btn.offset_right, "offset_bottom": btn.offset_bottom,
	}


func _restore_button_layout(btn: Button, layout: Dictionary) -> void:
	btn.remove_theme_font_size_override("font_size")
	if layout.is_empty():
		return
	btn.anchors_preset = layout["anchors_preset"]
	btn.anchor_left = layout["anchor_left"]
	btn.anchor_top = layout["anchor_top"]
	btn.anchor_right = layout["anchor_right"]
	btn.anchor_bottom = layout["anchor_bottom"]
	btn.offset_left = layout["offset_left"]
	btn.offset_top = layout["offset_top"]
	btn.offset_right = layout["offset_right"]
	btn.offset_bottom = layout["offset_bottom"]


func _show_edit_button() -> void:
	if not edit_position_button or not is_instance_valid(edit_position_button):
		return
	# Position below the ProposalDetailCard, accounting for scale
	var bg = get_parent()
	var bg_pos = bg.global_position
	var card_global_pos = proposal_detail.global_position
	var card_rendered_size = proposal_detail.size * proposal_detail.scale
	var card_center_x = card_global_pos.x + card_rendered_size.x * 0.5 - bg_pos.x
	var card_bottom = card_global_pos.y + card_rendered_size.y - bg_pos.y
	var btn_width = 200.0
	edit_position_button.offset_left = card_center_x - btn_width * 0.5
	edit_position_button.offset_top = card_bottom + 12.0
	edit_position_button.offset_right = card_center_x + btn_width * 0.5
	edit_position_button.offset_bottom = card_bottom + 12.0 + 50.0
	edit_position_button.visible = true


func _create_discussion_preview_buttons() -> void:
	_remove_discussion_preview_buttons()
	var bg = get_parent()  # Background node
	for proposal in Global.proposals:
		var card_data: LandOptionCardData = proposal["card_data"]
		var role_key: String = proposal["role_key"]
		var icon_info = proposal_board_icons.get(role_key)
		if not icon_info or not grid_scene:
			continue

		var btn = Button.new()
		btn.flat = true
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

		# Style: transparent normal, semi-transparent white on hover
		var normal_style = StyleBoxFlat.new()
		normal_style.bg_color = Color(0, 0, 0, 0)
		var hover_style = StyleBoxFlat.new()
		hover_style.bg_color = Color(1, 1, 1, 0.2)

		btn.add_theme_stylebox_override("normal", normal_style)
		btn.add_theme_stylebox_override("hover", hover_style)
		btn.add_theme_stylebox_override("pressed", hover_style)
		btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

		# Position over the board icon (same math as voting_ui.setup_options)
		var world_pos = grid_scene.to_global(icon_info["local_pos"])
		var effective_scale = grid_scene.get_global_transform().get_scale()
		var visual_size = Vector2(card_data.grid_size) * 128.0 * effective_scale
		var container_pos = bg.global_position
		var relative = world_pos - container_pos
		btn.offset_left = relative.x - visual_size.x / 2.0
		btn.offset_top = relative.y - visual_size.y / 2.0
		btn.offset_right = relative.x + visual_size.x / 2.0
		btn.offset_bottom = relative.y + visual_size.y / 2.0

		btn.pressed.connect(_on_discussion_preview_pressed.bind(card_data, role_key))
		bg.add_child(btn)
		discussion_preview_buttons.append(btn)


func _remove_discussion_preview_buttons() -> void:
	for btn in discussion_preview_buttons:
		if is_instance_valid(btn):
			btn.queue_free()
	discussion_preview_buttons.clear()


func _on_discussion_preview_pressed(card_data: LandOptionCardData, role_key: String) -> void:
	# Hide glow on previously glowing icon
	if _glowing_icon and is_instance_valid(_glowing_icon):
		_glowing_icon.hide_glow()
	# Show glow on newly selected icon
	var icon_info = proposal_board_icons.get(role_key)
	if icon_info and is_instance_valid(icon_info["node"]):
		icon_info["node"].show_glow()
		_glowing_icon = icon_info["node"]
	# Keep preview buttons so user can click between board icons
	proposal_detail.populate(card_data)
	proposal_detail.visible = true
	var land_type = grid_scene.get_land_type(icon_info["node"]) if icon_info else 3
	if land_type != 3:
		proposal_detail.landBox.modulate = Color("60606076")
	else:
		# modified.land_value = card_data.land_value
		proposal_detail.landBox.modulate = Color("ffffff")
	metrics_table.show_preview(card_data, land_type)
	finalize_button.visible = false
	cancel_button.visible = false

	# Show edit position button below timer
	_show_edit_button()

	discussion_detail_visible = true
	# Store role_key for potential edit
	_editing_role_key = role_key
	_editing_card_data = card_data


func _dismiss_discussion_detail() -> void:
	if discussion_detail_visible:
		if _glowing_icon and is_instance_valid(_glowing_icon):
			_glowing_icon.hide_glow()
			_glowing_icon = null
		proposal_detail.visible = false
		metrics_table.clear_preview()
		if edit_position_button and is_instance_valid(edit_position_button):
			edit_position_button.visible = false
		discussion_detail_visible = false
		# Preview buttons are kept alive — no need to recreate


func _unhandled_input(event: InputEvent) -> void:
	if not _discussion_active or not discussion_detail_visible or _editing_position:
		return
	if not (event is InputEventMouseButton):
		return
	if event.button_index != MOUSE_BUTTON_LEFT or not event.pressed:
		return

	# Don't dismiss if clicking on the edit position button
	if edit_position_button and is_instance_valid(edit_position_button) and edit_position_button.visible:
		if edit_position_button.get_global_rect().has_point(event.position):
			return

	# Don't dismiss if clicking on proposal detail
	if proposal_detail.visible and proposal_detail.get_global_rect().has_point(event.position):
		return

	_dismiss_discussion_detail()
	get_viewport().set_input_as_handled()


func _on_discussion_timer_ended() -> void:
	_discussion_active = false
	# Cancel any in-progress edit
	if _editing_position:
		_cancel_position_edit()
	_dismiss_discussion_detail()
	_remove_discussion_preview_buttons()
	discussion_ended.emit()


# --- Edit Position ---

func _on_edit_position_pressed() -> void:
	if _editing_role_key == "" or not proposal_board_icons.has(_editing_role_key):
		return

	var icon_info = proposal_board_icons[_editing_role_key]
	var node = icon_info["node"]
	if not is_instance_valid(node):
		return

	# Store original position for cancel
	_editing_original_pos = icon_info["local_pos"]
	_editing_position = true
	# Hide edit button but keep detail card and metrics visible
	if edit_position_button and is_instance_valid(edit_position_button):
		edit_position_button.visible = false

	# Remove preview buttons so dragging works
	_remove_discussion_preview_buttons()

	# Unlock the card so it can be dragged
	node.locked = false

	# Save original button layouts before overwriting
	_saved_finalize_layout = _save_button_layout(finalize_button)
	_saved_cancel_layout = _save_button_layout(cancel_button)

	# Position finalize/cancel below the ProposalDetailCard, accounting for scale
	var bg = get_parent()
	var bg_pos = bg.global_position
	var card_global_pos = proposal_detail.global_position
	var card_rendered_size = proposal_detail.size * proposal_detail.scale
	var center_x = card_global_pos.x + card_rendered_size.x * 0.5 - bg_pos.x
	var card_bottom = card_global_pos.y + card_rendered_size.y - bg_pos.y
	var btn_width = 130.0
	var btn_height = 36.0
	var gap = 10.0
	var btn_top = card_bottom + 12.0

	finalize_button.anchors_preset = 0
	finalize_button.anchor_left = 0.0
	finalize_button.anchor_top = 0.0
	finalize_button.anchor_right = 0.0
	finalize_button.anchor_bottom = 0.0
	finalize_button.offset_left = center_x - btn_width - gap * 0.5
	finalize_button.offset_top = btn_top
	finalize_button.offset_right = center_x - gap * 0.5
	finalize_button.offset_bottom = btn_top + btn_height

	cancel_button.anchors_preset = 0
	cancel_button.anchor_left = 0.0
	cancel_button.anchor_top = 0.0
	cancel_button.anchor_right = 0.0
	cancel_button.anchor_bottom = 0.0
	cancel_button.offset_left = center_x + gap * 0.5
	cancel_button.offset_top = btn_top
	cancel_button.offset_right = center_x + btn_width + gap * 0.5
	cancel_button.offset_bottom = btn_top + btn_height

	# Shrink font for edit-mode buttons
	finalize_button.add_theme_font_size_override("font_size", 22)
	cancel_button.add_theme_font_size_override("font_size", 22)

	# Show confirm/cancel buttons with edit-mode labels
	finalize_button.text = "Confirm"
	finalize_button.visible = true
	cancel_button.visible = true

	top_text.text = "Drag to reposition, then Confirm or Cancel"


func on_finalize_pressed() -> void:
	# Called by GameScreen when finalize is pressed during discussion
	if not _editing_position:
		return
	_confirm_position_edit()


func on_cancel_pressed() -> void:
	# Called by GameScreen when cancel is pressed during discussion
	if not _editing_position:
		return
	_cancel_position_edit()


func _confirm_position_edit() -> void:
	if _editing_role_key == "" or not proposal_board_icons.has(_editing_role_key):
		_cancel_position_edit()
		return

	var icon_info = proposal_board_icons[_editing_role_key]
	var node = icon_info["node"]
	if not is_instance_valid(node):
		_cancel_position_edit()
		return

	# Validate new placement
	if node and not grid_scene.is_card_placement_valid(node):
		var land_type = grid_scene.get_land_type(icon_info["node"]) if icon_info else 3
		if land_type != 3:
			proposal_detail.landBox.modulate = Color("60606076")
		else:
			# modified.land_value = card_data.land_value
			proposal_detail.landBox.modulate = Color("ffffff")
		# Invalid placement — stay in edit mode
		return

	# Update stored position
	var new_local_pos = grid_scene.to_local(node.global_position)
	proposal_board_icons[_editing_role_key]["local_pos"] = new_local_pos

	# Re-lock and clean up
	node.locked = true
	_editing_position = false
	finalize_button.text = "Finalize Proposal"
	finalize_button.visible = false
	cancel_button.visible = false
	_restore_button_layout(finalize_button, _saved_finalize_layout)
	_restore_button_layout(cancel_button, _saved_cancel_layout)

	top_text.text = "It's time to discuss!"

	# Recreate preview buttons at updated positions
	_create_discussion_preview_buttons()

	# Re-show edit button since the card is still highlighted
	_show_edit_button()


func _cancel_position_edit() -> void:
	if _editing_role_key != "" and proposal_board_icons.has(_editing_role_key):
		var icon_info = proposal_board_icons[_editing_role_key]
		var node = icon_info["node"]
		if is_instance_valid(node):
			# Snap back to original position
			node.global_position = grid_scene.to_global(_editing_original_pos)
			node.locked = true

	_editing_position = false
	finalize_button.text = "Finalize Proposal"
	finalize_button.visible = false
	cancel_button.visible = false
	_restore_button_layout(finalize_button, _saved_finalize_layout)
	_restore_button_layout(cancel_button, _saved_cancel_layout)

	top_text.text = "It's time to discuss!"

	# Recreate preview buttons
	_create_discussion_preview_buttons()

	# Re-show edit button since the card is still highlighted
	_show_edit_button()


func reset() -> void:
	_discussion_active = false
	# Hide all board icon glows
	for role_key in proposal_board_icons:
		var node = proposal_board_icons[role_key]["node"]
		if is_instance_valid(node):
			node.hide_glow()
	_glowing_icon = null
	_dismiss_discussion_detail()
	_remove_discussion_preview_buttons()
	if edit_position_button and is_instance_valid(edit_position_button):
		edit_position_button.visible = false
	if _editing_position:
		finalize_button.text = "Finalize Proposal"
		finalize_button.visible = false
		cancel_button.visible = false
		_restore_button_layout(finalize_button, _saved_finalize_layout)
		_restore_button_layout(cancel_button, _saved_cancel_layout)
	_editing_position = false
	_editing_role_key = ""
	_editing_original_pos = Vector2.ZERO
	_editing_card_data = null
	discussion_detail_visible = false
