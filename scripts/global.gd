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

var economy: int = 20:
	set(value):
		economy = value
		metrics_changed.emit()

var environment: int = 30:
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

var community_goal = 100
var economy_goal = 100
var environment_goal = 100
var landvalue_goal = 100

var used_ability = {"Community Leader": false, "Environmentalist": true, "Green Economist": false, "Local Farmer": false}

var winner = ""
var chosen = []
