extends Node

var sample_rate = 22050.0
var music_player = AudioStreamPlayer.new()
var music_playback = null
var music_phase = 0.0
var bass_phase = 0.0
var step_timer = 0.0
var step_index = 0
var notes = [110.0, 110.0, 130.81, 146.83, 164.81, 146.83, 130.81, 98.0]

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	var gen = AudioStreamGenerator.new()
	gen.mix_rate = sample_rate
	gen.buffer_length = 0.25
	music_player.stream = gen
	music_player.volume_db = -16.0
	add_child(music_player)
	music_player.play()
	music_playback = music_player.get_stream_playback()

func _process(delta):
	if music_playback == null:
		return
	var frames_available = music_playback.get_frames_available()
	for i in range(frames_available):
		step_timer += 1.0 / sample_rate
		if step_timer >= 0.16:
			step_timer = 0.0
			step_index = (step_index + 1) % notes.size()

		var freq = notes[step_index]
		var env = 1.0 - (step_timer / 0.16)
		music_phase = fmod(music_phase + ((freq * 2.0) / sample_rate), 1.0)
		bass_phase = fmod(bass_phase + (freq / sample_rate), 1.0)

		var arp = (1.0 if music_phase < 0.5 else -1.0) * env * 0.22
		var bass = sin(bass_phase * TAU) * 0.35
		var mix = arp + bass
		music_playback.push_frame(Vector2(mix, mix))

func play_tone(freq_start, freq_end, duration, volume_db = -10.0, noise = false):
	var player = AudioStreamPlayer.new()
	player.process_mode = Node.PROCESS_MODE_ALWAYS
	var gen = AudioStreamGenerator.new()
	gen.mix_rate = sample_rate
	gen.buffer_length = duration + 0.05
	player.stream = gen
	player.volume_db = volume_db
	add_child(player)
	player.play()
	var playback = player.get_stream_playback()
	var frames = int(sample_rate * duration)
	var phase = 0.0
	for i in range(frames):
		var t = float(i) / float(frames)
		var freq = lerp(freq_start, freq_end, t)
		var env = 1.0 - t
		var sample = 0.0
		if noise:
			sample = randf_range(-1.0, 1.0) * env
		else:
			phase = fmod(phase + (freq / sample_rate), 1.0)
			sample = (1.0 if phase < 0.5 else -1.0) * env * 0.5
		playback.push_frame(Vector2(sample, sample))
	get_tree().create_timer(duration + 0.1).timeout.connect(player.queue_free)

func play_shoot():
	play_tone(780.0, 220.0, 0.08, -14.0, false)

func play_explosion():
	play_tone(180.0, 40.0, 0.22, -8.0, true)

func play_dash():
	play_tone(240.0, 620.0, 0.12, -12.0, false)

func play_overheat():
	play_tone(190.0, 110.0, 0.28, -10.0, false)

func play_hurt():
	play_tone(140.0, 55.0, 0.3, -6.0, true)

func play_crank():
	play_tone(330.0, 880.0, 0.35, -9.0, false)

func play_siren():
	play_tone(420.0, 760.0, 0.42, -13.0, false)
