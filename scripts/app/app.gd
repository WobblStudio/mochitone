extends Control
## Holds the screens and what they share, and saves it. Only the visible screen runs.

# The smallest canvas the tall layout fits in. The wide one needs Responsive.WIDE.
const TALL := Vector2i(480, 450)

var kept := KeptSounds.new()
var screens := {} # tool name -> Control
var _tool := "SFX"

@onready var _save_timer: Timer = $SaveTimer


# Runs before the screens are ready, so they start with the saved sounds and song.
func _enter_tree() -> void:
	var song := Session.load_into(Session.DEFAULT_PATH, kept)
	$Sfx.kept = kept
	$Music.kept = kept
	if song:
		$Music.song = song


func _ready() -> void:
	screens = {"SFX": $Sfx, "Music": $Music}
	for screen: Control in screens.values():
		screen.header.tool_picked.connect(show_tool)
		screen.header.credits_picked.connect(show_credits)
	# Saved at once, as a browser tab can be closed right after keeping a sound.
	kept.changed.connect(save)
	show_tool("SFX")
	get_window().min_size = Vector2i(TALL.x, Responsive.WIDE.y)
	# The window's own signal, as the viewport's size stays put under viewport stretch.
	get_window().size_changed.connect(_fit_scale)
	_fit_scale()


# Pixels are only ever enlarged by a whole number, so they all stay the same size.
# The layout takes up the rest of the window, which leaves no black bars.
func _fit_scale() -> void:
	var window := get_window()
	var size := Vector2(window.size)
	# A minimized window can report no size at all. Keep the last scale until it is back.
	if size.x <= 0.0 or size.y <= 0.0:
		return
	var tall := size / Vector2(TALL)
	var wide := size / Vector2(Responsive.WIDE)
	var times := maxf(minf(tall.x, tall.y), minf(wide.x, wide.y))
	# Uneven pixels are better than a cut off screen, in a small browser frame say.
	var small := times < 1.0
	window.content_scale_stretch = Window.CONTENT_SCALE_STRETCH_FRACTIONAL if small \
			else Window.CONTENT_SCALE_STRETCH_INTEGER
	window.content_scale_size = Vector2i((size / (times if small else floorf(times))).floor())


# Covers closing the window before the delay is up.
func _exit_tree() -> void:
	if not _save_timer.is_stopped():
		save()


# Phones and browser tabs can be closed from the background without any warning,
# so a pending save is written as soon as the app is left.
func _notification(what: int) -> void:
	# Android can open its keyboard on the way back from a file dialog, though
	# nothing here is typed into.
	if what == NOTIFICATION_APPLICATION_FOCUS_IN \
			and DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD):
		DisplayServer.virtual_keyboard_hide()
	if what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT,
			NOTIFICATION_WM_WINDOW_FOCUS_OUT]:
		if is_node_ready() and not _save_timer.is_stopped():
			save()


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key.pressed and not key.echo and key.physical_keycode == KEY_F11:
		toggle_fullscreen()


func toggle_fullscreen() -> void:
	var full := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full
			else DisplayServer.WINDOW_MODE_FULLSCREEN)


func save() -> void:
	_save_timer.stop()
	var error := Session.save(Session.DEFAULT_PATH, kept, screens["Music"].song)
	if error != OK:
		push_warning("Could not save the session: %s" % error_string(error))


func show_tool(tool_name: String) -> void:
	if not screens.has(tool_name):
		return
	_tool = tool_name
	for other: String in screens:
		var screen: Control = screens[other]
		var active := other == tool_name
		# Stopped while still enabled, so the fades of released notes can finish.
		if not active:
			screen.stop()
		screen.visible = active
		# A disabled screen takes no key presses, so shortcuts never cross over.
		screen.process_mode = Node.PROCESS_MODE_INHERIT if active else Node.PROCESS_MODE_DISABLED


func show_credits() -> void:
	# A hidden, disabled screen is silent and takes no shortcuts.
	for screen: Control in screens.values():
		screen.stop()
		screen.hide()
		screen.process_mode = Node.PROCESS_MODE_DISABLED
	$Credits.show()


func hide_credits() -> void:
	$Credits.hide()
	show_tool(_tool)
