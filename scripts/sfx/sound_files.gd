class_name SoundFiles
extends Node
## File dialogs for reading and writing sounds.

const SFXRConfig = preload("res://addons/gdfxr/SFXRConfig.gd")

# The size of an sfxr file by version. A shorter file was cut off and would load as zeros.
const FILE_SIZES := {100: 89, 101: 101, 102: 105}

signal message(text: String)
signal opened(sound: Sound)

@onready var _dialog: FileDialog = $Dialog
var _on_path: Callable


func export_wav(sound: Sound) -> void:
	_save(sound.kind + ".wav", "*.wav ; WAV audio", "audio/wav", write_wav.bind(sound))


func write_wav(path: String, sound: Sound) -> Error:
	var error := Platform.save_wav(path, sound.stream)
	_report(error, "exported", path)
	return error


func save_sfxr(sound: Sound) -> void:
	_save(sound.kind + ".sfxr", "*.sfxr ; SFXR sound", "application/octet-stream",
			write_sfxr.bind(sound))


func write_sfxr(path: String, sound: Sound) -> Error:
	var error := sound.config.save(path) as Error
	_report(error, "saved", path)
	return error


func open_sfxr() -> void:
	if WebFiles.is_web():
		WebFiles.pick(".sfxr", read_sfxr)
		return
	_ask(FileDialog.FILE_MODE_OPEN_FILE, "*.sfxr ; SFXR sound", "", read_sfxr)


func read_sfxr(path: String) -> void:
	var config := SFXRConfig.new()
	var error := _check_size(path)
	if error == OK:
		error = config.load(path) as Error
	if error == OK:
		Params.clamp_config(config)
		opened.emit(Sound.render(config, "mochi"))
	_report(error, "opened", path)


func _check_size(path: String) -> Error:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return FileAccess.get_open_error()
	var version := file.get_32()
	if not FILE_SIZES.has(version):
		return ERR_FILE_UNRECOGNIZED
	return OK if file.get_length() >= FILE_SIZES[version] else ERR_FILE_CORRUPT


# A browser downloads the file; everywhere else a dialog asks where to put it.
func _save(file_name: String, filter: String, mime: String, write: Callable) -> void:
	if WebFiles.is_web():
		WebFiles.download(file_name, mime, write)
	else:
		_ask(FileDialog.FILE_MODE_SAVE_FILE, filter, file_name, write)


func _on_file_selected(path: String) -> void:
	_on_path.call(path)


func _ask(mode: FileDialog.FileMode, filter: String, file_name: String,
		on_path: Callable) -> void:
	_on_path = on_path
	_dialog.file_mode = mode
	_dialog.filters = PackedStringArray([filter])
	_dialog.current_file = file_name
	# Small enough to fit the canvas if there is no native dialog.
	_dialog.popup_centered(Vector2i(420, 230))


func _report(error: Error, done: String, path: String) -> void:
	if error == OK:
		message.emit("%s %s" % [done, Platform.file_name_of(path)])
	else:
		message.emit("could not use %s: %s" % [Platform.file_name_of(path), error_string(error)])
