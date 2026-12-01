extends Control
## Spielszene: Nachtschicht am Schalter. Dialog, Regal, Untersuchen, Aushändigen, Ende.

var night := 1
var queue: Array = []
var idx := 0
var enc: Dictionary = {}
var asked := {}
var lines: Array = []
var line_i := 0
var after: Callable
var typing := false
var tween: Tween
var phase := ""
var sel_id := ""
var shown_back := false
var items_by_id := {}

var stage: Control
var panel: PanelContainer
var name_lbl: Label
var text_lbl: Label
var hint_lbl: Label
var opts: VBoxContainer
var hud: Label
var shelf: Control
var cards: Array = []
var sel_view: Control
var sel_name: Label
var sel_tag: Label
var sel_back: Label
var btn_turn: Button
var btn_hand: Button
var btn_wind: Button
var overlay: ColorRect
var overlay_lbl: Label
var end_box: VBoxContainer

func _ready() -> void:
	theme = Game.ui_theme
	for it in Data.ITEMS:
		items_by_id[it["id"]] = it
	_build()
	start_night(Game.progress if Game.progress <= 3 else 1)
	var args := OS.get_cmdline_user_args()
	if "--autoplay" in args:
		_bot_mode = "right"
	elif "--autoplay-wrong" in args:
		_bot_mode = "wrong"
	if _bot_mode != "":
		var tm := Timer.new()
		tm.wait_time = 0.03
		tm.timeout.connect(_bot)
		add_child(tm)
		tm.start()

var _bot_mode := ""
var _bot_log: Array = []

## Testbot (nur mit --autoplay): spielt alle Nächte durch und beendet das Spiel.
func _bot() -> void:
	if _bot_mode == "":
		return
	match phase:
		"talk":
			_advance()
		"options":
			var list: Array = enc["choices"] if enc.has("choices") else enc["asks"]
			for i in list.size():
				if not asked.has(i):
					_ask(i)
					return
			if enc.has("right"):
				_open_shelf()
			else:
				_leave_talk()
		"shelf":
			sel_id = enc["right"] if _bot_mode == "right" else "umbrella"
			_hand_over()
		"end":
			print("BOT DONE results=", Game.results)
			if not "--hold" in OS.get_cmdline_user_args():
				get_tree().quit()
			_bot_mode = ""

func _build() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	stage = preload("res://scripts/stage.gd").new()
	stage.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(stage)
	hud = Label.new()
	hud.position = Vector2(24, 14)
	hud.add_theme_color_override("font_color", Game.AMBER)
	add_child(hud)
	panel = PanelContainer.new()
	panel.anchor_left = 0.0; panel.anchor_right = 1.0; panel.anchor_top = 1.0; panel.anchor_bottom = 1.0
	panel.offset_left = 40; panel.offset_right = -40; panel.offset_bottom = -16; panel.offset_top = -170
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	panel.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(panel)
	var vb := VBoxContainer.new()
	vb.mouse_filter = Control.MOUSE_FILTER_PASS
	panel.add_child(vb)
	name_lbl = Label.new()
	name_lbl.add_theme_color_override("font_color", Game.AMBER)
	vb.add_child(name_lbl)
	text_lbl = Label.new()
	text_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_lbl.custom_minimum_size = Vector2(1100, 84)
	vb.add_child(text_lbl)
	opts = VBoxContainer.new()
	opts.add_theme_constant_override("separation", 4)
	vb.add_child(opts)
	hint_lbl = Label.new()
	hint_lbl.text = "Click or press Enter"
	hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hint_lbl.add_theme_color_override("font_color", Color(1, 1, 1, 0.4))
	hint_lbl.add_theme_font_size_override("font_size", 16)
	vb.add_child(hint_lbl)
	_build_shelf()
	overlay = ColorRect.new()
	overlay.color = Color(0.03, 0.04, 0.08, 1)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(overlay)
	overlay_lbl = Label.new()
	overlay_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	overlay_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	overlay_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	overlay_lbl.add_theme_font_size_override("font_size", 34)
	overlay.add_child(overlay_lbl)
	end_box = VBoxContainer.new()
	end_box.set_anchors_preset(Control.PRESET_CENTER)
	end_box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	end_box.grow_vertical = Control.GROW_DIRECTION_BOTH
	end_box.custom_minimum_size = Vector2(900, 0)
	end_box.add_theme_constant_override("separation", 12)
	end_box.visible = false
	overlay.add_child(end_box)

