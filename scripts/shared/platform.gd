class_name Platform
extends RefCounted
## Differences between where the app runs: phones, browsers and Android's file dialog.

static var mobile := OS.has_feature("mobile")

## False in a web export made without thread support, where the worker pool cannot run
## anything beside the main thread.
static var threads := OS.has_feature("threads")


## Saves with `write`, which takes a path and returns an Error. A browser downloads the file
## under the name of `path`; everywhere else `path` is where it goes.
static func save(path: String, mime: String, write: Callable) -> Error:
	if WebFiles.is_web():
		return WebFiles.download(path.get_file(), mime, write)
	return write.call(path)


## Android's file dialog gives a content address, and writing a sample at a time to one takes
## seconds for a loop, so the file is made in the app's own folder first.
static func save_wav(path: String, stream: AudioStreamWAV) -> Error:
	if not path.begins_with("content://"):
		return stream.save_to_wav(path)
	const TEMP := "user://export.wav"
	var error := stream.save_to_wav(TEMP)
	if error != OK:
		return error
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_buffer(FileAccess.get_file_as_bytes(TEMP))
	file.close()
	DirAccess.remove_absolute(TEMP)
	return OK


# The dialog's content address has the folders escaped inside it.
static func file_name_of(path: String) -> String:
	if path.begins_with("content://"):
		path = path.uri_decode()
	return path.get_file()
