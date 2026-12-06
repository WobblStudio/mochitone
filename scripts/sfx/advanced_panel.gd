extends SoundPanel
## Advanced mode: every setting, split into tabs.

var tab_buttons: Array[Button] = []
var pages: Array[VBoxContainer] = []
var wave_buttons: Array[Button] = []


func _ready() -> void:
	super()
	tab_buttons.assign(%Tabs.get_children())
	for page: Node in %Pages.get_children():
		pages.append(page)
	# The wave buttons are in the order of SFXRConfig.WaveType.
	wave_buttons.assign(%Waves.find_children("*", "Button", false, false))
	show_page(0)
	show_config(null)


func show_page(index: int) -> void:
	for page in pages.size():
		pages[page].visible = page == index
		tab_buttons[page].theme_type_variation = "Selected" if page == index else ""


func show_config(config: SFXRConfig, force := false) -> void:
	super(config, force)
	for wave in wave_buttons.size():
		var selected: bool = config != null and config.wave_type == wave
		wave_buttons[wave].disabled = config == null
		wave_buttons[wave].theme_type_variation = "Selected" if selected else ""
	# Duty only changes the sound of a square wave.
	if config and config.wave_type != SFXRConfig.WaveType.SQUARE_WAVE:
		rows["p_duty"].editable = false
		rows["p_duty_ramp"].editable = false


func _on_wave_pressed(wave: int) -> void:
	if _config and _config.wave_type != wave:
		change("wave_type", wave)
		show_config(_config)
