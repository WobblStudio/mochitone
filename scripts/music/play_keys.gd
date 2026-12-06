class_name PlayKeys
extends Control
## The playable surface: piano keys, or drum pads when the drum track is picked.
## The key pictures and text colours are the theme's PianoKeys type.

# [semitone, computer key, label]
const WHITE := [
	[0, KEY_A, "A"], [2, KEY_S, "S"], [4, KEY_D, "D"], [5, KEY_F, "F"], [7, KEY_G, "G"],
	[9, KEY_H, "H"], [11, KEY_J, "J"], [12, KEY_K, "K"], [14, KEY_L, "L"],
	[16, KEY_SEMICOLON, ";"],
]
# [semitone, computer key, label, white key it follows]
const BLACK := [
	[1, KEY_W, "W", 0], [3, KEY_E, "E", 1], [6, KEY_T, "T", 3], [8, KEY_Y, "Y", 4],
	[10, KEY_U, "U", 5], [13, KEY_O, "O", 7], [15, KEY_P, "P", 8],
]
const PAD_KEYS := [[KEY_A, "A"], [KEY_S, "S"], [KEY_D, "D"], [KEY_F, "F"], [KEY_G, "G"], [KEY_H, "H"]]
const MOUSE_ID := -1
const FIRST_TOUCH_ID := -2 # fingers count down from here

signal note_down(id: int, value: int) # value is a semitone or a drum number
signal note_up(id: int)

var drums := false:
	set(new_value):
		drums = new_value
		_lit.clear()
		queue_redraw()

var _lit := {} # id -> value
var _mouse_held := false
var _fingers := {} # touch index -> true while it holds a key


func _init() -> void:
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


## The semitone or drum number a computer key plays, or -1 if it plays nothing.
func value_for_key(code: Key) -> int:
	if drums:
		for pad in PAD_KEYS.size():
			if PAD_KEYS[pad][0] == code:
				return pad
		return -1
	for key: Array in WHITE + BLACK:
		if key[1] == code:
			return key[0]
	return -1


func light(id: int, value: int) -> void:
	_lit[id] = value
	queue_redraw()


func unlight(id: int) -> void:
	_lit.erase(id)
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	var touch := event as InputEventScreenTouch
	if touch:
		_on_touch(touch)
		return
	var click := event as InputEventMouseButton
	# A touch also arrives as a mouse click, which would play its note twice.
	if not click or click.button_index != MOUSE_BUTTON_LEFT \
			or click.device == InputEvent.DEVICE_ID_EMULATION:
		return
	if click.pressed:
		var value := value_at(click.position)
		if value != -1:
			_mouse_held = true
			note_down.emit(MOUSE_ID, value)
	elif _mouse_held:
		_mouse_held = false
		note_up.emit(MOUSE_ID)
	accept_event()


# Each finger holds its own key, so chords can be played.
func _on_touch(touch: InputEventScreenTouch) -> void:
	var id := FIRST_TOUCH_ID - touch.index
	if touch.pressed:
		var value := value_at(touch.position)
		if value != -1:
			_fingers[touch.index] = true
			note_down.emit(id, value)
	elif _fingers.erase(touch.index):
		note_up.emit(id)
	accept_event()


func value_at(point: Vector2) -> int:
	if drums:
		for pad in PAD_KEYS.size():
			if _pad_rect(pad).has_point(point):
				return pad
		return -1
	# Black keys lie on top, so they are checked first.
	for key: Array in BLACK:
		if _black_rect(key[3]).has_point(point):
			return key[0]
	for index in WHITE.size():
		if _white_rect(index).has_point(point):
			return WHITE[index][0]
	return -1


func _white_rect(index: int) -> Rect2:
	var width := size.x / WHITE.size()
	var left := floorf(index * width)
	return Rect2(left, 0, floorf((index + 1) * width) - left, size.y)


func _black_rect(after: int) -> Rect2:
	var width := floorf(size.x / WHITE.size() * 0.58)
	var edge := _white_rect(after).end.x
	return Rect2(edge - floorf(width / 2.0), 0, width, floorf(size.y * 0.6))


func _pad_rect(pad: int) -> Rect2:
	var width := size.x / PAD_KEYS.size()
	return Rect2(floorf(pad * width) + 2, 2, floorf(width) - 4, size.y - 4)


func _draw() -> void:
	var font := get_theme_default_font()
	var ink := get_theme_color("font_color", &"PianoKeys")
	var lit: Array = _lit.values()
	var letters := not Platform.mobile # the computer keys that play them
	if drums:
		for pad in PAD_KEYS.size():
			var rect := _pad_rect(pad)
			_key(rect, "white", pad in lit)
			_label(font, rect, rect.get_center().y, Instruments.DRUMS[pad], ink)
			if letters:
				_label(font, rect, rect.end.y - 7, PAD_KEYS[pad][1], ink)
		return
	for index in WHITE.size():
		var rect := _white_rect(index)
		_key(rect, "white", WHITE[index][0] in lit)
		if letters:
			_label(font, rect, size.y - 7, WHITE[index][2], ink)
	var black_ink := get_theme_color("black_font_color", &"PianoKeys")
	for key: Array in BLACK:
		var rect := _black_rect(key[3])
		var pressed: bool = key[0] in lit
		_key(rect, "black", pressed)
		if letters:
			_label(font, rect, rect.end.y - 7, key[2], ink if pressed else black_ink)


func _key(rect: Rect2, kind: String, pressed: bool) -> void:
	var style := kind + "_down" if pressed else kind
	draw_style_box(get_theme_stylebox(style, &"PianoKeys"), rect)


func _label(font: Font, rect: Rect2, baseline: float, text: String, color: Color) -> void:
	draw_string(font, Vector2(rect.position.x, baseline), text,
			HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 8, color)
