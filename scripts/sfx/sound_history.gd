class_name SoundHistory
extends RefCounted
## Undo and redo stacks of sounds, newest last.

const LIMIT := 50

var _undo: Array[Sound] = []
var _redo: Array[Sound] = []


func push(sound: Sound) -> void:
	_redo.clear()
	_undo.append(sound)
	if _undo.size() > LIMIT:
		_undo.pop_front()


func undo(current: Sound) -> Sound:
	_redo.append(current)
	return _undo.pop_back()


func redo(current: Sound) -> Sound:
	_undo.append(current)
	return _redo.pop_back()


func can_undo() -> bool:
	return not _undo.is_empty()


func can_redo() -> bool:
	return not _redo.is_empty()
