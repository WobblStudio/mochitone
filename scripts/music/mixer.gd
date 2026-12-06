class_name Mixer
extends RefCounted
## Turns a song into one looping stream, so the timing is exact to the sample.

const RATE := 44100
const TRACK_GAIN := 0.5 # leaves headroom for several tracks at once
const FADE := 1323 # samples (30 ms) to fade out a note that is cut short
const KNEE := 0.8 # louder than this, the mix is eased rather than clipped

var _samples := {} # Sound -> its audio as floats


## Where a step begins. Rounded from the start each time so errors do not add up.
static func step_start(step: int, bpm: int) -> int:
	return roundi(step * RATE * 60.0 / (bpm * 4))


func mix(song: Song) -> AudioStreamWAV:
	var out := PackedFloat32Array()
	out.resize(step_start(Song.STEPS, song.bpm))
	for index in Song.TRACKS:
		var track := song.tracks[index]
		if track.muted:
			continue
		var gain := track.volume * TRACK_GAIN
		for note in track.notes:
			var start := step_start(note.start, song.bpm)
			if index == Song.DRUMS:
				# A drum always rings out in full.
				_add(out, _floats(track.kit[note.pitch]), start, 1.0, out.size(), gain)
			elif track.sound:
				var held := step_start(note.length, song.bpm)
				_add(out, _floats(track.sound), start, pow(2.0, note.pitch / 12.0), held, gain)
	return _to_stream(out)


# Adds one note, changing pitch by reading the source faster or slower.
# After `held` samples it fades out quickly, as letting go of a key does.
func _add(out: PackedFloat32Array, source: PackedFloat32Array, start: int,
		speed: float, held: int, gain: float) -> void:
	var length := out.size()
	# A tail past the end of the loop carries on at its beginning, once.
	var count := mini(mini(int(source.size() / speed), held + FADE), length)
	for i in count:
		var level := gain
		if i > held:
			level *= 1.0 - float(i - held) / FADE
		# Blending neighbouring samples keeps changed pitches clean.
		var at := i * speed
		var before := int(at)
		var after := mini(before + 1, source.size() - 1)
		out[(start + i) % length] += lerpf(source[before], source[after], at - before) * level


func _floats(sound: Sound) -> PackedFloat32Array:
	if not _samples.has(sound):
		var data := sound.stream.data
		var floats := PackedFloat32Array()
		floats.resize(data.size() / 2)
		for i in floats.size():
			floats[i] = data.decode_s16(i * 2) / 32768.0
		_samples[sound] = floats
	return _samples[sound]


func _to_stream(samples: PackedFloat32Array) -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in samples.size():
		var value := samples[i]
		var size := absf(value)
		if size > KNEE:
			value = signf(value) * (KNEE + (1.0 - KNEE) * tanh((size - KNEE) / (1.0 - KNEE)))
		data.encode_s16(i * 2, int(value * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = data
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = samples.size()
	return stream
