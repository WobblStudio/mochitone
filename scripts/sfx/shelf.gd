extends GridContainer
## Buttons for the kept sounds. Both screens show it.

const SLOTS := KeptSounds.SLOTS
# Short names, so that eight fit in a row.
const NAMES := {
	"coin": "Coin", "laser": "Laser", "explode": "Explode", "power": "Power",
	"hit": "Hit", "jump": "Jump", "blip": "Blip", "random": "Rand", "mochi": "File",
}

signal chosen(sound: Sound)
signal changed

var _kept: KeptSounds
var _buttons: Array[Button] = []


func _ready() -> void:
	_buttons.assign(get_children())


func setup(kept: KeptSounds) -> void:
	_kept = kept
	_kept.changed.connect(_on_kept_changed)
	_refresh()


func mark(current: Sound) -> void:
	for slot in SLOTS:
		var is_current := current != null and _kept.at(slot) == current
		_buttons[slot].theme_type_variation = "Selected" if is_current else ""


func _on_kept_changed() -> void:
	_refresh()
	changed.emit()


func _on_pressed(slot: int) -> void:
	if _kept.at(slot):
		chosen.emit(_kept.at(slot))


func _on_slot_input(event: InputEvent, slot: int) -> void:
	var click := event as InputEventMouseButton
	if click and click.pressed and click.button_index == MOUSE_BUTTON_RIGHT:
		_kept.remove(slot)


func _refresh() -> void:
	var hint: Label = get_parent().get_node_or_null("Hint")
	if hint:
		hint.visible = _kept.is_empty()
	for slot in SLOTS:
		var sound := _kept.at(slot)
		var button := _buttons[slot]
		button.text = NAMES.get(sound.kind, "Sound") if sound else ""
		button.visible = sound != null
