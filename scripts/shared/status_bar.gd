extends PanelContainer
## One line at the bottom of both screens for hints and results.

## The result of the last thing done.
var message := "":
	set(value):
		message = value
		_refresh()

## Explains the control in use. It covers the message until the control is left.
var hint := "":
	set(value):
		hint = value
		_refresh()

@onready var _label: Label = %Text


func _ready() -> void:
	_refresh()


func _refresh() -> void:
	if _label:
		_label.text = hint if not hint.is_empty() else message