func _build_shelf() -> void:
	shelf = Control.new()
	shelf.set_anchors_preset(Control.PRESET_FULL_RECT)
	shelf.visible = false
	add_child(shelf)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.7)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	shelf.add_child(dim)
	var p := PanelContainer.new()
	p.set_anchors_preset(Control.PRESET_FULL_RECT)
	p.offset_left = 30; p.offset_right = -30; p.offset_top = 24; p.offset_bottom = -24
	shelf.add_child(p)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 24)
	p.add_child(hb)
	var left := VBoxContainer.new()
	hb.add_child(left)
	var title := Label.new()
	title.text = "The shelf"
	title.add_theme_color_override("font_color", Game.AMBER)
	left.add_child(title)
	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	left.add_child(grid)
	for it in Data.ITEMS:
		var b := Button.new()
		b.custom_minimum_size = Vector2(106, 106)
		b.add_child(_icon(it["id"]))
		b.pressed.connect(_select.bind(it["id"]))
		b.focus_entered.connect(_select.bind(it["id"]))
		grid.add_child(b)
		cards.append(b)
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 8)
	hb.add_child(right)
	sel_view = preload("res://scripts/item_view.gd").new()
	sel_view.custom_minimum_size = Vector2(0, 200)
	right.add_child(sel_view)
	sel_name = Label.new()
	sel_name.add_theme_font_size_override("font_size", 28)
	sel_name.add_theme_color_override("font_color", Game.AMBER)
	right.add_child(sel_name)
	sel_tag = Label.new()
	sel_tag.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sel_tag.custom_minimum_size = Vector2(380, 0)
	right.add_child(sel_tag)
	sel_back = Label.new()
	sel_back.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sel_back.custom_minimum_size = Vector2(380, 0)
	sel_back.add_theme_color_override("font_color", Color("a9d0e8"))
	right.add_child(sel_back)
	var sp := Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(sp)
	btn_turn = Button.new()
	btn_turn.text = "Turn it over"
	btn_turn.pressed.connect(_turn)
	right.add_child(btn_turn)
	btn_wind = Button.new()
	btn_wind.text = "Wind it up"
	btn_wind.pressed.connect(_wind)
	right.add_child(btn_wind)
	btn_hand = Button.new()
	btn_hand.text = "Hand it over"
	btn_hand.pressed.connect(_hand_over)
	right.add_child(btn_hand)
	var back := Button.new()
	back.text = "Close the shelf"
	back.pressed.connect(_close_shelf)
	right.add_child(back)

func _icon(id: String) -> Control:
	var v: Control = preload("res://scripts/item_view.gd").new(id)
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 6; v.offset_top = 6; v.offset_right = -6; v.offset_bottom = -6
	return v

## ---------- Ablauf ----------
func start_night(n: int) -> void:
	night = n
	Game.progress = n
	Game.save_game()
	stage.night = n
	stage.who = ""
	queue = Data.ENCOUNTERS.filter(func(e): return e["night"] == n)
	idx = 0
	panel.visible = false
	hud.text = ""
	overlay.visible = true
	overlay.modulate.a = 1.0
	end_box.visible = false
	overlay_lbl.visible = true
	overlay_lbl.text = Data.NIGHTS[n]["title"]
	phase = "card"
	var tw := create_tween()
	tw.tween_interval(1.8)
	tw.tween_callback(func():
		overlay.visible = false
		panel.visible = true
		_say(Data.NIGHTS[n]["intro"], _next_encounter))

func _next_encounter() -> void:
	if idx >= queue.size():
		_end_night()
		return
	enc = queue[idx]
	asked = {}
	var times: Array = Data.NIGHTS[night]["times"]
	hud.text = "%s  |  %s" % [Data.NIGHTS[night]["title"], times[mini(idx, times.size() - 1)]]
	stage.who = enc["who"]
	stage.presence = 0.0
	Game.sfx("ding")
	var tw := create_tween()
	tw.tween_property(stage, "presence", 1.0, 0.8)
	tw.tween_callback(func():
		var intro: Array
		if enc.has("back_after"):
			intro = enc["intro_good"] if Game.results.get(enc["back_after"], "") == "good" else enc["intro_other"]
		else:
			intro = enc["intro"]
		_say(intro, _show_options))

