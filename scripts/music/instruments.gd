class_name Instruments
extends RefCounted
## The built-in instruments and drum kit. Each is rendered once and then reused.

const SFXRConfig = preload("res://addons/gdfxr/SFXRConfig.gd")

# Tuned to a C (C4, C2 and C4).
const MELODIC: Array[String] = ["Piano", "Bass", "Synth"]

# In the order of the pads.
const DRUMS := ["Kick", "Snare", "Hat", "Clap", "Tom", "Crash"]

static var _made := {} # name -> Sound


static func make(title: String) -> Sound:
	if not _made.has(title):
		var sound := Sound.new()
		sound.config = SFXRConfig.new() # unused: these are not retro effects
		sound.kind = "mochi"
		sound.stream = _render(title)
		_made[title] = sound
	return _made[title]


static func make_kit() -> Array[Sound]:
	var kit: Array[Sound] = []
	for title: String in DRUMS:
		kit.append(make(title))
	return kit


static func _render(title: String) -> AudioStreamWAV:
	match title:
		"Piano":
			return Synth.piano()
		"Bass":
			return Synth.bass()
		"Synth":
			return Synth.synth()
		"Kick":
			return Synth.kick()
		"Snare":
			return Synth.snare()
		"Hat":
			return Synth.hat()
		"Clap":
			return Synth.clap()
		"Tom":
			return Synth.tom()
		_:
			return Synth.crash()
