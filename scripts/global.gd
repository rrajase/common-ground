extends Node

signal metrics_changed

# Roles of each player
var player1 = ""
var player2 = ""
var player3 = ""
var player4 = ""

# Values of each metric
var community: int = 0:
	set(value):
		community = value
		metrics_changed.emit()

var economy: int = 0:
	set(value):
		economy = value
		metrics_changed.emit()

var environment: int = 0:
	set(value):
		environment = value
		metrics_changed.emit()

var landvalue: int = 25:
	set(value):
		landvalue = value
		metrics_changed.emit()

var fund: int = 100:
	set(value):
		fund = value
		metrics_changed.emit()

# Goals for game win
const community_goal = 50
const economy_goal = 50
const environment_goal = 50
const landvalue_goal = 50

# Role information
const ROLES := {
	"comm": {
		"name": "Community Leader",
		"color": "1B4398",
		"texture": "res://assets/v1-pixel-art/player-comm.png",
		"goal_icon": "res://assets/v1-pixel-art/icon-community.png",
		"goal_value": 100,
		"goal_color": "#347BE6",
		"ability": "Once per game, use an extra vote.",
		"icon_index": 0,
	},
	"env": {
		"name": "Environmentalist",
		"color": "388A15",
		"texture": "res://assets/v1-pixel-art/player-env.png",
		"goal_icon": "res://assets/v1-pixel-art/icon-environment.png",
		"goal_value": 100,
		"goal_color": "#388A15",
		"ability": "Once per game, double a project's environmental score.",
		"icon_index": 1,
	},
	"econ": {
		"name": "Green Economist",
		"color": "A66C09",
		"texture": "res://assets/v1-pixel-art/player-econ.png",
		"goal_icon": "res://assets/v1-pixel-art/icon-economy.png",
		"goal_value": 100,
		"goal_color": "#DB900D",
		"ability": "Once per game, halve the cost of a project.",
		"icon_index": 2,
	},
	"farm": {
		"name": "Local Farmer",
		"color": "AD2727",
		"texture": "res://assets/v1-pixel-art/player-farm.png",
		"goal_icon": "res://assets/v1-pixel-art/icon-farmvalue.png",
		"goal_value": 100,
		"goal_color": "#AD2727",
		"ability": "Once per game, increase the land value on land that isn't yours.",
		"icon_index": 3,
	},
}

static func role_name(key: String) -> String:
	return ROLES[key]["name"]

static func role_color(key: String) -> String:
	return ROLES[key]["color"]

# Keep track of voting
static func make_voted_dict() -> Dictionary:
	var d = {}
	for key in ROLES:
		d[key] = ""
	return d

# Keep track of abilities
static func make_ability_dict() -> Dictionary:
	var d = {}
	for key in ROLES:
		d[key] = false
	return d

var used_ability = {"comm": false, "env": false, "econ": false, "farm": false}

# Proposed project info
var winner = ["", "", ""]
var chosen = []

# Keep track of rounds
const MAX_ROUNDS := 4
var current_round: int = 1

# Proposals for the current round: Array of { "card_data": LandOptionCardData, "role_key": String, "role_name": String }
var proposals: Array = []

# The winning LandOptionCardData for the current round
var winning_card_data: LandOptionCardData = null
var winning_role_key: String = ""
var winning_card_land = -1

# Persisted winning cards across rounds: Array of { "card_data": LandOptionCardData, "local_position": Vector2 }
var placed_cards: Array = []

# Event snapshot (set by EventScene before transitioning to Summary)
var last_event_name: String = ""
var last_event_protection_count: int = 0
var last_event_effects: Dictionary = {}  # { "env": int, "econ": int, "comm": int, "lv": int, "fund": int }

# Votes (for negotiating with Big Farm Co)
var votes: int = 0

# Vetoed (keeps track of if we are going back bc of a veto)
var veto = false
# Unused land on grid for tracking residual effects 
var open_corp_tiles: int = 0
var open_local_tiles: int = 0
var open_abandoned_tiles: int = 0

# To reset metric after ability
var double_environment = false
var halve_cost = false
var add_land_value = false

# for current land type when placing projects
#var current_land_type: int = 0

# for scrolling text
const CHAR_READ_RATE = 0.01

func playAgain() -> void:
	# RESET ALL GLOBAL VARS
	player1 = ""
	player2 = ""
	player3 = ""
	player4 = ""

	community = 0
	economy = 0
	environment = 0
	landvalue = 50

	fund = 100

	used_ability = make_ability_dict()

	winner = ["", "", ""]
	chosen = []

	current_round = 1

	# Proposals for the current round: Array of { "card_data": LandOptionCardData, "role_key": String, "role_name": String }
	proposals = []

	# The winning LandOptionCardData for the current round
	winning_card_data = null
	winning_role_key = ""
	winning_card_land = -1

	# Persisted winning cards across rounds: Array of { "card_data": LandOptionCardData, "local_position": Vector2 }
	placed_cards = []

	open_corp_tiles = 0
	open_local_tiles = 0
	open_abandoned_tiles = 0

	double_environment = false
	halve_cost = false

	# GO back to Main Menu
	get_tree().change_scene_to_file("res://scenes/game_structure/MainMenu.tscn")
