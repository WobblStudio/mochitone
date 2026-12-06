class_name SoundPanel
extends VBoxContainer
## The slider rows placed inside it edit the current sound. Simple and Advanced both use it.

const SFXRConfig = preload("res://addons/gdfxr/SFXRConfig.gd")

signal edited(config: SFXRConfig)
## Text for the status bar, empty when the slider is left.
signal explained(text: String)

## Stops the lowest-pitch limit from silencing the sound when the pitch is lowered.
@export var keep_audible := false

var rows := {} # property -> SliderRow

var _config: SFXRConfig


func _ready() -> void:
	for node: Node in find_children("*", "PanelContainer", true, false):
		var row := node as SliderRow
		if row:
			rows[row.property] = row
			row.editable = false
			row.committed.connect(_on_committed.bind(row.property))
			row.activated.connect(_on_row_activated.bind(row))


func show_config(config: SFXRConfig, force := false) -> void:
	_config = config
	for property: String in rows:
		var row: SliderRow = rows[property]
		row.editable = config != null
		row.show_value(config.get(property) if config else row.default_value, force)


func change(property: String, value: Variant) -> void:
	if _config == null:
		return
	var config := SFXRConfig.new()
	config.copy_from(_config)
	config.set(property, value)
	if keep_audible and property == "p_base_freq":
		config.p_freq_limit = minf(config.p_freq_limit, config.p_base_freq)
	# Later changes build on this one, even before its audio is ready.
	_config = config
	edited.emit(config)


func _on_committed(value: float, property: String) -> void:
	change(property, value)


func _on_row_activated(active: bool, row: SliderRow) -> void:
	explained.emit("%s: %s" % [row.title, row.explanation] if active else "")
