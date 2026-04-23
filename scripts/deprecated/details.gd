'''
Script for the individual role description scenes: community.tscn, economist.tscn, environmentalist.tscn, and farmer.tscn
Simply codes functionality of "Back" button taking you back to general role description scene: description.tscn
'''
extends Node


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func back() -> void:
	pass
	#get_tree().change_scene_to_file("res://scenes/deprecated/description.tscn")
