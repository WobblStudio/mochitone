class_name Recorder
extends RefCounted
## Turns held keys into notes, and groups them into takes that can be undone.

var song: Song
var takes: Array = [] # each take is an array of [track, note]

var _take: Array = []
var _held := {} # key id -> {track, pitch, from, since}


func press(id: int, track: int, pitch: int, from: float) -> void:
	_held[id] = {"track": track, "pitch": pitch, "from": from, "since": Time.get_ticks_msec()}


## Writes the note for a key coming up. Returns false if it was not being recorded.
func release(id: int) -> bool:
	if not _held.has(id):
		return false
	var held: Dictionary = _held[id]
	_held.erase(id)
	var track: int = held["track"]
	var seconds: float = (Time.get_ticks_msec() - held["since"]) / 1000.0
	var length := 1
	if track != Song.DRUMS:
		length = maxi(1, roundi(seconds / Song.step_seconds(song.bpm)))
	add(track, Song.snap(held["from"], song.bpm), length, held["pitch"])
	return true


func add(track: int, start: int, length: int, pitch: int) -> void:
	_take.append([track, song.add(track, start, length, pitch)])


func finish_held() -> bool:
	var any := not _held.is_empty()
	for id: int in _held.keys():
		release(id)
	return any


func finish() -> bool:
	finish_held()
	if _take.is_empty():
		return false
	takes.append(_take)
	_take = []
	return true


func undo() -> bool:
	if takes.is_empty():
		return false
	for entry: Array in takes.pop_back():
		song.remove(entry[0], entry[1])
	return true
