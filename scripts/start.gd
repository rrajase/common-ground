extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var commSum = get_node("Panel/Panel/Label7")
	var envSum = get_node("Panel/Panel/Label8")
	var landSum = get_node("Panel/Panel/Label9")
	var econSum = get_node("Panel/Panel/Label10")
	var fundSum = get_node("Panel/Panel/Label11")
	
	commSum.text = str(Global.community) + "/25"
	envSum.text = str(Global.environment) + "/25"
	landSum.text = str(Global.landvalue) + "/60"
	econSum.text = str(Global.economy) + "/25"
	fundSum.text = str(Global.fund) + " coins"


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func start() -> void:
	get_tree().change_scene_to_file("res://scenes/GameScreen.tscn")
