extends Node

## Lightweight procedural sci-fi SFX + 3-Layer Adaptive Upbeat Retro Techno Soundtrack.
## Routes through dedicated Master <- SFX and Master <- MusicDuck <- Music buses with a -1 dBTP
## Master safety limiter, non-pumping Boss/Power ducking on MusicDuck, and squared perceptual
## 0..1 volume sliders. Uses AudioStreamSynchronized so Prep/Base, Combat, and Boss Overdrive
## stereo stems stay 100% sample-locked across Web PWA, Android APK, and Desktop.

const SAMPLE_RATE: int = 22050
const MUSIC_SAMPLE_RATE: int = 11025
const MUSIC_BPM: float = 133.3333333
const MUSIC_SECONDS_PER_BEAT: float = 0.45
const POOL_SIZE: int = 12
const SFX_BUS_NAME: StringName = &"SFX"
const MUSIC_DUCK_BUS_NAME: StringName = &"MusicDuck"
const MUSIC_BUS_NAME: StringName = &"Music"
const MUSIC_STEM_PATHS: Array[String] = [
	"res://assets/audio/bgm_retro_techno_base.ogg",
	"res://assets/audio/bgm_retro_techno_combat.ogg",
	"res://assets/audio/bgm_retro_techno_boss.ogg",
]

const CUE_VOICES: Dictionary = {
	"blaster": 3,
	"laser": 3,
	"mortar": 3,
	"bubble": 2,
	"railgun": 3,
	"kill": 2,
	"boss_kill": 2,
	"build": 2,
	"combine": 2,
	"power": 2,
	"ui": 2,
	"leak": 2,
}

const CUE_MIN_GAP_MSEC: Dictionary = {
	"blaster": 52,
	"laser": 58,
	"mortar": 78,
	"bubble": 95,
	"railgun": 82,
	"kill": 68,
	"boss_kill": 140,
	"build": 60,
	"combine": 90,
	"power": 90,
	"ui": 45,
	"leak": 90,
}

var muted: bool = false
var volume_linear: float = 0.85
var music_volume_linear: float = 0.45
var master_volume_db: float = 0.0
var music_intensity: int = 0 # 0 = Build/Menu, 1 = Combat, 2 = Boss/Exam

var _streams: Dictionary = {}
var _cue_players: Dictionary = {}
var _cue_voice_idx: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _last_play_msec: Dictionary = {}
var _is_headless: bool = false
var sfx_played_counts: Dictionary = {}
var sfx_played_total: int = 0

var _music_player: AudioStreamPlayer = null
var _music_sync: AudioStreamSynchronized = null
var _music_tween: Tween = null
var _music_duck_tween: Tween = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_is_headless = (DisplayServer.get_name() == "headless")
	_ensure_audio_buses()
	if GameState != null:
		volume_linear = clampf(GameState.sfx_volume, 0.0, 1.0)
		music_volume_linear = clampf(GameState.music_volume, 0.0, 1.0)
		muted = GameState.saved_sfx_muted
		if not GameState.wave_started.is_connected(_on_wave_started):
			GameState.wave_started.connect(_on_wave_started)
		if not GameState.wave_cleared.is_connected(_on_wave_cleared):
			GameState.wave_cleared.connect(_on_wave_cleared)
		if not GameState.mission_reset.is_connected(_on_mission_calm):
			GameState.mission_reset.connect(_on_mission_calm)
		if not GameState.mission_ended.is_connected(_on_mission_ended):
			GameState.mission_ended.connect(_on_mission_ended)
	_apply_bus_gains()
	if _is_headless:
		return
	_build_all_clips()
	# Dedicated single-voice AudioStreamPlayer pool per cue (permanently bound .stream,
	# max_polyphony = 1, explicit PLAYBACK_TYPE_STREAM) so WebGL/Android/Desktop NEVER hit
	# Godot 4's Web Sample-bus silence bug, never steal gun voices, and never swap streams mid-flight!
	for cue_name in _streams.keys():
		var voices: Array[AudioStreamPlayer] = []
		var v_count: int = int(CUE_VOICES.get(cue_name, 2))
		for vi in range(v_count):
			var p := AudioStreamPlayer.new()
			p.name = "Sfx_%s_%d" % [str(cue_name), vi]
			p.bus = SFX_BUS_NAME
			p.stream = _streams[cue_name]
			p.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
			p.max_polyphony = 1
			p.volume_db = master_volume_db
			add_child(p)
			voices.append(p)
			_players.append(p)
		_cue_players[cue_name] = voices
		_cue_voice_idx[cue_name] = 0
	call_deferred("_build_adaptive_music")


