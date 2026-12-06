class_name Session
extends RefCounted
## Saves the kept sounds and the song to one JSON file, and reads them back.

const SFXRConfig = preload("res://addons/gdfxr/SFXRConfig.gd")
const VERSION := 2
const DEFAULT_PATH := "user://session.json"


static func save(path: String, kept: KeptSounds, song: Song) -> Error:
	var slots := []
	for slot in KeptSounds.SLOTS:
		slots.append(_pack_sound(kept.at(slot)))
	var tracks := []
	for index in Song.TRACKS:
		var track := song.tracks[index]
		var notes := []
		for note in track.notes:
			notes.append([note.start, note.length, note.pitch])
		tracks.append({
			"title": track.title, "volume": track.volume, "muted": track.muted,
			"notes": notes, "sound": null if _is_builtin(index, track.title) else _pack_sound(track.sound),
		})
	var data := {"version": VERSION, "kept": slots, "bpm": song.bpm, "tracks": tracks}

	# Written beside the old file first, so a crash cannot leave half a session.
	var file := FileAccess.open(path + ".new", FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(JSON.stringify(data))
	file.close()
	return DirAccess.rename_absolute(path + ".new", path)


## Fills `kept` and returns the saved song, or null if there is nothing usable.
## The song's drum kit and any missing instruments are filled in by Music.
static func load_into(path: String, kept: KeptSounds) -> Song:
	if not FileAccess.file_exists(path):
		return null
	var json := JSON.new()
	var readable := json.parse(FileAccess.get_file_as_string(path)) == OK
	var data: Variant = json.data
	if not readable or not data is Dictionary or not _is_number(data.get("version")) \
			or int(data["version"]) != VERSION:
		# Keep the unreadable file for a look, as the next save replaces it.
		DirAccess.copy_absolute(path, path + ".bak")
		return null

	var slots: Variant = data.get("kept")
	if not slots is Array:
		slots = []
	for slot in mini(slots.size(), KeptSounds.SLOTS):
		var sound := _unpack_sound(slots[slot])
		if sound:
			kept.put(slot, sound)

	var song := Song.new()
	if _is_number(data.get("bpm")):
		song.bpm = clampi(int(data["bpm"]), Song.MIN_BPM, Song.MAX_BPM)
	var tracks: Variant = data.get("tracks")
	if tracks is Array:
		_read_tracks(song, tracks)
	return song


static func _read_tracks(song: Song, tracks: Array) -> void:
	for index in mini(tracks.size(), Song.TRACKS):
		if not tracks[index] is Dictionary:
			continue
		var saved: Dictionary = tracks[index]
		var track := song.tracks[index]
		track.title = str(saved.get("title", ""))
		if _is_number(saved.get("volume")):
			track.volume = clampf(float(saved["volume"]), 0.0, 1.0)
		track.muted = saved.get("muted", false) == true
		# A built-in instrument is known by its name, so it always gets the current sound.
		if _is_builtin(index, track.title):
			track.sound = Instruments.make(track.title)
		else:
			track.sound = _unpack_sound(saved.get("sound"))
		var drums := index == Song.DRUMS
		var notes: Variant = saved.get("notes")
		if not notes is Array:
			continue
		for note: Variant in notes:
			if note is Array and note.size() == 3 \
					and _is_number(note[0]) and _is_number(note[1]) and _is_number(note[2]):
				var pitch := clampi(int(note[2]), 0 if drums else Song.LOWEST,
						5 if drums else Song.HIGHEST)
				song.add(index, int(note[0]), int(note[1]), pitch)


static func _is_number(value: Variant) -> bool:
	return (value is float or value is int) and not (value is float and is_nan(value))


## The melodic tracks hold a built-in instrument, saved by name only.
static func _is_builtin(index: int, title: String) -> bool:
	return index != Song.DRUMS and Instruments.MELODIC.has(title)


static func _pack_sound(sound: Sound) -> Variant:
	if sound == null:
		return null
	var settings := {}
	for property in Params.PROPERTIES:
		settings[property] = sound.config.get(property)
	return {"kind": sound.kind, "settings": settings}


static func _unpack_sound(data: Variant) -> Sound:
	if not data is Dictionary or not data.get("settings") is Dictionary:
		return null
	var kind := str(data.get("kind", "mochi"))
	if not kind in Sound.KINDS:
		kind = "mochi"
	var config := SFXRConfig.new()
	var settings: Dictionary = data["settings"]
	for property in Params.PROPERTIES:
		var value: Variant = settings.get(property)
		if value is float or value is int:
			config.set(property, int(value) if property == "wave_type" else float(value))
	Params.clamp_config(config)
	return Sound.render(config, kind)
