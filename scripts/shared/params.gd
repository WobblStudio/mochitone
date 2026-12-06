class_name Params
extends RefCounted
## Facts about the sound settings that more than one script needs.

# These run from -1 to 1. Everything else runs from 0 to 1.
const BIPOLAR := [
	"p_freq_ramp", "p_freq_dramp", "p_arp_mod", "p_duty_ramp",
	"p_pha_offset", "p_pha_ramp", "p_lpf_ramp", "p_hpf_ramp",
]

# Every setting of a sound, as saved in the session file.
const PROPERTIES: Array[String] = [
	"wave_type", "sound_vol", "p_env_attack", "p_env_sustain", "p_env_punch", "p_env_decay",
	"p_base_freq", "p_freq_limit", "p_freq_ramp", "p_freq_dramp", "p_vib_strength",
	"p_vib_speed", "p_duty", "p_duty_ramp", "p_arp_mod", "p_arp_speed", "p_repeat_speed",
	"p_lpf_freq", "p_lpf_ramp", "p_lpf_resonance", "p_hpf_freq", "p_hpf_ramp",
	"p_pha_offset", "p_pha_ramp",
]


## Brings every setting of a config into its range. Files and saves are not trusted.
static func clamp_config(config: Object) -> void:
	config.wave_type = clampi(int(config.wave_type), 0, 3)
	for property in PROPERTIES:
		if property == "wave_type":
			continue
		var value: float = config.get(property)
		var low := -1.0 if property in BIPOLAR else 0.0
		config.set(property, low if is_nan(value) else clampf(value, low, 1.0))