func _input(event: InputEvent) -> void:
	if _is_headless:
		return
	if (event is InputEventScreenTouch and event.pressed) or (event is InputEventMouseButton and event.pressed):
		_ensure_music_playing()


func reset_sfx_counters() -> void:
	sfx_played_counts.clear()
	sfx_played_total = 0


func get_total_sfx_played() -> int:
	return sfx_played_total


func get_cue_play_count(sfx_name: String) -> int:
	return int(sfx_played_counts.get(sfx_name, 0))


func _exit_tree() -> void:
	if _music_tween != null and _music_tween.is_valid():
		_music_tween.kill()
	if _music_duck_tween != null and _music_duck_tween.is_valid():
		_music_duck_tween.kill()
	if _music_player != null:
		_music_player.stop()
		_music_player.stream = null
	_music_sync = null
	if GameState != null:
		if GameState.wave_started.is_connected(_on_wave_started):
			GameState.wave_started.disconnect(_on_wave_started)
		if GameState.wave_cleared.is_connected(_on_wave_cleared):
			GameState.wave_cleared.disconnect(_on_wave_cleared)
		if GameState.mission_reset.is_connected(_on_mission_calm):
			GameState.mission_reset.disconnect(_on_mission_calm)
		if GameState.mission_ended.is_connected(_on_mission_ended):
			GameState.mission_ended.disconnect(_on_mission_ended)


func _ensure_audio_buses() -> void:
	# Ensure Master has a gentle -1 dBTP safety limiter so stacked combat blasts never clip
	var has_limiter: bool = false
	for ei in range(AudioServer.get_bus_effect_count(0)):
		if AudioServer.get_bus_effect(0, ei) is AudioEffectLimiter:
			has_limiter = true
			break
	if not has_limiter:
		var lim := AudioEffectLimiter.new()
		lim.ceiling_db = -0.6
		lim.threshold_db = -1.8
		AudioServer.add_bus_effect(0, lim)
	for bname in [SFX_BUS_NAME, MUSIC_DUCK_BUS_NAME, MUSIC_BUS_NAME]:
		if AudioServer.get_bus_index(bname) == -1:
			var idx: int = AudioServer.bus_count
			AudioServer.add_bus(idx)
			AudioServer.set_bus_name(idx, bname)
			AudioServer.set_bus_send(idx, MUSIC_DUCK_BUS_NAME if bname == MUSIC_BUS_NAME else &"Master")
	var mus_idx: int = AudioServer.get_bus_index(MUSIC_BUS_NAME)
	if mus_idx != -1 and AudioServer.get_bus_index(MUSIC_DUCK_BUS_NAME) != -1:
		AudioServer.set_bus_send(mus_idx, MUSIC_DUCK_BUS_NAME)


func _apply_bus_gains() -> void:
	var sfx_idx: int = AudioServer.get_bus_index(SFX_BUS_NAME)
	if sfx_idx != -1:
		var sfx_silent: bool = muted or volume_linear <= 0.001
		AudioServer.set_bus_mute(sfx_idx, sfx_silent)
		AudioServer.set_bus_volume_linear(sfx_idx, volume_linear * volume_linear)
	var mus_idx: int = AudioServer.get_bus_index(MUSIC_BUS_NAME)
	if mus_idx != -1:
		var mus_silent: bool = muted or music_volume_linear <= 0.001
		AudioServer.set_bus_mute(mus_idx, mus_silent)
		AudioServer.set_bus_volume_linear(mus_idx, music_volume_linear * music_volume_linear)


