extends Control
## The SFX screen. Holds the current sound and connects the parts around it.

const SFXRConfig = preload("res://addons/gdfxr/SFXRConfig.gd")

enum FileItem { OPEN, SAVE }

# Replaced by the app, so that Music sees the same sounds.
var kept := KeptSounds.new()
var history := SoundHistory.new()
var current: Sound
var file_menu: PopupMenu

# True while the newest request is a slider edit, whose result only refreshes the sliders.
var _from_edit := false
# Phones have no keyboard to explain.
var _hint := "" if Platform.mobile \
		else "space: play   1-8: new sound   Ctrl+E: export"

@onready var header: HBoxContainer = %Header
@onready var status_bar: PanelContainer = %Status
@onready var player: AudioStreamPlayer = %Player
@onready var files: SoundFiles = %Files
@onready var renderer: BackgroundRender = %Renderer


func _ready() -> void:
	%Screen.player = player
	file_menu = %Header.file_button.get_popup()
	# A popup inside a MenuButton has no node to connect to in the editor.
	file_menu.id_pressed.connect(_on_file_item)
	%Kept/Shelf.setup(kept)
	for panel in [%Sliders, %Advanced]:
		panel.explained.connect(func(text: String) -> void: status_bar.hint = text)
	set_advanced(false)
	%Pads.select("")
	set_status(_hint)
	update_buttons()


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if not key.pressed or key.echo:
		return
	if key.ctrl_pressed or key.meta_pressed:
		_command(key)
		return
	var number := key.physical_keycode - KEY_1
	if number >= 0 and number < %Pads.PADS.size():
		%Pads.choose(number)
	elif key.physical_keycode == KEY_SPACE and current:
		play()


func _command(key: InputEventKey) -> void:
	if key.keycode == KEY_Y or (key.keycode == KEY_Z and key.shift_pressed):
		redo()
	elif key.keycode == KEY_Z:
		undo()
	elif key.keycode == KEY_E and current:
		export()
	elif key.keycode == KEY_S and current:
		save()
	elif key.keycode == KEY_O:
		files.open_sfxr()


func play() -> void:
	player.play()
	%Screen.started()


func stop() -> void:
	player.stop()


## Switches the controls under the screen. The sound and its history stay as they are.
func set_advanced(advanced: bool) -> void:
	%Advanced.visible = advanced
	%Sliders.visible = not advanced
	%Tabs.visible = advanced # the page buttons share the heading row
	%Simple.theme_type_variation = "" if advanced else "Selected"
	%AdvancedMode.theme_type_variation = "Selected" if advanced else ""
	status_bar.hint = ""


func make_sound(category: int, kind: String) -> void:
	var config := SFXRConfig.new()
	if category == %Pads.RANDOM:
		config.randomize()
	else:
		config.randomize_in_category(category)
	_from_edit = false
	_generate(config, kind)
	%Pads.select(kind)


func make_similar() -> void:
	var source := renderer.pending()
	if source.is_empty():
		source = {"config": current.config, "kind": current.kind}
	var config := SFXRConfig.new()
	config.copy_from(source["config"])
	config.mutate()
	_from_edit = false
	_generate(config, source["kind"])


func _on_settings_edited(config: SFXRConfig) -> void:
	# Both modes must build on the newest settings, even before the audio is ready.
	%Sliders.show_config(config)
	%Advanced.show_config(config)
	_from_edit = true
	_generate(config, current.kind)


# Makes the sound off the main thread, so a slow one does not freeze the window.
func _generate(config: SFXRConfig, kind: String) -> void:
	set_status("making sound...")
	renderer.render(config, kind)


func _on_rendered(sound: Sound) -> void:
	show_new(sound, not _from_edit)


func show_new(sound: Sound, force := true) -> void:
	if current:
		history.push(current)
	show_sound(sound, force)


## `force` replaces any slider change still waiting, as a different sound is now shown.
func show_sound(sound: Sound, force := true) -> void:
	# A slider change still being generated is now out of date.
	renderer.cancel()
	current = sound
	player.stream = sound.stream
	# A sound that arrives after the player has left for Music stays quiet.
	if is_visible_in_tree():
		play()
	%Sliders.show_config(sound.config, force)
	%Advanced.show_config(sound.config, force)
	%Screen.title = "%s  %.2fs" % [sound.kind, sound.stream.get_length()]
	# Opened and undone sounds can be silent too, so check every sound.
	var silent := sound.config.p_freq_limit > sound.config.p_base_freq
	set_status("min pitch is above start: this is silent" if silent else _hint)
	%Pads.select(sound.kind)
	%Kept/Shelf.mark(current)
	update_buttons()


func undo() -> void:
	if history.can_undo():
		show_sound(history.undo(current))


func redo() -> void:
	if history.can_redo():
		show_sound(history.redo(current))


func keep() -> void:
	kept.keep(current)
	set_status("kept   |   right-click or hold a kept sound to remove it")


func save() -> void:
	files.save_sfxr(current)


func export() -> void:
	files.export_wav(current)


func set_status(text: String) -> void:
	status_bar.message = text


func update_buttons() -> void:
	%Play.disabled = current == null
	%Mutate.disabled = current == null
	%Header.export_button.disabled = current == null
	file_menu.set_item_disabled(file_menu.get_item_index(FileItem.SAVE), current == null)
	%Header.undo_button.disabled = not history.can_undo()
	%Header.redo_button.disabled = not history.can_redo()
	%Keep.disabled = current == null or kept.is_full()


func _on_shelf_changed() -> void:
	%Kept/Shelf.mark(current)
	update_buttons()


func _on_file_item(id: int) -> void:
	match id:
		FileItem.OPEN:
			files.open_sfxr()
		FileItem.SAVE:
			save()
