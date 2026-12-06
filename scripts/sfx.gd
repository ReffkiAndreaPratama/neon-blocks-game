class_name BlocksSfx
extends Node
## SFX prosedural untuk Neon Blocks: semua suara dibuat saat runtime.

const RATE := 22050

var _streams: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _next := 0


func _ready() -> void:
	for i in 8:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)

	_streams["place"] = _to_wav(_tone(196.0, 0.07, "square", 0.16, 14.0))
	_streams["clear"] = _to_wav(_arp([523.25, 659.25, 783.99], 0.06))
	_streams["combo"] = _to_wav(_arp([659.25, 783.99, 987.77, 1318.5], 0.06))
	_streams["over"] = _to_wav(_arp([392.0, 311.13, 233.08], 0.12))
	_streams["start"] = _to_wav(_arp([523.25, 783.99], 0.06))
	_streams["full"] = _to_wav(_arp([261.63, 293.66, 329.63, 392.0], 0.05))


func play(sound: String) -> void:
	if not _streams.has(sound) or _players.is_empty():
		return
	var p := _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = _streams[sound]
	p.play()


func _tone(freq: float, dur: float, wave: String, vol: float, decay := 6.0) -> PackedFloat32Array:
	var n := int(dur * RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var phase := 0.0
	for i in n:
		var t := float(i) / float(n)
		phase += TAU * freq / float(RATE)
		var s := sin(phase) if wave == "sine" else (1.0 if sin(phase) >= 0.0 else -1.0)
		out[i] = s * exp(-decay * t) * (1.0 - t) * vol
	return out


func _arp(freqs: Array, note_dur: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for f in freqs:
		out.append_array(_tone(float(f), note_dur, "square", 0.16, 5.0))
	return out


func _to_wav(samples: PackedFloat32Array) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in samples.size():
		bytes.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32767.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.stereo = false
	w.data = bytes
	return w
