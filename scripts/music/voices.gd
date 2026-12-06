class_name Voices
extends Node
## Notes held down right now. Each sounds until it is released.

const MAX_VOICES := 8
const RELEASE_SECONDS := 0.04

var _held := {} # id -> AudioStreamPlayer


func start(id: int, stream: AudioStream, semitones: int) -> void:
	release(id)
	if _held.size() >= MAX_VOICES:
		release(_held.keys()[0])
	var voice := AudioStreamPlayer.new()
	voice.stream = stream
	voice.pitch_scale = pow(2.0, semitones / 12.0)
	add_child(voice)
	voice.play()
	_held[id] = voice


func release(id: int) -> void:
	if not _held.has(id):
		return
	var voice: AudioStreamPlayer = _held[id]
	_held.erase(id)
	var fade := voice.create_tween()
	# Finishes even if the screen is disabled meanwhile, or the player would never be freed.
	fade.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	fade.tween_property(voice, "volume_db", -60.0, RELEASE_SECONDS)
	fade.tween_callback(voice.queue_free)


func release_all() -> void:
	for id: int in _held.keys():
		release(id)
