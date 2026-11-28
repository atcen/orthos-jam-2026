extends Control

var hint: Label
var cont_btn: Button
var sound_btn: Button

func _ready() -> void:
	theme = Game.ui_theme
	var bg := ColorRect.new()
	bg.color = Game.NAVY
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var stage: Control = preload("res://scripts/stage.gd").new()
	stage.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(stage)
	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(cc)
	var pc := PanelContainer.new()
	cc.add_child(pc)
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(420, 0)
	box.add_theme_constant_override("separation", 8)
	pc.add_child(box)
	var title := Label.new()
	title.text = "Lost Property\nNight Shift"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 44)
	title.add_theme_color_override("font_color", Game.AMBER)
	box.add_child(title)
	var sub := Label.new()
	sub.text = "Three nights. Six strangers. One music box nobody claims."
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.add_theme_font_size_override("font_size", 17)
	box.add_child(sub)
	var new_btn := _btn(box, "New game", _on_new)
	cont_btn = _btn(box, "Continue", _on_continue)
	cont_btn.visible = Game.progress > 1 and Game.progress <= 3
	_btn(box, "Replay current night" if false else "Fullscreen", Game.toggle_fullscreen)
	sound_btn = _btn(box, "", _on_sound)
	hint = Label.new()
	hint.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	hint.grow_horizontal = Control.GROW_DIRECTION_BOTH
	hint.grow_vertical = Control.GROW_DIRECTION_BEGIN
	hint.offset_bottom = -16
	hint.add_theme_font_size_override("font_size", 16)
	hint.add_theme_color_override("font_color", Color(1, 1, 1, 0.5))
	add_child(hint)
	Game.audio_unlocked.connect(_refresh)
	_refresh()
	(cont_btn if cont_btn.visible else new_btn).grab_focus()

func _btn(parent: Control, text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size.y = 46
	b.pressed.connect(cb)
	parent.add_child(b)
	return b

func _refresh() -> void:
	sound_btn.text = "Sound: " + ("off" if Game.muted else "on")
	hint.text = "Mouse, touch or keyboard. Esc = pause, F = fullscreen, M = mute" + ("" if Game.audio_ready else ".  Click anywhere to enable sound")

func _on_sound() -> void:
	Game.set_muted(not Game.muted)
	_refresh()
	Game.beep()

func _on_new() -> void:
	Game.beep()
	Game.new_game()
	get_tree().change_scene_to_file("res://scenes/game.tscn")

func _on_continue() -> void:
	Game.beep()
	get_tree().change_scene_to_file("res://scenes/game.tscn")
