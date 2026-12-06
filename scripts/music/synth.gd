class_name Synth
extends RefCounted
## Renders the Music instruments and drums from scratch, as 16 bit audio.
## The retro engine in SFX is good for effects but thin for music.

const RATE := 44100


static func kick() -> AudioStreamWAV:
	var out := _silence(0.4)
	var phase := 0.0
	for i in out.size():
		var t := float(i) / RATE
		# The pitch drops fast, which is what makes it thump.
		phase += TAU * (46.0 + 120.0 * exp(-t * 32.0)) / RATE
		var click := randf_range(-1.0, 1.0) * exp(-t * 700.0) * 0.35
		out[i] = tanh((sin(phase) * exp(-t * 8.5) + click) * 1.7)
	return _finish(out, 0.95)


static func snare() -> AudioStreamWAV:
	var out := _silence(0.28)
	var noise := _band(_noise(out.size()), 1400.0, 9000.0)
	for i in out.size():
		var t := float(i) / RATE
		var body := sin(TAU * 188.0 * t) * exp(-t * 24.0) * 0.7 \
				+ sin(TAU * 334.0 * t) * exp(-t * 32.0) * 0.35
		out[i] = body + noise[i] * exp(-t * 17.0)
	return _finish(out, 0.75)


static func hat() -> AudioStreamWAV:
	var out := _silence(0.1)
	var noise := _highpass(_highpass(_noise(out.size()), 7500.0), 7500.0)
	for i in out.size():
		out[i] = noise[i] * exp(-float(i) / RATE * 52.0)
	return _finish(out, 0.4)


static func clap() -> AudioStreamWAV:
	var out := _silence(0.3)
	var noise := _band(_noise(out.size()), 900.0, 3800.0)
	for i in out.size():
		var t := float(i) / RATE
		# Three quick slaps, as of many hands, then a short room tail.
		var level := 0.0
		for start: float in [0.0, 0.011, 0.023]:
			if t >= start:
				level = maxf(level, exp(-(t - start) * 190.0))
		if t >= 0.033:
			level = maxf(level, exp(-(t - 0.033) * 19.0) * 0.8)
		out[i] = noise[i] * level
	return _finish(out, 0.65)


static func tom() -> AudioStreamWAV:
	var out := _silence(0.42)
	var phase := 0.0
	for i in out.size():
		var t := float(i) / RATE
		phase += TAU * (92.0 + 75.0 * exp(-t * 17.0)) / RATE
		var click := randf_range(-1.0, 1.0) * exp(-t * 500.0) * 0.2
		out[i] = sin(phase) * exp(-t * 9.0) + click
	return _finish(out, 0.8)


static func crash() -> AudioStreamWAV:
	var out := _silence(1.5)
	var ring := _silence(1.5)
	# Squares at unrelated pitches give the metallic edge of a cymbal.
	for hertz: float in [2053.0, 3042.0, 3696.0, 5229.0, 5404.0, 8004.0]:
		for i in ring.size():
			ring[i] += 0.18 if fmod(i * hertz / RATE, 1.0) < 0.5 else -0.18
	var noise := _noise(out.size())
	for i in out.size():
		out[i] = noise[i] + ring[i] * 0.6
	out = _highpass(out, 4200.0)
	for i in out.size():
		var t := float(i) / RATE
		out[i] *= exp(-t * 3.0) * minf(1.0, t * 800.0)
	return _finish(out, 0.5)


## A struck string at middle C: bright at first, mellowing as it rings.
static func piano() -> AudioStreamWAV:
	var out := _silence(2.4)
	var loudness := [1.0, 0.55, 0.32, 0.2, 0.13, 0.08, 0.05, 0.03]
	for index in loudness.size():
		var n := index + 1
		# Real strings are stiff, so higher partials run slightly sharp.
		var hertz := 261.63 * n * sqrt(1.0 + 0.0004 * n * n)
		var fade := 1.5 + 0.9 * index
		# Two strings very slightly apart give the lowest partials their shimmer.
		var strings: Array = [1.0, 1.0014] if n <= 2 else [1.0]
		for detune: float in strings:
			var step := TAU * hertz * detune / RATE
			var level: float = loudness[index] / strings.size()
			for i in out.size():
				out[i] += sin(step * i) * level * exp(-fade * i / RATE)
	for i in out.size():
		var t := float(i) / RATE
		var hammer := randf_range(-1.0, 1.0) * exp(-t * 350.0) * 0.12
		out[i] = (out[i] + hammer) * minf(1.0, t / 0.003)
	return _finish(out, 0.75)


static func bass() -> AudioStreamWAV:
	var out := _silence(2.2)
	var step := TAU * 65.41 / RATE
	for i in out.size():
		var t := float(i) / RATE
		var bright := exp(-t * 6.0) # the pluck at the start of the note
		var wave := sin(step * i) + sin(step * 2 * i) * (0.3 + 0.3 * bright) \
				+ sin(step * 3 * i) * (0.1 + 0.25 * bright)
		out[i] = tanh(wave * 1.3) * exp(-t * 1.1) * minf(1.0, t / 0.005)
	return _finish(out, 0.8)


## Two detuned saws with the edge taken off, for held chords and leads.
static func synth() -> AudioStreamWAV:
	var out := _silence(2.6)
	var phase_a := 0.0
	var phase_b := 0.0
	for i in out.size():
		var t := float(i) / RATE
		var wobble := 1.0 + 0.003 * sin(TAU * 5.0 * t) * minf(1.0, t * 2.0)
		phase_a = fmod(phase_a + 261.63 * 0.996 * wobble / RATE, 1.0)
		phase_b = fmod(phase_b + 261.63 * 1.004 * wobble / RATE, 1.0)
		out[i] = phase_a + phase_b - 1.0
	out = _lowpass(_lowpass(out, 2600.0), 2600.0)
	for i in out.size():
		var t := float(i) / RATE
		out[i] *= minf(1.0, t / 0.025) * minf(1.0, (2.6 - t) / 0.25)
	return _finish(out, 0.55)


static func _silence(seconds: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(int(seconds * RATE))
	return out


static func _noise(count: int) -> PackedFloat32Array:
	var random := RandomNumberGenerator.new()
	random.seed = count # the same drum every time
	var out := PackedFloat32Array()
	out.resize(count)
	for i in count:
		out[i] = random.randf_range(-1.0, 1.0)
	return out


static func _lowpass(input: PackedFloat32Array, hertz: float) -> PackedFloat32Array:
	var amount := 1.0 - exp(-TAU * hertz / RATE)
	var held := 0.0
	var out := PackedFloat32Array()
	out.resize(input.size())
	for i in input.size():
		held += amount * (input[i] - held)
		out[i] = held
	return out


static func _highpass(input: PackedFloat32Array, hertz: float) -> PackedFloat32Array:
	var low := _lowpass(input, hertz)
	for i in input.size():
		low[i] = input[i] - low[i]
	return low


static func _band(input: PackedFloat32Array, low: float, high: float) -> PackedFloat32Array:
	return _lowpass(_highpass(input, low), high)


# Sets the loudest point to `peak`, softens the very end and packs the audio.
static func _finish(samples: PackedFloat32Array, peak: float) -> AudioStreamWAV:
	var loudest := 0.001
	for value in samples:
		loudest = maxf(loudest, absf(value))
	var tail := mini(441, samples.size())
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in samples.size():
		var value := samples[i] / loudest * peak
		value *= minf(1.0, float(samples.size() - i) / tail)
		data.encode_s16(i * 2, int(value * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = data
	return stream
