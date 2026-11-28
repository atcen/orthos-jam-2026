extends Node
## Autoload "Game": Ton, Vollbild, Pause, Audio-Unlock nach erstem Klick.

signal audio_unlocked
var audio_ready := false
var muted := false
var _pause_layer: CanvasLayer
var _beep: AudioStreamPlayer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_beep = AudioStreamPlayer.new()
	_beep.stream = _make_beep()
	add_child(_beep)
	_build_pause_ui()

func _make_beep() -> AudioStreamWAV:
	var rate := 22050
	var n := int(rate * 0.12)
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in n:
		var env := 1.0 - float(i) / n
		var s := int(sin(TAU * 660.0 * i / rate) * 9000.0 * env)
		data.encode_s16(i * 2, s)
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = rate
	w.data = data
	return w

func beep() -> void:
	if audio_ready and not muted:
		_beep.play()

func _input(event: InputEvent) -> void:
	if not audio_ready and (event is InputEventMouseButton or event is InputEventKey or event is InputEventJoypadButton or event is InputEventScreenTouch) and event.is_pressed():
		audio_ready = true  # Browser gibt Audio erst nach Nutzergeste frei
		AudioServer.set_bus_mute(0, muted)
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
		(_pause_layer.get_node("Box/Resume") as Button).grab_focus()

func _build_pause_ui() -> void:
	_pause_layer = CanvasLayer.new()
	_pause_layer.layer = 100
	_pause_layer.visible = false
	add_child(_pause_layer)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pause_layer.add_child(dim)
	var box := VBoxContainer.new()
	box.name = "Box"
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	_pause_layer.add_child(box)
	var l := Label.new()
	l.text = "Pause"
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(l)
	var r := Button.new()
	r.name = "Resume"
	r.text = "Weiter"
	r.pressed.connect(func(): set_paused(false))
	box.add_child(r)
	var m := Button.new()
	m.text = "Zum Hauptmenü"
	m.pressed.connect(func():
		set_paused(false)
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn"))
	box.add_child(m)