func _end_night() -> void:
	stage.who = ""
	var good := 0
	var total := 0
	for e in queue:
		if e.has("right"):
			total += 1
			if Game.results.get(e["id"], "") == "good":
				good += 1
	var ls: Array = ["*Morning light creeps along the platform. %d of %d visitors went home with what they were looking for." % [good, total]]
	_say(ls, func():
		if night < 3:
			start_night(night + 1)
		else:
			_say(Data.FINALE, _show_ending))

func _show_ending() -> void:
	Game.progress = 4
	Game.save_game()
	panel.visible = false
	hud.text = ""
	phase = "end"
	overlay.visible = true
	overlay.modulate.a = 0.0
	overlay_lbl.visible = false
	end_box.visible = true
	for c in end_box.get_children():
		c.queue_free()
	var t1 := Label.new()
	t1.text = "Who did the music box belong to?"
	t1.add_theme_font_size_override("font_size", 40)
	t1.add_theme_color_override("font_color", Game.AMBER)
	t1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	end_box.add_child(t1)
	var t2 := Label.new()
	t2.text = "Elena, Mara's grandmother? Edith, Teodor's wife? The woman in the snow of '62? Or E. Wenzel, who wrote the waltz?\nNobody gives you the answer. Write your guess in the comments."
	t2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	end_box.add_child(t2)
	var t3 := Label.new()
	t3.text = "Lost Property Night Shift, a small game by Orthos.\nCode written with AI assistance (Claude). All art is drawn in code, all sounds are synthesized in code.\nThanks for playing."
	t3.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t3.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t3.add_theme_font_size_override("font_size", 17)
	t3.add_theme_color_override("font_color", Color(1, 1, 1, 0.6))
	end_box.add_child(t3)
	var b1 := Button.new()
	b1.text = "Try our other game: Tidewatch"
	b1.pressed.connect(func(): OS.shell_open(Data.TIDEWATCH_URL))
	end_box.add_child(b1)
	var b2 := Button.new()
	b2.text = "Back to menu"
	b2.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/main_menu.tscn"))
	end_box.add_child(b2)
	create_tween().tween_property(overlay, "modulate:a", 1.0, 1.2)
	b1.grab_focus.call_deferred()

## ---------- Dialog ----------
func _say(ls: Array, then: Callable) -> void:
	lines = ls
	line_i = 0
	after = then
	phase = "talk"
	_clear_opts()
	_show_line()

func _show_line() -> void:
	var l: String = lines[line_i]
	var narr := l.begins_with("*")
	var you := l.begins_with("@")
	if narr or you:
		l = l.substr(1)
	hint_lbl.visible = true
	name_lbl.visible = not narr
	name_lbl.text = "You" if you else Data.VISITOR_NAMES.get(stage.who, "")
	text_lbl.custom_minimum_size.y = 84
	text_lbl.add_theme_color_override("font_color", Color("a9d0e8") if narr else (Game.AMBER.lightened(0.3) if you else Game.PAPER))
	text_lbl.text = l
	text_lbl.visible_ratio = 0.0
	typing = true
	stage.talking = not narr and not you
	if tween:
		tween.kill()
	tween = create_tween()
	tween.tween_property(text_lbl, "visible_ratio", 1.0, maxf(0.3, l.length() * 0.018))
	tween.tween_callback(_typing_done)

func _typing_done() -> void:
	typing = false
	stage.talking = false

func _advance() -> void:
	if phase != "talk":
		return
	if typing:
		if tween:
			tween.kill()
		text_lbl.visible_ratio = 1.0
		_typing_done()
		return
	Game.sfx("click")
	line_i += 1
	if line_i >= lines.size():
		after.call()
	else:
		_show_line()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_advance()
	elif event is InputEventScreenTouch and event.pressed:
		_advance()

