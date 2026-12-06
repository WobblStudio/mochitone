class_name WebFiles
extends RefCounted
## A browser has no folders to browse: files are saved as downloads and opened with
## the browser's own picker.

const SCRATCH := "user://download"

const PICKER := """window.pickFile = function (accept, done) {
	const input = document.createElement("input");
	input.type = "file";
	input.accept = accept;
	input.onchange = async () => {
		const file = input.files[0];
		done(file.name, await file.arrayBuffer());
	};
	input.click();
};"""

# JavaScript can only call back while the callback is still referenced.
static var _on_picked: JavaScriptObject


static func is_web() -> bool:
	return OS.has_feature("web")


## Writes a file with `write`, which takes a path and returns an Error, then downloads it.
static func download(file_name: String, mime: String, write: Callable) -> Error:
	var path := SCRATCH.path_join(file_name)
	DirAccess.make_dir_recursive_absolute(SCRATCH)
	var error: Error = write.call(path)
	if error == OK:
		JavaScriptBridge.download_buffer(FileAccess.get_file_as_bytes(path), file_name, mime)
		DirAccess.remove_absolute(path)
	return error


## Asks for a file, then calls `read` with the path of a temporary copy of it.
static func pick(accept: String, read: Callable) -> void:
	_on_picked = JavaScriptBridge.create_callback(func(args: Array) -> void:
		var path := SCRATCH.path_join(args[0])
		DirAccess.make_dir_recursive_absolute(SCRATCH)
		var file := FileAccess.open(path, FileAccess.WRITE)
		file.store_buffer(JavaScriptBridge.js_buffer_to_packed_byte_array(args[1]))
		file.close()
		read.call(path)
		DirAccess.remove_absolute(path))
	JavaScriptBridge.eval(PICKER, true)
	JavaScriptBridge.get_interface("window").pickFile(accept, _on_picked)
