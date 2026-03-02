extends Control


var text_page = 1

func _on_next_pressed() -> void:
	var story_panel = $Panel/Story
	text_page += 1
	if text_page == 1:
		story_panel.text = "You currently live in Townsville, a small community in California’s Central Valley. Agriculture currently dominates the local industry.\n\nHowever, current unsustainable agricultural practices, particularly perpetuated by large corporations, have led unlivable air quality and a severe lack of water. You and your community cannot sustainably live under these conditions."
	if text_page == 2:
		story_panel.text = "Therefore, in this game, you and your fellow community members will be exploring Multi-Benefit Land Repurposing around your community.\n\nThis is a way of retiring cropland and replacing that land with something that will have more positive effects on the success metrics: community, economy, environment, and land value."
	if text_page == 3:
		story_panel.text = "You will be portraying one of the following roles: Community Leader, Environmentalist, Green Economist, and Local Farmer. Each of these roles has a unique goal and ability.\n\nAssign roles to find out more!"
		$Next.text = "Assign Roles"
	if text_page == 4:
		#get_tree().change_scene_to_file("res://scenes/chooseRoles.tscn")
		get_tree().change_scene_to_file("res://scenes/roles-lvairus.tscn")
	
