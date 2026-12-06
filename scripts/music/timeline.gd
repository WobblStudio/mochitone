class_name Timeline
extends Control
## The four bars: one row per track, with a playhead. Right-click a note to erase it.
## The lanes, notes, playhead and colours are the theme's Timeline type.

const RULER := 12
const GAP := 2
const NOTE_HEIGHT := 4

signal track_picked(track: int)
signal erase_requested(track: int, note: Song.Note)

var song: Song
var selected := 0:
	set(value):
		selected = value
		queue_redraw()
var playhead := -1.0: # in steps, or -1 when stopped
	set(value):
		if value != playhead:
			playhead = value
			queue_redraw()


func row_rect(track: int) -> Rect2:
	var height := floorf((size.y - RULER) / Song.TRACKS)
	return Rect2(0, RULER + track * height, size.x, height - GAP)


## Notes are placed by time across, and by pitch (or drum) up and down.
func note_rect(track: int, note: Song.Note) -> Rect2:
	var row := row_rect(track)
	var step_width := size.x / Song.STEPS
	var left := floorf(note.start * step_width)
	if track == Song.DRUMS:
		var slot := (row.size.y - 4) / 6.0
		return Rect2(left + 1, floorf(row.end.y - 2 - (note.pitch + 1) * slot),
				maxf(3, step_width - 2), clampf(floorf(slot) - 1, 3, NOTE_HEIGHT))
	var range_of_row := _pitch_range(track)
	var height := inverse_lerp(range_of_row.x, range_of_row.y, note.pitch)
	var top := floorf(lerpf(row.end.y - NOTE_HEIGHT - 1, row.position.y + 1, height))
	return Rect2(left + 1, top, maxf(3, floorf((note.start + note.length) * step_width) - left - 1), NOTE_HEIGHT)


# At least two octaves, stretched to fit whatever has been played.
func _pitch_range(track: int) -> Vector2:
	var low := -12.0
	var high := 12.0
	for note in song.tracks[track].notes:
		low = minf(low, note.pitch)
		high = maxf(high, note.pitch)
	return Vector2(low, high)


func _gui_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if not click or not click.pressed:
		return
	for track in Song.TRACKS:
		if not row_rect(track).has_point(click.position):
			continue
		if click.button_index == MOUSE_BUTTON_LEFT:
			track_picked.emit(track)
		elif click.button_index == MOUSE_BUTTON_RIGHT:
			for note in song.tracks[track].notes:
				if note_rect(track, note).grow(2).has_point(click.position):
					erase_requested.emit(track, note)
					break
		accept_event()


func _draw() -> void:
	var font := get_theme_default_font()
	var text_color := get_theme_color("font_color", &"Timeline")
	var line_color := get_theme_color("line_color", &"Timeline")
	var bar_width := size.x / Song.BARS
	for bar in Song.BARS:
		draw_string(font, Vector2(floorf(bar * bar_width) + 3, 9), "bar %d" % (bar + 1),
				HORIZONTAL_ALIGNMENT_LEFT, -1, 8, text_color)
	for track in Song.TRACKS:
		var lane := "lane_selected" if track == selected else "lane"
		draw_style_box(get_theme_stylebox(lane, &"Timeline"), row_rect(track))
	for beat in range(1, Song.BARS * 4):
		var x := floorf(beat * size.x / (Song.BARS * 4))
		var strength := 0.7 if beat % 4 == 0 else 0.25
		draw_rect(Rect2(x, RULER, 1, size.y - RULER), Color(line_color, strength))
	for track in Song.TRACKS:
		var muted := song.tracks[track].muted
		var shape := "hit" if track == Song.DRUMS else "note"
		var style := get_theme_stylebox("note_muted" if muted else shape, &"Timeline")
		for note in song.tracks[track].notes:
			draw_style_box(style, note_rect(track, note))
	if playhead >= 0.0:
		var middle := playhead / Song.STEPS * size.x
		var line: StyleBoxTexture = get_theme_stylebox("playhead", &"Timeline")
		var width := line.texture.get_width()
		draw_style_box(line, Rect2(floorf(middle - width / 2.0), RULER, width, size.y - RULER))
		var arrow := get_theme_icon("playhead", &"Timeline")
		draw_texture(arrow, Vector2(floorf(middle - arrow.get_width() / 2.0), -arrow.get_height()))
