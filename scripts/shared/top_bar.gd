extends HBoxContainer
## The bar at the top of both screens: SFX or Music, undo, redo, file menu and export.

signal tool_picked(tool_name: String)
signal credits_picked

const CREDITS_ID := 2 # in the File menu; the screens handle the others

## The tool of the screen this bar sits on. Its button is highlighted.
@export var tool := "SFX"

@onready var sfx_button: Button = %SfxTool
@onready var music_button: Button = %MusicTool
@onready var undo_button: Button = %Undo
@onready var redo_button: Button = %Redo
@onready var file_button: MenuButton = %File
@onready var export_button: Button = %Export


func _ready() -> void:
	var own := sfx_button if tool == "SFX" else music_button
	own.theme_type_variation = "Selected"
	# A popup inside a MenuButton has no node to connect to in the editor.
	file_button.get_popup().id_pressed.connect(_on_file_item)
	if Platform.mobile:
		var menu := file_button.get_popup()
		menu.set_item_text(0, "Open .sfxr")
		menu.set_item_text(1, "Save .sfxr")


func _on_tool_pressed(tool_name: String) -> void:
	tool_picked.emit(tool_name)


# Tapping the mochi or the name also opens the credits.
func _on_logo_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if click and click.button_index == MOUSE_BUTTON_LEFT and not click.pressed:
		credits_picked.emit()


func _on_file_item(id: int) -> void:
	if id == CREDITS_ID:
		credits_picked.emit()
