extends Control
## Who made the app, opened from the File menu. Licenses opens the full text of every
## license the app ships under, as builds carry them inside the executable.

signal closed

# What the Licenses view shows, in order. The export presets pack these files.
const LICENSE_FILES := {
	"MOCHITONE (CODE)": "res://LICENSE",
	"THIRD-PARTY SOFTWARE": "res://THIRD_PARTY_NOTICES.txt",
	"MOCHITONE (ART)": "res://assets/LICENSE-ART.txt",
}

@onready var _license_view: Control = %LicenseView
@onready var _license_text: TextEdit = %Text


func _ready() -> void:
	# Leaving the credits any other way must not reopen on the licenses.
	visibility_changed.connect(func() -> void: _license_view.visible = false)


func _unhandled_key_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		if _license_view.visible:
			_on_back_pressed()
		else:
			closed.emit()


func _on_site_pressed() -> void:
	OS.shell_open("https://mochitone.wobbl.studio")


func _on_licenses_pressed() -> void:
	if _license_text.text.is_empty():
		var parts: Array[String] = []
		for title: String in LICENSE_FILES:
			var body := FileAccess.get_file_as_string(LICENSE_FILES[title])
			parts.append("%s\n\n%s" % [title, body if not body.is_empty() else "(missing)"])
		_license_text.text = "\n\n\n".join(parts)
	_license_text.scroll_vertical = 0
	_license_view.show()


func _on_back_pressed() -> void:
	_license_view.hide()


func _on_close_pressed() -> void:
	closed.emit()
