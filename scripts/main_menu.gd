extends Control

@onready var start_btn: Button = $Center/Box/Start
@onready var sound_btn: Button = $Center/Box/Sound
@onready var full_btn: Button = $Center/Box/Fullscreen
@onready var hint: Label = $Hint

func _ready() -> void:
	start_btn.pressed.connect(_on_start)
	sound_btn.pressed.connect(_on_sound)
	full_btn.pressed.connect(Game.toggle_fullscreen)
	Game.audio_unlocked.connect(_refresh)
	_refresh()
	start_btn.grab_focus()

func _refresh() -> void:
	sound_btn.text = "Ton: " + ("aus" if Game.muted else "an")
	hint.text = "Bereit (Audio aktiv)" if Game.audio_ready else "Klicke oder drücke eine Taste, um Audio zu aktivieren"

func _on_sound() -> void:
	Game.set_muted(not Game.muted)
	_refresh()
	Game.beep()

func _on_start() -> void:
	Game.beep()
	get_tree().change_scene_to_file("res://scenes/game.tscn")
