class_name SliderRow
extends PanelContainer
## A labelled slider for one sound setting.
## Drag or use the mouse wheel. Double-click to reset.

const SFXRConfig = preload("res://addons/gdfxr/SFXRConfig.gd")

signal committed(value: float)
signal activated(active: bool)

## The SFXRConfig property this row edits.
@export var property := ""
@export var title := ""
@export var explanation := ""
## Where the slider starts. Two-way settings always start at -1.
@export var lowest := 0.0
@export var label_width := 68

var default_value := 0.0
var editable := true:
	set(new_value):
		editable = new_value
		if is_node_ready():
			_apply_editable()

var _dragging := false

@onready var slider: HSlider = %Slider
@onready var _name: Label = %Name
@onready var _readout: Label = %Readout
@onready var _settle: Timer = %Settle


func _ready() -> void:
	default_value = SFXRConfig.new().get(property)
	_name.text = title
	_name.custom_minimum_size.x = label_width
	slider.min_value = -1.0 if property in Params.BIPOLAR else lowest
	slider.value = default_value
	_apply_editable()


## Shows a value without reporting a change. A change still waiting to be committed is
## newer than what a refresh shows, unless `force` drops it for a different sound.
func show_value(value: float, force := false) -> void:
	if force:
		_settle.stop()
	elif not _settle.is_stopped():
		return
	if not _dragging:
		slider.set_value_no_signal(value)
	_refresh()


func _apply_editable() -> void:
	slider.editable = editable
	modulate.a = 1.0 if editable else 0.45
	_refresh()


func _on_value_changed(_value: float) -> void:
	# Setting up the range in _ready is not a change by the player.
	if not is_node_ready():
		return
	_refresh()
	if not _dragging:
		_settle.start()


func _on_settled() -> void:
	committed.emit(slider.value)


func _on_drag_started() -> void:
	_dragging = true
	_settle.stop()
	_refresh()


func _on_drag_ended(changed: bool) -> void:
	_dragging = false
	_refresh()
	if changed:
		committed.emit(slider.value)


func _on_slider_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if editable and click and click.pressed and click.double_click \
			and click.button_index == MOUSE_BUTTON_LEFT:
		slider.set_value_no_signal(default_value)
		slider.accept_event()
		_refresh()
		committed.emit(slider.value)


func _set_hovered(hovered: bool) -> void:
	activated.emit(hovered)


func _refresh() -> void:
	_readout.text = str(roundi(slider.value * 100.0)) if editable else "-"
