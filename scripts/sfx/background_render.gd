class_name BackgroundRender
extends Node
## Generates sounds on a worker thread so the window keeps responding.
## Only the newest request is delivered. Without threads (a web export made without them)
## the sound is made on the main thread, one frame after it is asked for.

const SFXRConfig = preload("res://addons/gdfxr/SFXRConfig.gd")

signal rendered(sound: Sound)

var _task := -1
var _result: Sound
var _wanted := {} # the newest request not yet delivered
var _making := {} # the request on the thread


func render(config: SFXRConfig, kind: String) -> void:
	_wanted = {"config": config, "kind": kind}
	if Platform.threads and _task == -1:
		_start()


func cancel() -> void:
	_wanted = {}


## The "config" and "kind" of the sound on its way, or empty if there is none.
func pending() -> Dictionary:
	return _wanted


func _process(_delta: float) -> void:
	if not Platform.threads:
		if not _wanted.is_empty():
			var request := _wanted
			_wanted = {}
			rendered.emit(Sound.render(request["config"], request["kind"]))
		return
	if _task == -1 or not WorkerThreadPool.is_task_completed(_task):
		return
	WorkerThreadPool.wait_for_task_completion(_task)
	_task = -1
	if _wanted.is_empty():
		return
	# A newer request may have come in while this one was being made.
	if not is_same(_wanted, _making):
		_start()
		return
	_wanted = {}
	rendered.emit(_result)


func _exit_tree() -> void:
	if _task != -1:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1


func _start() -> void:
	_making = _wanted
	var config: SFXRConfig = _making["config"]
	var kind: String = _making["kind"]
	_task = WorkerThreadPool.add_task(func() -> void: _result = Sound.render(config, kind))