func set_volume_linear(slider01: float) -> void:
	volume_linear = clampf(slider01, 0.0, 1.0)
	_apply_bus_gains()


func set_music_volume_linear(slider01: float) -> void:
	music_volume_linear = clampf(slider01, 0.0, 1.0)
	_apply_bus_gains()
	if not _is_headless and _music_player != null and not _music_player.playing and not muted and music_volume_linear > 0.001:
		_music_player.play()


func _effective_volume_db(vol_offset_db: float) -> float:
	if volume_linear <= 0.001:
		return -80.0
	# Squared perceptual slider-to-dB mapping (matches SFX bus gain)
	return master_volume_db + linear_to_db(volume_linear * volume_linear) + vol_offset_db


func set_muted(is_muted: bool) -> void:
	muted = is_muted
	if GameState != null:
		GameState.saved_sfx_muted = is_muted
	_apply_bus_gains()
	if muted:
		for p in _players:
			if p.playing:
				p.stop()


func _target_stem_volumes_db(level: int, stem_count: int) -> Array[float]:
	if stem_count >= 3:
		# Mastered stems sit around -17 LUFS summed; -5..-6 dB trim puts 100% slider right at ~-23 LUFS
		# underneath weapon SFX so blasters, railguns, and explosions always cut cleanly through the groove!
		if level <= 0:
			return [-4.5, -60.0, -60.0]
		if level == 1:
			return [-5.5, -5.0, -60.0]
		return [-6.0, -5.0, -5.5]
	var pad_db: float = -15.0 if level < 2 else -13.5
	var pulse_db: float = -60.0 if level == 0 else (-16.0 if level == 1 else -13.5)
	return [pad_db, pulse_db]


func set_music_intensity(level: int) -> void:
	var prev_intensity: int = music_intensity
	music_intensity = clampi(level, 0, 2)
	if _is_headless or _music_sync == null:
		return
	var sc: int = _music_sync.stream_count
	var targets: Array[float] = _target_stem_volumes_db(music_intensity, sc)
	var fade_sec: float = 0.65 if music_intensity > prev_intensity else 1.10
	if _music_tween != null and _music_tween.is_valid():
		_music_tween.kill()
	_music_tween = create_tween()
	_music_tween.set_ignore_time_scale(true)
	_music_tween.set_parallel(true)
	for si in range(mini(sc, targets.size())):
		var cur_db: float = _music_sync.get_sync_stream_volume(si)
		var tgt_db: float = targets[si]
		var idx_copy: int = si
		_music_tween.tween_method(func(v: float) -> void:
			if _music_sync != null and idx_copy < _music_sync.stream_count:
				_music_sync.set_sync_stream_volume(idx_copy, v)
		, cur_db, tgt_db, fade_sec)


## Non-pumping music duck on dedicated MusicDuck bus (never overwrites the player's Music slider!).
func duck_music(dip_db: float = -4.5, hold_sec: float = 0.15, release_sec: float = 0.42) -> void:
	if _is_headless:
		return
	var duck_idx: int = AudioServer.get_bus_index(MUSIC_DUCK_BUS_NAME)
	if duck_idx == -1:
		return
	var from_db: float = AudioServer.get_bus_volume_db(duck_idx)
	var clamped_dip: float = clampf(dip_db, -18.0, 0.0)
	if _music_duck_tween != null and _music_duck_tween.is_valid():
		_music_duck_tween.kill()
	_music_duck_tween = create_tween()
	_music_duck_tween.set_ignore_time_scale(true)
	_music_duck_tween.tween_method(func(db: float) -> void:
		AudioServer.set_bus_volume_db(duck_idx, db)
	, from_db, clamped_dip, 0.035)
	_music_duck_tween.tween_interval(maxf(0.02, hold_sec))
	_music_duck_tween.tween_method(func(db: float) -> void:
		AudioServer.set_bus_volume_db(duck_idx, db)
	, clamped_dip, 0.0, maxf(0.25, release_sec))


