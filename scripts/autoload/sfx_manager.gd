extends Node

const SAMPLE_RATE := 22050
const POOL_SIZE := 8

var _streams: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _next_idx: int = 0

func _ready() -> void:
	for i in POOL_SIZE:
		var p := AudioStreamPlayer.new()
		p.bus = "Master"
		p.volume_db = -8.0
		add_child(p)
		_players.append(p)
	_build_all_sounds()

func play(sound_name: String, pitch_jitter: float = 0.06) -> void:
	if not _streams.has(sound_name):
		return
	var player := _players[_next_idx]
	_next_idx = (_next_idx + 1) % POOL_SIZE
	player.stream = _streams[sound_name]
	player.pitch_scale = randf_range(1.0 - pitch_jitter, 1.0 + pitch_jitter)
	player.play()

func _build_all_sounds() -> void:
	_streams["slash"] = _synth_sweep(0.11, 560.0, 170.0, 0.45, true)
	_streams["slash_heavy"] = _synth_sweep(0.17, 420.0, 110.0, 0.65, true)
	_streams["hit"] = _synth_hit(0.09, 210.0, 75.0, 0.65)
	_streams["crit"] = _synth_chord_hit(0.18, [520.0, 780.0, 1040.0], 0.7)
	_streams["skill_q"] = _synth_sweep(0.16, 760.0, 260.0, 0.55, true)
	_streams["skill_w"] = _synth_sweep(0.22, 240.0, 680.0, 0.60, true)
	_streams["skill_e"] = _synth_sweep(0.26, 480.0, 820.0, 0.55, true)
	_streams["skill_r"] = _synth_boom(0.45, 190.0, 48.0, 0.85)
	_streams["dodge"] = _synth_sweep(0.12, 820.0, 320.0, 0.35, true)
	_streams["player_hurt"] = _synth_hit(0.14, 150.0, 55.0, 0.70)
	_streams["loot"] = _synth_arpeggio([660.0, 880.0, 1175.0], 0.065, 0.50)
	_streams["levelup"] = _synth_arpeggio([523.25, 659.25, 783.99, 1046.5], 0.09, 0.60)
	_streams["potion"] = _synth_arpeggio([440.0, 660.0], 0.07, 0.45)
	_streams["equip"] = _synth_arpeggio([392.0, 587.3], 0.055, 0.45)
	_streams["click"] = _synth_tone(0.045, 720.0, 0.30)

func _make_wav(samples: PackedFloat32Array) -> AudioStreamWAV:
	var pcm := PackedByteArray()
	pcm.resize(samples.size() * 2)
	for i in samples.size():
		var v := int(clampf(samples[i], -1.0, 1.0) * 32767.0)
		pcm.encode_s16(i * 2, v)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = pcm
	return wav

func _synth_tone(dur: float, freq: float, amp: float) -> AudioStreamWAV:
	var n := int(dur * SAMPLE_RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	for i in n:
		var t := float(i) / SAMPLE_RATE
		var env := pow(1.0 - float(i) / n, 2.0)
		s[i] = sin(TAU * freq * t) * env * amp
	return _make_wav(s)

func _synth_sweep(dur: float, f0: float, f1: float, amp: float, add_noise: bool) -> AudioStreamWAV:
	var n := int(dur * SAMPLE_RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var phase := 0.0
	for i in n:
		var u := float(i) / n
		var f := lerpf(f0, f1, u)
		phase += TAU * f / SAMPLE_RATE
		var env := sin(PI * clampf(u * 4.0, 0.0, 1.0)) * (1.0 - u)
		var val := sin(phase) * 0.55
		if add_noise:
			val += (randf() * 2.0 - 1.0) * 0.45
		s[i] = val * env * amp
	return _make_wav(s)

func _synth_hit(dur: float, f0: float, f1: float, amp: float) -> AudioStreamWAV:
	var n := int(dur * SAMPLE_RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var phase := 0.0
	for i in n:
		var u := float(i) / n
		var f := lerpf(f0, f1, sqrt(u))
		phase += TAU * f / SAMPLE_RATE
		var env := pow(1.0 - u, 2.2)
		var noise := (randf() * 2.0 - 1.0) * exp(-u * 12.0) * 0.5
		s[i] = (sin(phase) * 0.8 + noise) * env * amp
	return _make_wav(s)

func _synth_chord_hit(dur: float, freqs: Array, amp: float) -> AudioStreamWAV:
	var n := int(dur * SAMPLE_RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	for i in n:
		var u := float(i) / n
		var t := float(i) / SAMPLE_RATE
		var env := pow(1.0 - u, 1.8)
		var sum := 0.0
		for f in freqs:
			sum += sin(TAU * float(f) * t)
		sum /= maxf(1.0, float(freqs.size()))
		var snap := (randf() * 2.0 - 1.0) * exp(-u * 18.0) * 0.4
		s[i] = (sum + snap) * env * amp
	return _make_wav(s)

func _synth_boom(dur: float, f0: float, f1: float, amp: float) -> AudioStreamWAV:
	var n := int(dur * SAMPLE_RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var phase := 0.0
	for i in n:
		var u := float(i) / n
		var f := lerpf(f0, f1, pow(u, 0.6))
		phase += TAU * f / SAMPLE_RATE
		var env := pow(1.0 - u, 1.4)
		var rumble := (randf() * 2.0 - 1.0) * (1.0 - u) * 0.45
		s[i] = clampf((sin(phase) * 0.75 + rumble) * env * amp, -1.0, 1.0)
	return _make_wav(s)

func _synth_arpeggio(freqs: Array, step_dur: float, amp: float) -> AudioStreamWAV:
	var step_n := int(step_dur * SAMPLE_RATE)
	var total := step_n * freqs.size()
	var s := PackedFloat32Array()
	s.resize(total)
	for k in freqs.size():
		var f := float(freqs[k])
		for i in step_n:
			var idx := k * step_n + i
			var u := float(i) / step_n
			var t := float(i) / SAMPLE_RATE
			var env := sin(minf(1.0, u * 6.0) * PI * 0.5) * pow(1.0 - u, 1.3)
			s[idx] = (sin(TAU * f * t) + 0.3 * sin(TAU * f * 2.0 * t)) * env * amp
	return _make_wav(s)
