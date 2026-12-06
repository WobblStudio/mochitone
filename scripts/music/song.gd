class_name Song
extends RefCounted
## Four tracks looping over four bars. Times are counted in sixteenth-note steps.

const BARS := 4
const STEPS_PER_BAR := 16
const STEPS := BARS * STEPS_PER_BAR
const TRACKS := 4
const DRUMS := 3 # the track whose notes pick a drum rather than a pitch
const MIN_BPM := 60
const MAX_BPM := 200
const LOWEST := -36 # semitones from the instrument's own pitch
const HIGHEST := 48


class Note:
	var start: int
	var length: int
	var pitch: int # semitones, or the drum number on the drum track

	func _init(note_start: int, note_length: int, note_pitch: int) -> void:
		start = note_start
		length = note_length
		pitch = note_pitch


class Track:
	var title := ""
	var sound: Sound # unused on the drum track
	var kit: Array[Sound] = [] # used only on the drum track
	var volume := 0.8
	var muted := false
	var notes: Array[Note] = []


var bpm := 120
var tracks: Array[Track] = []


func _init() -> void:
	for i in TRACKS:
		tracks.append(Track.new())


static func step_seconds(tempo: int) -> float:
	return 60.0 / (tempo * 4)


## The nearest step to a moment in the loop. The very end snaps round to the start.
static func snap(seconds: float, tempo: int) -> int:
	return posmod(roundi(seconds / step_seconds(tempo)), STEPS)


func add(track: int, start: int, length: int, pitch: int) -> Note:
	var notes := tracks[track].notes
	for note in notes:
		if note.start == start and note.pitch == pitch:
			notes.erase(note)
			break
	var added := Note.new(posmod(start, STEPS), clampi(length, 1, STEPS), pitch)
	notes.append(added)
	return added


func remove(track: int, note: Note) -> void:
	tracks[track].notes.erase(note)


## A copy the mixer can read on another thread while the player keeps editing.
func snapshot() -> Song:
	var copy := Song.new()
	copy.bpm = bpm
	for i in TRACKS:
		var from := tracks[i]
		var to: Track = copy.tracks[i]
		to.title = from.title
		to.sound = from.sound
		to.kit = from.kit.duplicate()
		to.volume = from.volume
		to.muted = from.muted
		for note in from.notes:
			to.notes.append(Note.new(note.start, note.length, note.pitch))
	return copy
