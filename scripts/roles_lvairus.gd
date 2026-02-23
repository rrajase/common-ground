extends Control

const all_assignments = [[1,2,3,4],[1,2,4,3],[1,3,2,4],[1,3,4,2],[1,4,2,3],[1,4,3,2],
						[2,1,3,4],[2,1,4,3],[2,3,1,4],[2,3,4,1],[2,4,1,3],[2,4,3,1],
						[3,2,1,4],[3,2,4,1],[3,1,2,4],[3,1,4,2],[3,4,2,1],[3,4,1,2],
						[4,2,3,1],[4,2,1,3],[4,3,2,1],[4,3,1,2],[4,1,2,3],[4,1,3,2],]
						
const Farm = {
	"name": "Local Farmer",
	"texture": "res://assets/v1-pixel-art/player-farm.png",
	"goal": {
		"icon" : "res://assets/v1-pixel-art/icon-farmvalue.png",
		"val": "60",
	},
	"ability": "Veto any project proposal on your land.",
}

const Econ = {
	"name": "Economist",
	"texture": "res://assets/v1-pixel-art/player-econ.png",
	"goal": {
		"icon" : "res://assets/v1-pixel-art/icon-economy.png",
		"val": "30",
	},
	"ability": "Once per game, half the cost of a project.",
}

const Comm = {
	"name": "Community Leader",
	"texture": "res://assets/cards/role_cards/comm.svg",
	"goal": {
		"icon" : "res://assets/v1-pixel-art/icon-community.png",
		"val": "30",
	},
	"ability": "Once per game, use an extra vote.",
}

const Env = {
	"name": "Environmentalist",
	"texture": "res://assets/v1-pixel-art/player-env.png",
	"goal": {
		"icon" : "res://assets/v1-pixel-art/icon-environment.png",
		"val": "30	",
	},
	"ability": "Once per game, double a projects’s environmental score.",
}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var p1_texture = $"4-person-display/player1/img"
	
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