## Musical clock helpers (playback position + mix delta - output latency) for beat-synced visuals/events.
func get_music_song_time() -> float:
	if _music_player == null or not _music_player.playing:
		return -1.0
	return _music_player.get_playback_position() + AudioServer.get_time_since_last_mix() - AudioServer.get_output_latency()


func get_music_beat() -> int:
	var t: float = get_music_song_time()
	if t < 0.0:
		return -1
	return floori(t / MUSIC_SECONDS_PER_BEAT)


func get_time_until_next_beat() -> float:
	var t: float = get_music_song_time()
	if t < 0.0:
		return -t
	return MUSIC_SECONDS_PER_BEAT - fposmod(t, MUSIC_SECONDS_PER_BEAT)


func _on_wave_started(wave_num: int) -> void:
	var is_boss_or_exam: bool = (wave_num % 5 == 0) or WavesData.EXAM_WAVES.has(wave_num) or wave_num >= 40
	set_music_intensity(2 if is_boss_or_exam else 1)
	_ensure_music_playing()


func _on_wave_cleared(_wave_num: int) -> void:
	set_music_intensity(0)


func _on_mission_calm() -> void:
	set_music_intensity(0)


func _on_mission_ended(_outcome: String, _reason: String) -> void:
	set_music_intensity(0)


func _ensure_music_playing() -> void:
	if _is_headless or _music_player == null or muted or music_volume_linear <= 0.001:
		return
	if not _music_player.playing:
		_music_player.play()


func play(sfx_name: String, pitch_jitter: float = 0.06, vol_offset_db: float = 0.0) -> void:
	if muted or volume_linear <= 0.001:
		return
	if not CUE_VOICES.has(sfx_name):
		return
	var now: int = Time.get_ticks_msec()
	var min_gap: int = int(CUE_MIN_GAP_MSEC.get(sfx_name, 75))
	if not _is_headless and now - int(_last_play_msec.get(sfx_name, 0)) < min_gap:
		return
	_last_play_msec[sfx_name] = now
	sfx_played_counts[sfx_name] = int(sfx_played_counts.get(sfx_name, 0)) + 1
	sfx_played_total += 1
	if _is_headless:
		return
	_ensure_music_playing()
	var voices = _cue_players.get(sfx_name, null)
	if voices == null or voices.is_empty():
		return
	# Dedicated single-voice pool per cue: stream stays permanently bound, zero WebGL max_polyphony bugs!
	var idx: int = int(_cue_voice_idx.get(sfx_name, 0)) % voices.size()
	_cue_voice_idx[sfx_name] = (idx + 1) % voices.size()
	var player: AudioStreamPlayer = voices[idx]
	if player.playing:
		player.stop()
	player.volume_db = master_volume_db + vol_offset_db
	player.pitch_scale = randf_range(1.0 - pitch_jitter, 1.0 + pitch_jitter) if pitch_jitter > 0.0 else 1.0
	player.play()
	if sfx_name == "boss_kill":
		duck_music(-5.0, 0.18, 0.44)
	elif sfx_name == "power":
		duck_music(-4.0, 0.14, 0.38)


func _build_all_clips() -> void:
	_streams["blaster"] = _gen_sweep(0.115, 980.0, 210.0, 0.88, "square", 0.22)
	_streams["laser"] = _gen_dual_tone(0.135, 1180.0, 1770.0, 0.78)
	_streams["mortar"] = _gen_explosion(0.28, 175.0, 42.0, 0.92)
	_streams["bubble"] = _gen_fm_chime(0.22, 480.0, 920.0, 18.0, 0.78)
	_streams["railgun"] = _gen_explosion(0.28, 1460.0, 95.0, 0.92)
	_streams["kill"] = _gen_sweep(0.082, 640.0, 1020.0, 0.46, "sine", 0.0)
	_streams["boss_kill"] = _gen_explosion(0.45, 240.0, 38.0, 0.95)
	_streams["build"] = _gen_chord(0.15, [440.0, 660.0], 0.62)
	_streams["combine"] = _gen_arpeggio(0.34, [523.25, 659.25, 783.99, 1046.5], 0.68)
	_streams["power"] = _gen_fm_chime(0.36, 340.0, 760.0, 11.0, 0.78)
	_streams["ui"] = _gen_sweep(0.042, 840.0, 940.0, 0.42, "sine", 0.0)
	_streams["leak"] = _gen_sweep(0.22, 220.0, 98.0, 0.76, "saw", 0.10)


