class_name KeptSounds
extends RefCounted
## The sounds the player has kept. SFX shows them on the shelf and Music plays them.
## The app saves them between sessions.

const SLOTS := 8

signal changed

var _sounds: Array[Sound] = []


func _init() -> void:
	_sounds.resize(SLOTS)


func keep(sound: Sound) -> void:
	var slot := _sounds.find(null)
	if slot != -1:
		_sounds[slot] = sound
		changed.emit()


func put(slot: int, sound: Sound) -> void:
	_sounds[slot] = sound
	changed.emit()


func remove(slot: int) -> void:
	_sounds[slot] = null
	changed.emit()


func at(slot: int) -> Sound:
	return _sounds[slot]


func is_full() -> bool:
	return not _sounds.has(null)


func is_empty() -> bool:
	return _sounds.count(null) == SLOTS
