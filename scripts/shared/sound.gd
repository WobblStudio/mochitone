class_name Sound
extends RefCounted
## One generated sound: its settings, its audio and the kind of pad it came from.

const SFXRConfig = preload("res://addons/gdfxr/SFXRConfig.gd")
const SFXRGenerator = preload("res://addons/gdfxr/SFXRGenerator.gd")

## What a sound can be: the pads, and "mochi" for opened ones.
const KINDS := ["coin", "laser", "explode", "power", "hit", "jump", "blip", "random", "mochi"]

var config: SFXRConfig
var stream: AudioStreamWAV # 16 bit, 44.1 kHz: what plays is what is exported
var kind: String # one of KINDS


static func render(from: SFXRConfig, sound_kind: String) -> Sound:
	var sound := new()
	sound.config = from
	sound.stream = SFXRGenerator.new().generate_audio_stream(
			from, SFXRGenerator.WavBits.WAV_BITS_16)
	sound.kind = sound_kind
	return sound
