extends Control
## The Music screen: play the instruments and record them onto a four bar loop.

const NAMES := ["Piano", "Bass", "Synth", "Drums"]
const KEPT_ID := 100 # menu ids from here on are kept sounds

## The song changed in a way worth saving.
signal edited

# Replaced by the app, so that SFX sounds can be used as instruments.
var kept := KeptSounds.new()
var song := Song.new()
var recorder := Recorder.new()
var selected := 0
var playing := false
var recording := false
# Phones have no keyboard to explain.
var _hint := "" if Platform.mobile else "space: play   R: record   Ctrl+Z: undo"

var track_buttons: Array[Button] = []
var mute_buttons: Array[Button] = []

var _waiting_to_play := false
var _export_path := ""
var _last_position := 0.0
var _loop_offset := 0.0 # seconds into the loop where it was started (a browser times it)
var _loop_started_at := 0 # msec
var _remix_at_wrap := false

@onready var header: HBoxContainer = %Header
@onready var shelf: GridContainer = %Kept/Shelf
@onready var undo_button: Button = %Header.undo_button
@onready var player: AudioStreamPlayer = %Player
@onready var renderer: LoopRenderer = %Renderer
@onready var voices: Voices = %Voices
@onready var timeline: Timeline = %Timeline
@onready var keys: PlayKeys = %Keys
@onready var record_button: Button = %Rec
@onready var play_button: Button = %Play
@onready var status: PanelContainer = %Status
@onready var _tempo: Label = %Tempo
@onready var _instrument: Label = %Instrument
@onready var _menu: PopupMenu = %Menu
@onready var _dialog: FileDialog = %Dialog


func _ready() -> void:
	_prepare_song()
	recorder.song = song
	renderer.song = song
	_setup_tracks()
	shelf.setup(kept)
	_tempo.text = "%d BPM" % song.bpm
	status.message = _hint
	select_track(0)


func _notification(what: int) -> void:
	# A key released while the window is not looking would otherwise drone on.
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		release_all()


func _process(_delta: float) -> void:
	if not playing or not player.playing:
		return
	var at := position_seconds()
	timeline.playhead = at / Song.step_seconds(song.bpm)
	# New notes join the loop as it comes round, so they are not heard twice.
	if at < _last_position and _remix_at_wrap:
		_remix_at_wrap = false
		renderer.invalidate()
	_last_position = at


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key.echo:
		return
	var id := int(key.physical_keycode)
	if not key.pressed:
		note_up(id)
		return
	if key.ctrl_pressed or key.meta_pressed:
		if key.keycode == KEY_E:
			export_loop()
		elif key.keycode == KEY_Z:
			undo_take()
		return
	var value := keys.value_for_key(key.physical_keycode)
	if value != -1:
		note_down(id, value)
	elif key.physical_keycode == KEY_SPACE:
		toggle_play()
	elif key.physical_keycode == KEY_R:
		record()


# --- playing notes

func note_down(id: int, value: int) -> void:
	var track := song.tracks[selected]
	var drums := selected == Song.DRUMS
	var pitch := value
	var sound: Sound = track.kit[value] if drums else track.sound
	voices.start(id, sound.stream, 0 if drums else pitch)
	keys.light(id, value)
	if recording:
		recorder.press(id, selected, pitch, position_seconds())


func note_up(id: int) -> void:
	if selected != Song.DRUMS:
		voices.release(id)
	keys.unlight(id)
	if recorder.release(id):
		_note_recorded()


# The new note joins the mix when the loop next comes round.
func _note_recorded() -> void:
	_remix_at_wrap = true
	timeline.queue_redraw()


func release_all() -> void:
	if recorder.finish_held():
		_note_recorded()
	voices.release_all()
	keys.drums = selected == Song.DRUMS # clears the lit keys


# --- transport

func toggle_play() -> void:
	if playing:
		stop()
	else:
		play()


func play() -> void:
	if playing:
		return
	playing = true
	_show_transport()
	var stream := renderer.current()
	if stream:
		_start(stream)
	else:
		_waiting_to_play = true
		status.message = "mixing..."


