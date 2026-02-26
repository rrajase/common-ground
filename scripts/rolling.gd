extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var player1 = get_node("Panel/Panel/Panel2/Panel5/player1")
	player1.play("default2")
	
	var player2 = get_node("Panel/Panel/Panel2/Panel4/player2")
	player2.play("default2")
	
	var player3 = get_node("Panel/Panel/Panel2/Panel3/player3")
	player3.play("default2")
	
	var player4 = get_node("Panel/Panel/Panel2/Panel2/player4")
	player4.play("default2")
	
	await get_tree().create_timer(3).timeout # wait 3 seconds
	get_tree().change_scene_to_file("res://scenes/chosen.tscn")