func _build_adaptive_music() -> void:
	if _music_player != null:
		return
	var loaded_stems: Array[AudioStream] = []
	for p in MUSIC_STEM_PATHS:
		if ResourceLoader.exists(p):
			var st: AudioStream = ResourceLoader.load(p)
			if st is AudioStreamOggVorbis:
				var ogg_st: AudioStreamOggVorbis = st as AudioStreamOggVorbis
				ogg_st.loop = true
				loaded_stems.append(ogg_st)
			elif st is AudioStreamWAV:
				var wav_st: AudioStreamWAV = st as AudioStreamWAV
				if wav_st.loop_mode == AudioStreamWAV.LOOP_DISABLED:
					wav_st.loop_mode = AudioStreamWAV.LOOP_FORWARD
				loaded_stems.append(wav_st)
			elif st != null:
				loaded_stems.append(st)

	_music_sync = AudioStreamSynchronized.new()
	if loaded_stems.size() == MUSIC_STEM_PATHS.size():
		_music_sync.stream_count = loaded_stems.size()
		var init_vols: Array[float] = _target_stem_volumes_db(music_intensity, loaded_stems.size())
		for i in range(loaded_stems.size()):
			_music_sync.set_sync_stream(i, loaded_stems[i])
			_music_sync.set_sync_stream_volume(i, init_vols[i])
	else:
		# Fallback procedural loop only if external retro techno stems are missing
		var fallback: Array[AudioStreamWAV] = _build_fallback_music_stems()
		_music_sync.stream_count = 2
		var init_fb: Array[float] = _target_stem_volumes_db(music_intensity, 2)
		_music_sync.set_sync_stream(0, fallback[0])
		_music_sync.set_sync_stream(1, fallback[1])
		_music_sync.set_sync_stream_volume(0, init_fb[0])
		_music_sync.set_sync_stream_volume(1, init_fb[1])

	_music_player = AudioStreamPlayer.new()
	_music_player.name = "AdaptiveMusicPlayer"
	_music_player.bus = MUSIC_BUS_NAME
	_music_player.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
	_music_player.stream = _music_sync
	add_child(_music_player)
	if not muted and music_volume_linear > 0.001:
		_music_player.play()