func stop() -> void:
	release_all()
	end_take()
	playing = false
	_waiting_to_play = false
	player.stop()
	timeline.playhead = -1.0
	if play_button:
		_show_transport()
		status.message = _hint


func record() -> void:
	if recording:
		end_take()
		status.message = _hint
	else:
		_begin_recording()


func position_seconds() -> float:
	if not playing or player.stream == null:
		return 0.0
	var at: float
	if WebFiles.is_web():
		# A browser cannot say where a sound played from samples is, nor how late it is heard.
		at = _loop_offset + (Time.get_ticks_msec() - _loop_started_at) / 1000.0
	else:
		at = player.get_playback_position() + AudioServer.get_time_since_last_mix() \
				- AudioServer.get_output_latency()
	return fposmod(at, player.stream.get_length())


func change_tempo(by: int) -> void:
	song.bpm = clampi(song.bpm + by, Song.MIN_BPM, Song.MAX_BPM)
	_tempo.text = "%d BPM" % song.bpm
	_song_changed()


# Where in the loop the sound was started, and when, for a browser's timer.
func _mark_loop_place(seconds: float) -> void:
	_loop_offset = seconds
	_loop_started_at = Time.get_ticks_msec()


func _begin_recording() -> void:
	recording = true
	status.message = "recording - play now"
	play()
	_show_transport()


func end_take() -> void:
	recording = false
	if record_button:
		_show_transport()
	if recorder.finish():
		timeline.queue_redraw()
		_remix_at_wrap = false
		_song_changed()


func _show_transport() -> void:
	record_button.theme_type_variation = "Selected" if recording else ""
	play_button.text = "Stop" if playing else "Play"


func _start(stream: AudioStreamWAV) -> void:
	_waiting_to_play = false
	_last_position = 0.0
	_mark_loop_place(0.0)
	player.stream = stream
	player.play()
	status.message = "recording - play now" if recording else _hint


# Swaps in a new mix without losing the place in the loop. The place is kept as a share of
# the loop, as a change of tempo changes its length.
func _on_mixed(stream: AudioStreamWAV) -> void:
	if not _export_path.is_empty():
		var path := _export_path
		_export_path = ""
		_write(stream, path)
	if _waiting_to_play:
		_start(stream)
	elif playing:
		var now := position_seconds() if WebFiles.is_web() else player.get_playback_position()
		var through := now / player.stream.get_length()
		player.stream = stream
		var from := fposmod(through, 1.0) * stream.get_length()
		_mark_loop_place(from)
		player.play(from)
		_last_position = 0.0


# --- editing

func select_track(track: int) -> void:
	release_all()
	selected = track
	timeline.selected = track
	keys.drums = track == Song.DRUMS
	for i in track_buttons.size():
		track_buttons[i].theme_type_variation = "Selected" if i == track else ""
	_show_instrument()


func toggle_mute(track: int) -> void:
	song.tracks[track].muted = not song.tracks[track].muted
	_show_mute(track)
	timeline.queue_redraw()
	_song_changed()


func set_instrument(track: int, title: String, sound: Sound) -> void:
	song.tracks[track].title = title
	song.tracks[track].sound = sound
	track_buttons[track].text = title
	_show_instrument()
	_song_changed()


func undo_take() -> void:
	end_take()
	if not recorder.undo():
		status.message = "nothing to undo"
		return
	timeline.queue_redraw()
	status.message = "take removed"
	_song_changed()


func clear_track() -> void:
	end_take()
	song.tracks[selected].notes.clear()
	timeline.queue_redraw()
	status.message = "%s cleared" % song.tracks[selected].title
	_song_changed()


func export_loop() -> void:
	release_all()
	# Notes recorded since the last mix would otherwise be missing from the file.
	if _remix_at_wrap:
		_remix_at_wrap = false
		renderer.invalidate()
	if WebFiles.is_web():
		write_loop("loop.wav")
		return
	_dialog.current_file = "loop.wav"
	_dialog.popup_centered(Vector2i(420, 230))


