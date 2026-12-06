class_name LoopRenderer
extends Node
## Mixes the song on a worker thread whenever it has changed. Without threads (a web export
## made without them) it is mixed on the main thread instead.

signal mixed(stream: AudioStreamWAV)

var song: Song

var _mixer := Mixer.new()
var _task := -1
var _result: AudioStreamWAV
var _stale := true


func invalidate() -> void:
	_stale = true


func is_busy() -> bool:
	return _stale or _task != -1


## The mix of the song as it is now, or null while one is still being made.
func current() -> AudioStreamWAV:
	return null if is_busy() else _result


func _process(_delta: float) -> void:
	if not Platform.threads:
		if _stale:
			_stale = false
			_result = _mixer.mix(song.snapshot())
			mixed.emit(_result)
		return
	if _task != -1 and WorkerThreadPool.is_task_completed(_task):
		_finish()
		# If the song changed meanwhile, this result is already old.
		if not _stale:
			mixed.emit(_result)
	if _task == -1 and _stale:
		_stale = false
		var copy := song.snapshot()
		_task = WorkerThreadPool.add_task(func() -> void: _result = _mixer.mix(copy))


func _finish() -> void:
	if _task != -1:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1


func _exit_tree() -> void:
	_finish()