func _build_fallback_music_stems() -> Array[AudioStreamWAV]:
	# 8.0s fallback loop at 120 BPM (only used if assets/audio/bgm_retro_techno_*.wav are missing)
	var dur: float = 8.0
	var sr: float = float(MUSIC_SAMPLE_RATE)
	var n: int = int(dur * sr)
	var pad_buf := PackedFloat32Array()
	var pulse_buf := PackedFloat32Array()
	pad_buf.resize(n)
	pulse_buf.resize(n)

	# Bar-aligned chord frequencies (D2/A2/F3/C4 -> D2/A2/F3/C4 -> Bb1/F2/D3/A3 -> C2/G2/E3/A3)
	var bar_roots: Array[float] = [73.42, 73.42, 58.27, 65.41]
	var bar_chords: Array = [
		[146.83, 220.00, 261.63, 349.23],
		[146.83, 220.00, 293.66, 329.63],
		[116.54, 174.61, 220.00, 293.66],
		[130.81, 196.00, 261.63, 329.63],
	]
	var arp_mults: Array[float] = [1.0, 1.5, 2.0, 1.5, 1.0, 2.0, 1.5, 1.25]
	var rng := RandomNumberGenerator.new()
	rng.seed = 42071
	var lp_hat: float = 0.0

	for i in range(n):
		var sec: float = float(i) / sr
		var bar_f: float = sec * 0.5 # 2.0 seconds per bar at 120 BPM
		var bar_idx: int = clampi(int(floor(bar_f)), 0, 3)
		var bar_pos: float = bar_f - float(bar_idx)
		var chord: Array = bar_chords[bar_idx]
		var root_hz: float = bar_roots[bar_idx]

		# Soft bar crossfade envelope so chord transitions never click
		var chord_env: float = minf(1.0, bar_pos * 10.0) * minf(1.0, (1.0 - bar_pos) * 10.0)
		var breathe: float = 0.72 + 0.28 * sin(TAU * sec * 0.25)
		var pad_sig: float = 0.42 * sin(TAU * root_hz * sec)
		for cf in chord:
			pad_sig += 0.14 * sin(TAU * float(cf) * sec)
		pad_buf[i] = pad_sig * (0.35 + 0.65 * chord_env) * breathe * 0.26

		# Combat layer: 16th-note cyberpunk pulse bass + tight kick on beats 1 & 3 + soft off-beat hat
		var step_pos: float = sec * 8.0 # 8 steps/sec = 16th notes at 120 BPM
		var step_idx: int = int(floor(step_pos))
		var step_t: float = step_pos - float(step_idx)
		var arp_hz: float = root_hz * arp_mults[step_idx % arp_mults.size()] * 2.0
		var arp_env: float = minf(1.0, step_t * 28.0) * pow(1.0 - step_t, 2.2)
		var bass_raw: float = sin(TAU * arp_hz * sec)
		var arp_sig: float = (0.72 * bass_raw + 0.28 * signf(bass_raw)) * arp_env * 0.22

		var beat_pos: float = sec * 2.0 # 2 beats/sec = 120 BPM
		var beat_idx: int = int(floor(beat_pos))
		var beat_t: float = beat_pos - float(beat_idx)
		var kick_sig: float = 0.0
		if (beat_idx % 2) == 0 and beat_t < 0.24:
			var kt: float = beat_t / 0.24
			var kfreq: float = lerpf(118.0, 42.0, pow(kt, 0.55))
			kick_sig = sin(TAU * kfreq * beat_t) * pow(1.0 - kt, 2.4) * 0.34
		var hat_sig: float = 0.0
		if (step_idx % 4) == 2 and step_t < 0.45:
			lp_hat = rng.randf_range(-1.0, 1.0) - lp_hat * 0.65
			hat_sig = lp_hat * pow(1.0 - step_t / 0.45, 2.8) * 0.055

		pulse_buf[i] = clampf(arp_sig + kick_sig + hat_sig, -0.92, 0.92)

	var pad_wav: AudioStreamWAV = _pack_pcm(pad_buf, true, MUSIC_SAMPLE_RATE)
	var pulse_wav: AudioStreamWAV = _pack_pcm(pulse_buf, true, MUSIC_SAMPLE_RATE)
	return [pad_wav, pulse_wav]


func _pack_pcm(samples: PackedFloat32Array, loop_forward: bool = false, rate: int = SAMPLE_RATE) -> AudioStreamWAV:
	var n: int = samples.size()
	var bytes := PackedByteArray()
	bytes.resize(n * 2)
	for i in range(n):
		var s: int = clampi(int(round(samples[i] * 32767.0)), -32768, 32767)
		bytes[i * 2] = s & 0xFF
		bytes[i * 2 + 1] = (s >> 8) & 0xFF
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.stereo = false
	wav.data = bytes
	if loop_forward:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = n
	return wav


func _gen_sweep(dur: float, f0: float, f1: float, amp: float, wave: String, noise_mix: float) -> AudioStreamWAV:
	var n: int = maxi(16, int(dur * float(SAMPLE_RATE)))
	var buf := PackedFloat32Array()
	buf.resize(n)
	var phase: float = 0.0
	var rng := RandomNumberGenerator.new()
	rng.seed = int(f0 * 17.0)
	for i in range(n):
		var t: float = float(i) / float(n)
		var env: float = minf(1.0, t * 28.0) * pow(1.0 - t, 1.7)
		var freq: float = lerpf(f0, f1, t)
		phase += TAU * freq / float(SAMPLE_RATE)
		var sig: float = sin(phase)
		if wave == "square":
			sig = 0.65 * signf(sig) + 0.35 * sig
		elif wave == "saw":
			sig = 2.0 * (fmod(phase / TAU, 1.0)) - 1.0
		if noise_mix > 0.0:
			sig = lerpf(sig, rng.randf_range(-1.0, 1.0), noise_mix)
		buf[i] = sig * env * amp
	return _pack_pcm(buf)