func write_loop(path: String) -> void:
	var stream := renderer.current()
	if stream:
		_write(stream, path)
	else:
		_export_path = path
		status.message = "mixing..."


func _write(stream: AudioStreamWAV, path: String) -> void:
	var error := Platform.save(path, "audio/wav", Platform.save_wav.bind(stream))
	var file_name := Platform.file_name_of(path)
	status.message = "exported %s" % file_name if error == OK \
			else "could not write %s: %s" % [file_name, error_string(error)]


func _song_changed() -> void:
	renderer.invalidate()
	edited.emit()


func _on_erase_requested(track: int, note: Song.Note) -> void:
	song.remove(track, note)
	timeline.queue_redraw()
	_song_changed()


func _open_sounds(track: int) -> void:
	select_track(track)
	_menu.clear()
	for i in Instruments.MELODIC.size():
		_menu.add_item(Instruments.MELODIC[i], i)
	_menu.add_separator("Kept in SFX")
	for slot in KeptSounds.SLOTS:
		if kept.at(slot):
			_menu.add_item("Kept %d: %s" % [slot + 1, kept.at(slot).kind], KEPT_ID + slot)
	var below := track_buttons[track].get_global_rect()
	_menu.popup(Rect2i(Vector2i(below.position.x, below.end.y), Vector2i.ZERO))


# A kept sound clicked under the timeline goes to the selected track.
func _on_kept_chosen(sound: Sound) -> void:
	if selected == Song.DRUMS:
		status.message = "pick Piano, Bass or Synth first"
		return
	for slot in KeptSounds.SLOTS:
		if kept.at(slot) == sound:
			_on_instrument_picked(KEPT_ID + slot)
			status.message = "kept sound on this track"


func _on_instrument_picked(id: int) -> void:
	if selected == Song.DRUMS:
		return
	if id >= KEPT_ID:
		var sound := kept.at(id - KEPT_ID)
		if sound:
			set_instrument(selected, "Kept %d" % (id - KEPT_ID + 1), sound)
	else:
		var title := Instruments.MELODIC[id]
		set_instrument(selected, title, Instruments.make(title))


# --- the starting song

func _prepare_song() -> void:
	# A saved song is put in place by the app before this runs.
	var saved := not song.tracks[0].title.is_empty()
	song.tracks[Song.DRUMS].title = NAMES[Song.DRUMS]
	song.tracks[Song.DRUMS].kit = Instruments.make_kit()
	for track in Song.DRUMS:
		if song.tracks[track].sound == null:
			song.tracks[track].title = NAMES[track]
			song.tracks[track].sound = Instruments.make(NAMES[track])
	if saved:
		return
	# A plain beat, so that Play does something the first time.
	for bar in Song.BARS:
		var first := bar * Song.STEPS_PER_BAR
		for step in [0, 8]:
			song.add(Song.DRUMS, first + step, 1, 0)
		for step in [4, 12]:
			song.add(Song.DRUMS, first + step, 1, 1)
		for step in range(0, Song.STEPS_PER_BAR, 2):
			song.add(Song.DRUMS, first + step, 1, 2)


# --- the screen

func _setup_tracks() -> void:
	var rows: Array[Node] = %TrackRows.get_children()
	for track in Song.TRACKS:
		var picker: Button = rows[track].get_node("Name")
		picker.text = song.tracks[track].title
		track_buttons.append(picker)
		mute_buttons.append(rows[track].get_node("Mute"))
		_show_mute(track)
	timeline.song = song


func _show_instrument() -> void:
	var title := song.tracks[selected].title
	if selected == Song.DRUMS:
		_instrument.text = "%s   pads A-H" % title
	else:
		_instrument.text = title


func _show_mute(track: int) -> void:
	var muted := song.tracks[track].muted
	mute_buttons[track].theme_type_variation = "" if muted else "Selected"
	mute_buttons[track].text = "-" if muted else "on"
