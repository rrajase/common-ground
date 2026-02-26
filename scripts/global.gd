extends Node

signal metrics_changed

var player1 = ""
var player2 = ""
var player3 = ""
var player4 = ""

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

var landvalue: int = 50:
	set(value):
		landvalue = value
		metrics_changed.emit()

var fund: int = 100:
	set(value):
		fund = value
		metrics_changed.emit()

const community_goal = 100
const economy_goal = 100
const environment_goal = 100
const landvalue_goal = 150

const communityLeader_goal = 125
const greenEconomist_goal = 125
const environmentalist_goal = 125
const localFarmer_goal = 175

var used_ability = {"Community Leader": false, "Environmentalist": false, "Green Economist": false, "Local Farmer": false}

var winner = ["", "", ""]
var chosen = []

const MAX_ROUNDS := 4
var current_round: int = 1

# Proposals for the current round: Array of { "card_data": LandOptionCardData, "role_key": String, "role_name": String }
var proposals: Array = []

# The winning LandOptionCardData for the current round
var winning_card_data: LandOptionCardData = null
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
var can_veto = false
# Unused land on grid for tracking residual effects 
var open_corp_tiles: int = 0
var open_local_tiles: int = 0
var open_abandoned_tiles: int = 0

# To reset metric after ability
var double_environment = false
var halve_cost = false

# for current land type when placing projects
#var current_land_type: int = 0