func _gen_dual_tone(dur: float, f1: float, f2: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(16, int(dur * float(SAMPLE_RATE)))
	var buf := PackedFloat32Array()
	buf.resize(n)
	for i in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(SAMPLE_RATE)
		var env: float = minf(1.0, t * 22.0) * pow(1.0 - t, 1.4)
		buf[i] = (0.55 * sin(TAU * f1 * sec) + 0.45 * sin(TAU * f2 * sec)) * env * amp
	return _pack_pcm(buf)


func _gen_fm_chime(dur: float, f0: float, f1: float, mod_hz: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(16, int(dur * float(SAMPLE_RATE)))
	var buf := PackedFloat32Array()
	buf.resize(n)
	var phase: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(SAMPLE_RATE)
		var env: float = minf(1.0, t * 18.0) * pow(1.0 - t, 1.5)
		var freq: float = lerpf(f0, f1, t) + sin(TAU * mod_hz * sec) * 45.0
		phase += TAU * freq / float(SAMPLE_RATE)
		buf[i] = (sin(phase) * 0.75 + sin(phase * 2.0) * 0.25) * env * amp
	return _pack_pcm(buf)


func _gen_explosion(dur: float, f0: float, f1: float, amp: float) -> AudioStreamWAV:
	var n: int = maxi(16, int(dur * float(SAMPLE_RATE)))
	var buf := PackedFloat32Array()
	buf.resize(n)
	var phase: float = 0.0
	var rng := RandomNumberGenerator.new()
	rng.seed = int(f0 * 31.0)
	var lp: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(n)
		var env: float = minf(1.0, t * 40.0) * pow(1.0 - t, 1.8)
		var freq: float = lerpf(f0, f1, pow(t, 0.65))
		phase += TAU * freq / float(SAMPLE_RATE)
		lp = lerpf(lp, rng.randf_range(-1.0, 1.0), 0.22)
		buf[i] = (0.58 * sin(phase) + 0.42 * lp) * env * amp
	return _pack_pcm(buf)


func _gen_chord(dur: float, freqs: Array, amp: float) -> AudioStreamWAV:
	var n: int = maxi(16, int(dur * float(SAMPLE_RATE)))
	var buf := PackedFloat32Array()
	buf.resize(n)
	var inv: float = 1.0 / float(maxi(1, freqs.size()))
	for i in range(n):
		var t: float = float(i) / float(n)
		var sec: float = float(i) / float(SAMPLE_RATE)
		var env: float = minf(1.0, t * 25.0) * pow(1.0 - t, 1.5)
		var sum: float = 0.0
		for f in freqs:
			sum += sin(TAU * float(f) * sec)
		buf[i] = sum * inv * env * amp
	return _pack_pcm(buf)


func _gen_arpeggio(dur: float, notes: Array, amp: float) -> AudioStreamWAV:
	var n: int = maxi(16, int(dur * float(SAMPLE_RATE)))
	var buf := PackedFloat32Array()
	buf.resize(n)
	var seg: int = maxi(1, n / maxi(1, notes.size()))
	for i in range(n):
		var idx: int = mini(notes.size() - 1, i / seg)
		var local_t: float = float(i % seg) / float(seg)
		var sec: float = float(i) / float(SAMPLE_RATE)
		var env: float = minf(1.0, local_t * 18.0) * pow(1.0 - local_t * 0.65, 1.3)
		var f: float = float(notes[idx])
		buf[i] = (0.75 * sin(TAU * f * sec) + 0.25 * sin(TAU * f * 2.0 * sec)) * env * amp
	return _pack_pcm(buf)
