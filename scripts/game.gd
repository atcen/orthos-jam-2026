extends Node
## Autoload "Game": Ton, Vollbild, Pause, Speicherstand, Theme, Synth-Sounds.

signal audio_unlocked
const SAVE_PATH := "user://fundbuero.cfg"
const PAPER := Color("f1e6c8")
const AMBER := Color("e8b04a")
const NAVY := Color("141b2d")

var audio_ready := false
var muted := false
var progress := 1          # nächste zu spielende Nacht (4 = alles gespielt)
var results := {}          # Begegnung -> good/near/wrong/talk
var ui_theme: Theme
var _pause_layer: CanvasLayer
var _resume_btn: Button
var _sfx: AudioStreamPlayer
var _amb: AudioStreamPlayer
var _streams := {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_theme()
	_sfx = AudioStreamPlayer.new()
	add_child(_sfx)
	_amb = AudioStreamPlayer.new()
	_amb.volume_db = -20.0
	add_child(_amb)
	_streams["ding"] = _wav(_bell([880.0, 1318.5], 0.9, 0.25))
	_streams["click"] = _wav(_bell([520.0], 0.08, 0.15))
	_streams["door"] = _wav(_bell([196.0, 392.0], 0.5, 0.2))
	_streams["box"] = _wav(_make_tune())
	_amb.stream = _make_ambient()
	_build_pause_ui()
	load_game()

## ---- Speicherstand (Browser: IndexedDB via user://) ----
func load_game() -> void:
	var c := ConfigFile.new()
	if c.load(SAVE_PATH) == OK:
		progress = clampi(int(c.get_value("s", "progress", 1)), 1, 4)
		results = c.get_value("s", "results", {})

func save_game() -> void:
	var c := ConfigFile.new()
	c.set_value("s", "progress", progress)
	c.set_value("s", "results", results)
	c.save(SAVE_PATH)

func new_game() -> void:
	progress = 1
	results = {}
	save_game()

## ---- Sound ----
func sfx(name: String) -> void:
	if audio_ready and not muted and _streams.has(name):
		_sfx.stream = _streams[name]
		_sfx.play()

func beep() -> void:
	sfx("click")

func play_tune() -> float:
	sfx("box")
	return (_streams["box"] as AudioStreamWAV).get_length()

func _wav(samples: PackedFloat32Array, loop := false) -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in samples.size():
		data.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = 22050
	w.data = data
	if loop:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_end = samples.size()
	return w

func _bell(freqs: Array, dur: float, vol: float) -> PackedFloat32Array:
	var n := int(22050 * dur)
	var out := PackedFloat32Array()
	out.resize(n)
	for i in n:
		var t := float(i) / 22050.0
		var env := exp(-t * (5.0 / dur)) * minf(1.0, t * 400.0)
		var s := 0.0
		for f in freqs:
			s += sin(TAU * f * t) + 0.25 * sin(TAU * f * 3.0 * t)
		out[i] = s / freqs.size() * vol * env
	return out

func _make_tune() -> PackedFloat32Array:
	# Langsamer Walzer in a-Moll: Tonhöhe, Dauer in Schlägen (3/4)
	var notes := [[659.3, 1], [587.3, 1], [523.3, 1], [440.0, 2], [493.9, 1], [523.3, 1], [587.3, 2], [523.3, 1],
		[493.9, 1], [440.0, 1], [392.0, 2], [440.0, 1], [493.9, 1], [440.0, 3], [0.0, 1]]
	var beat := 0.42
	var out := PackedFloat32Array()
	for nt in notes:
		var chunk := _bell([nt[0]], beat * nt[1] + 0.5, 0.3) if nt[0] > 0 else PackedFloat32Array()
		var start := out.size()
		var len_total := int(22050 * beat * nt[1])
		var need := start + maxi(len_total, chunk.size())
		if out.size() < need:
			out.resize(need)
		for i in chunk.size():
			out[start + i] += chunk[i]
	return out

func _make_ambient() -> AudioStreamWAV:
	var n := 22050 * 4
	var out := PackedFloat32Array()
	out.resize(n)
	var lp := 0.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in n:
		lp += (rng.randf_range(-1.0, 1.0) - lp) * 0.04
		var hum := sin(TAU * 55.0 * i / 22050.0) * 0.25 + sin(TAU * 110.0 * i / 22050.0) * 0.08
		var fade := minf(1.0, minf(i, n - i) / 2000.0)
		out[i] = (lp * 1.2 + hum) * 0.35 * fade
	return _wav(out, true)

func _input(event: InputEvent) -> void:
	if not audio_ready and (event is InputEventMouseButton or event is InputEventKey or event is InputEventJoypadButton or event is InputEventScreenTouch) and event.is_pressed():
		audio_ready = true  # Browser gibt Audio erst nach Nutzergeste frei
		AudioServer.set_bus_mute(0, muted)
		_amb.play()
		audio_unlocked.emit()
	if event.is_action_pressed("fullscreen"):
		toggle_fullscreen()
	elif event.is_action_pressed("mute"):
		set_muted(not muted)
	elif event.is_action_pressed("pause") and get_tree().current_scene and get_tree().current_scene.scene_file_path != "res://scenes/main_menu.tscn":
		set_paused(not get_tree().paused)

func set_muted(m: bool) -> void:
	muted = m
	AudioServer.set_bus_mute(0, m)

func toggle_fullscreen() -> void:
	var w := get_window()
	if w.mode == Window.MODE_FULLSCREEN or w.mode == Window.MODE_EXCLUSIVE_FULLSCREEN:
		w.mode = Window.MODE_WINDOWED
	else:
		w.mode = Window.MODE_FULLSCREEN

func set_paused(p: bool) -> void:
	get_tree().paused = p
	_pause_layer.visible = p
	if p:
		_resume_btn.grab_focus()

## ---- Theme ----
func _box(bg: Color, border: Color, bw := 2, radius := 8) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_corner_radius_all(radius)
	s.content_margin_left = 16
	s.content_margin_right = 16
	s.content_margin_top = 8
	s.content_margin_bottom = 8
	return s

func _build_theme() -> void:
	var t := Theme.new()
	t.default_font_size = 22
	t.set_color("font_color", "Label", PAPER)
	for st in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_disabled_color"]:
		t.set_color(st, "Button", PAPER if st != "font_disabled_color" else Color(PAPER, 0.4))
	t.set_stylebox("normal", "Button", _box(Color("26314f"), Color("55638f")))
	t.set_stylebox("hover", "Button", _box(Color("35457a"), AMBER))
	t.set_stylebox("pressed", "Button", _box(Color("4a5c9a"), AMBER))
	t.set_stylebox("focus", "Button", _box(Color("35457a"), AMBER, 3))
	t.set_stylebox("disabled", "Button", _box(Color("1c2338"), Color("333c5c")))
	t.set_stylebox("panel", "PanelContainer", _box(Color(0.07, 0.09, 0.16, 1.0), Color("55638f"), 2, 12))
	ui_theme = t

func _build_pause_ui() -> void:
	_pause_layer = CanvasLayer.new()
	_pause_layer.layer = 100
	_pause_layer.visible = false
	add_child(_pause_layer)
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.theme = ui_theme
	_pause_layer.add_child(root)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.65)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(dim)
	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(cc)
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(300, 0)
	cc.add_child(box)
	var l := Label.new()
	l.text = "Paused"
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(l)
	_resume_btn = Button.new()
	_resume_btn.text = "Resume"
	_resume_btn.pressed.connect(func(): set_paused(false))
	box.add_child(_resume_btn)
	var m := Button.new()
	m.text = "Back to menu"
	m.pressed.connect(func():
		set_paused(false)
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn"))
	box.add_child(m)
