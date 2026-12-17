extends Node

var _players: Array[AudioStreamPlayer] = []
var _sounds: Dictionary = {}

func _ready() -> void:
	for i in range(6):
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)

	_sounds["click"] = _make_tone(520.0, 0.05, 0.2)
	_sounds["win"] = _make_arpeggio([523.25, 659.25, 783.99], 0.07, 0.3)
	_sounds["jackpot"] = _make_arpeggio([523.25, 659.25, 783.99, 1046.5], 0.09, 0.35)
	_sounds["lose"] = _make_tone(180.0, 0.14, 0.22)
	_sounds["levelup"] = _make_arpeggio([440.0, 554.37, 659.25, 880.0], 0.1, 0.35)
	
	var bgm := AudioStreamPlayer.new()
	bgm.stream = _make_lounge_loop()
	bgm.volume_db = -6.0
	add_child(bgm)
	bgm.play()

func play(sound_name: String) -> void:
	if not _sounds.has(sound_name):
		return
	for p in _players:
		if not p.playing:
			p.stream = _sounds[sound_name]
			p.play()
			return

func _make_tone(freq: float, dur: float, vol: float) -> AudioStreamWAV:
	return _make_arpeggio([freq], dur, vol)

func _make_arpeggio(freqs: Array, step_dur: float, vol: float) -> AudioStreamWAV:
	var rate := 22050
	var step_samples := int(rate * step_dur)
	var data := PackedByteArray()
	data.resize(freqs.size() * step_samples * 2)
	var idx := 0
	for f in freqs:
		for i in range(step_samples):
			var env := 1 - float(i) / float(step_samples)
			var sample := int(sin(TAU * float(f) * float(i) / float(rate)) * env * vol * 32767)
			data.encode_s16(idx, sample)
			idx += 2
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.data = data
	return wav

func _make_lounge_loop() -> AudioStreamWAV:
	var rate := 22050
	var chords := [
		[261.63, 329.63, 392.00, 493.88], # Cmaj7 AI GAVE ME THIS CHORSDS WOOHOOO thanks
		[220.00, 261.63, 329.63, 392.00], # Am7
		[174.61, 220.00, 261.63, 329.63], # Fmaj7
		[196.00, 246.94, 293.66, 349.23], # G7
	]
	var chord_samples := int(rate * 1.5)
	var data := PackedByteArray()
	data.resize(chords.size() * chord_samples * 2)
	var idx := 0
	for c in chords:
		for i in range(chord_samples):
			var t := float(i) / float(rate)
			var env := sin(PI * float(i) / float(chord_samples))
			var mix := 0.0
			for f in c:
				mix += sin(TAU * float(f) * t)
			var sample := int((mix / c.size()) * env * .25 * 32767.0)
			data.encode_s16(idx, sample)
			idx += 2
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_end = chords.size() * chord_samples
	wav.data = data
	return wav
