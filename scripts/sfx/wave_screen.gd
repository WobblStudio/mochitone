extends Control
## Draws the current sound as columns, with a playhead. The pictures and the text colour are the
## theme's WaveScreen type; the frame behind is the panel around this control.

const GAP := 2 # pixels between bars
const TEXT_ROW := 11 # height of a line of text above or below the waveform
const GAIN := 2.0 # the default volume peaks near half, so draw it taller

var player: AudioStreamPlayer
var title := "" # name and length of the current sound

var _stream: AudioStreamWAV
var _peaks := PackedFloat32Array()
var _was_playing := false
var _started_at := -1 # msec, for a browser: its audio cannot say where it is


## Call when the player starts the sound.
func started() -> void:
	_started_at = Time.get_ticks_msec()


func _is_playing() -> bool:
	if not WebFiles.is_web():
		return player.playing
	return _started_at >= 0 and _seconds_played() < player.stream.get_length()


# A browser does not report the place of a sound played from samples, so it is timed here.
func _seconds_played() -> float:
	if not WebFiles.is_web():
		return player.get_playback_position()
	return (Time.get_ticks_msec() - _started_at) / 1000.0


func _process(_delta: float) -> void:
	if player == null:
		return
	var playing := player.stream != null and _is_playing()
	if player.stream != _stream or playing or _was_playing:
		_was_playing = playing
		queue_redraw()


func _draw() -> void:
	if player == null or player.stream == null:
		_draw_empty()
		return

	var bar: StyleBoxTexture = get_theme_stylebox("bar", &"WaveScreen")
	var bar_width := bar.texture.get_width()
	var columns := int(size.x) / (bar_width + GAP)
	if player.stream != _stream or _peaks.size() != columns:
		_stream = player.stream
		_peaks = _measure(_stream, columns)

	var played := -1.0
	if _is_playing() and _stream.get_length() > 0.0:
		played = _seconds_played() / _stream.get_length()

	_draw_line_of_text(title, 9, HORIZONTAL_ALIGNMENT_LEFT)
	var middle := floorf((TEXT_ROW + size.y) / 2.0)
	var tallest := floorf((size.y - TEXT_ROW) / 2.0) - 1.0
	# Even a silent bar is tall enough to show both ends of the image uncut.
	var shortest := ceilf(bar.get_minimum_size().y / 2.0)
	for i in _peaks.size():
		var half := maxf(shortest, floorf(minf(_peaks[i] * GAIN, 1.0) * tallest))
		draw_style_box(bar, Rect2(i * (bar_width + GAP), middle - half, bar_width, half * 2.0))
	if played >= 0.0:
		var at := played * size.x
		var line: StyleBoxTexture = get_theme_stylebox("playhead", &"WaveScreen")
		var width := line.texture.get_width()
		draw_style_box(line, Rect2(floorf(at - width / 2.0), TEXT_ROW, width, size.y - TEXT_ROW))
		var arrow := get_theme_icon("playhead", &"WaveScreen")
		draw_texture(arrow, Vector2(floorf(at - arrow.get_width() / 2.0), -arrow.get_height()))


func _draw_line_of_text(text: String, baseline: float, alignment: HorizontalAlignment) -> void:
	draw_string(get_theme_default_font(), Vector2(4, baseline), text,
			alignment, size.x - 8, 8, get_theme_color("font_color", &"WaveScreen"))


func _draw_empty() -> void:
	var face := get_theme_icon("face", &"WaveScreen")
	var big := face.get_size() * 2.0
	var corner := ((Vector2(size.x, size.y - TEXT_ROW) - big) / 2.0).floor()
	draw_texture_rect(face, Rect2(corner, big), false)
	var text := "PICK A SOUND" if Platform.mobile else "PICK A SOUND, OR PRESS 1-8"
	_draw_line_of_text(text, size.y - 4, HORIZONTAL_ALIGNMENT_CENTER)


# Loudest point in each slice of the sound, from 0.0 to 1.0.
func _measure(stream: AudioStreamWAV, columns: int) -> PackedFloat32Array:
	var data := stream.data
	var count := data.size() / 2
	var peaks := PackedFloat32Array()
	peaks.resize(columns)
	for i in count:
		var value := data.decode_s16(i * 2) / 32768.0
		var column := i * columns / count
		peaks[column] = maxf(peaks[column], absf(value))
	return peaks