func _unhandled_input(event: InputEvent) -> void:
	if phase == "talk" and (event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_select")):
		_advance()
		get_viewport().set_input_as_handled()
	elif phase == "options" and event is InputEventKey and event.pressed and not event.echo:
		var n: int = event.keycode - KEY_1
		if n >= 0 and n < opts.get_child_count():
			(opts.get_child(n) as Button).pressed.emit()

func _clear_opts() -> void:
	for c in opts.get_children():
		opts.remove_child(c)
		c.queue_free()

func _add_opt(label: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = "%d. %s" % [opts.get_child_count() + 1, label]
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size.y = 42
	b.pressed.connect(cb)
	opts.add_child(b)
	return b

func _show_options() -> void:
	phase = "options"
	_clear_opts()
	hint_lbl.visible = false
	name_lbl.visible = true
	name_lbl.text = Data.VISITOR_NAMES.get(stage.who, "")
	text_lbl.text = ""
	text_lbl.custom_minimum_size.y = 0
	text_lbl.visible_ratio = 1.0
	var list: Array = enc["choices"] if enc.has("choices") else enc["asks"]
	for i in list.size():
		if not asked.has(i):
			_add_opt(list[i]["q"], _ask.bind(i))
	if enc.has("right"):
		_add_opt("Search the shelf", _open_shelf)
	else:
		_add_opt("Say good night", _leave_talk)
	(opts.get_child(0) as Button).grab_focus()

func _ask(i: int) -> void:
	Game.sfx("click")
	asked[i] = true
	var list: Array = enc["choices"] if enc.has("choices") else enc["asks"]
	var ls: Array = ["@" + list[i]["q"]]
	ls.append_array(list[i]["a"])
	if list[i].get("clue", false) and (enc.has("choices") or list[i]["q"].contains("music box")):
		pass
	_say(ls, _after_ask.bind(i, list[i].get("clue", false) and enc.has("choices")))

func _after_ask(_i: int, play: bool) -> void:
	_show_options()

func _leave_talk() -> void:
	Game.results[enc["id"]] = "talk"
	Game.save_game()
	_say(enc["bye"], _visitor_leaves)

func _visitor_leaves() -> void:
	phase = "wait"
	_clear_opts()
	Game.sfx("door")
	var tw := create_tween()
	tw.tween_property(stage, "presence", 0.0, 0.7)
	tw.tween_interval(0.4)
	tw.tween_callback(func():
		idx += 1
		_next_encounter())

## ---------- Regal ----------
func _open_shelf() -> void:
	phase = "shelf"
	shelf.visible = true
	hud.visible = false
	Game.sfx("click")
	_select("timer" if sel_id == "" else sel_id)
	(cards[0] as Button).grab_focus()

func _close_shelf() -> void:
	shelf.visible = false
	hud.visible = true
	if phase == "shelf":
		_show_options()

func _select(id: String) -> void:
	if id != sel_id:
		Game.sfx("click")
	sel_id = id
	shown_back = false
	var it: Dictionary = items_by_id[id]
	(sel_view as Control).set("item_id", id)
	sel_view.set("flip", false)
	sel_view.queue_redraw()
	sel_name.text = it["name"]
	sel_tag.text = "Tag: " + it["tag"]
	sel_back.text = ""
	btn_turn.text = "Turn it over"
	btn_wind.visible = id == "musicbox"
	btn_hand.visible = id != "musicbox"

func _turn() -> void:
	shown_back = not shown_back
	sel_view.set("flip", shown_back)
	var it: Dictionary = items_by_id[sel_id]
	if shown_back:
		sel_back.text = Data.musicbox_back(night) if sel_id == "musicbox" else it["back"]
	else:
		sel_back.text = ""
	btn_turn.text = "Turn it back" if shown_back else "Turn it over"

func _wind() -> void:
	Game.audio_ready = true
	var d := Game.play_tune()
	btn_wind.disabled = true
	create_tween().tween_interval(d).finished.connect(func(): btn_wind.disabled = false)

func _hand_over() -> void:
	shelf.visible = false
	hud.visible = true
	var res := "wrong"
	if sel_id == enc["right"]:
		res = "good"
	elif sel_id == enc["decoy"]:
		res = "near"
	Game.results[enc["id"]] = res
	Game.save_game()
	var ls: Array = ["*You hand over the %s." % items_by_id[sel_id]["name"].to_lower()]
	ls.append_array(enc[res])
	_say(ls, _visitor_leaves)
