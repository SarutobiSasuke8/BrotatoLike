extends Node

signal health_changed(current: int, maximum: int)
signal gold_changed(amount: int)
signal xp_changed(current: int, next_level: int)
signal kills_changed(total: int)

var wave:             int        = 1
var gold:             int        = 0
var xp:               int        = 0
var xp_to_next:       int        = 10
var player_level:     int        = 1
var kills:            int        = 0
var selected_character: Dictionary = {}

var stats := {
	"max_health":   100,
	"speed":        200.0,
	"damage":       15,
	"fire_rate":    1.0,
	"bullet_speed": 400.0,
	"armor":        0,
	"xp_mult":      1.0,
	"gold_mult":    1.0,
}

const CHARACTERS: Array = [
	{
		"name":  "Brawler",
		"desc":  "Hard-hitting warrior. Massive damage but slow on their feet.",
		"tags":  ["↑↑ Damage", "↓ Speed"],
		"color": Color(0.90, 0.28, 0.20),
		"stat_overrides": {"damage": 30, "speed": 140.0},
		"weapon": "shotgun",
		"weapon_name": "Shotgun",
	},
	{
		"name":  "Runner",
		"desc":  "Swift and elusive. Blazing speed but dangerously fragile.",
		"tags":  ["↑↑ Speed", "↓ Max HP"],
		"color": Color(0.20, 0.82, 0.40),
		"stat_overrides": {"speed": 340.0, "max_health": 65},
		"weapon": "smg",
		"weapon_name": "SMG",
	},
	{
		"name":  "Tank",
		"desc":  "Built like a fortress. Enormous HP and armor, but fires slowly.",
		"tags":  ["↑↑ Max HP", "↑ Armor", "↓ Fire Rate"],
		"color": Color(0.38, 0.52, 0.92),
		"stat_overrides": {"max_health": 220, "armor": 5, "fire_rate": 0.6},
		"weapon": "pistol",
		"weapon_name": "Pistol",
	},
]

const UPGRADES: Array = [
	{"label": "+25 Max HP",       "stat": "max_health",   "value": 25,   "cost": 8},
	{"label": "+5 Damage",        "stat": "damage",       "value": 5,    "cost": 10},
	{"label": "+0.3 Fire Rate",   "stat": "fire_rate",    "value": 0.3,  "cost": 12},
	{"label": "+30 Speed",        "stat": "speed",        "value": 30.0, "cost": 6},
	{"label": "+2 Armor",         "stat": "armor",        "value": 2,    "cost": 8},
	{"label": "+80 Bullet Speed", "stat": "bullet_speed", "value": 80.0, "cost": 7},
	{"label": "+20% XP",          "stat": "xp_mult",      "value": 0.2,  "cost": 5},
	{"label": "+20% Gold",        "stat": "gold_mult",    "value": 0.2,  "cost": 5},
]

func select_character(character: Dictionary) -> void:
	selected_character = character

func apply_upgrade(upgrade: Dictionary) -> void:
	stats[upgrade.stat] += upgrade.value

func add_xp(amount: int) -> void:
	xp += int(amount * stats.xp_mult)
	while xp >= xp_to_next:
		xp -= xp_to_next
		xp_to_next = int(xp_to_next * 1.4)
		player_level += 1
		AudioManager.play_sfx("level_up")
	emit_signal("xp_changed", xp, xp_to_next)

func add_gold(amount: int) -> void:
	gold += int(amount * stats.gold_mult)
	emit_signal("gold_changed", gold)

func add_kill() -> void:
	kills += 1
	emit_signal("kills_changed", kills)

func reset() -> void:
	wave        = 1
	gold        = 0
	xp          = 0
	xp_to_next  = 10
	player_level = 1
	kills       = 0
	stats = {
		"max_health":   100,
		"speed":        200.0,
		"damage":       15,
		"fire_rate":    1.0,
		"bullet_speed": 400.0,
		"armor":        0,
		"xp_mult":      1.0,
		"gold_mult":    1.0,
	}
	# Apply chosen character's stat overrides on top of defaults
	for key in selected_character.get("stat_overrides", {}):
		stats[key] = selected_character["stat_overrides"][key]
