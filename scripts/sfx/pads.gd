extends HBoxContainer
## The sound generators. The current sound's pad is highlighted.

const SFXRConfig = preload("res://addons/gdfxr/SFXRConfig.gd")
const RANDOM := -1

signal chosen(category: int, kind: String)

# What each pad makes, in the order of the buttons: [label, category, kind]
const PADS := [
	["Coin", SFXRConfig.Category.PICKUP_COIN, "coin"],
	["Laser", SFXRConfig.Category.LASER_SHOOT, "laser"],
	["Explode", SFXRConfig.Category.EXPLOSION, "explode"],
	["Power", SFXRConfig.Category.POWERUP, "power"],
	["Hit", SFXRConfig.Category.HIT_HURT, "hit"],
	["Jump", SFXRConfig.Category.JUMP, "jump"],
	["Blip", SFXRConfig.Category.BLIP_SELECT, "blip"],
	["Random", RANDOM, "random"],
]

var buttons := {} # kind -> Button


func _ready() -> void:
	for index in PADS.size():
		buttons[PADS[index][2]] = get_child(index)
		get_child(index).get_node("Key").visible = not Platform.mobile


func choose(index: int) -> void:
	if index >= 0 and index < PADS.size():
		chosen.emit(PADS[index][1], PADS[index][2])


func select(kind: String) -> void:
	for pad: Array in PADS:
		var button: Button = buttons[pad[2]]
		button.theme_type_variation = "Selected" if pad[2] == kind else ""
