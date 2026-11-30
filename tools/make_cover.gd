extends SceneTree
## Zeichnet das itch.io-Titelbild (630x500) im Spielstil. Aufruf (mit Display):
## godot --path . --script res://tools/make_cover.gd --resolution 630x500

class Cover extends Control:
	func _draw() -> void:
		var W := 630.0
		var H := 500.0
		for i in 25:
			draw_rect(Rect2(0, i * 20, W, 21), Color("0d1222").lerp(Color("2a3556"), i / 24.0))
		# Fenster mit Mond
		draw_rect(Rect2(40, 50, 170, 190), Color("0a0e1c"))
		Art.ell(self, Vector2(150, 110), 22, 22, Color("f1e6c8"))
		Art.ell(self, Vector2(158, 105), 20, 20, Color("0a0e1c"))
		for i in 18:
			draw_line(Vector2(48 + fposmod(i * 47.0, 156), 60 + fposmod(i * 71.0, 170)), Vector2(46 + fposmod(i * 47.0, 156), 72 + fposmod(i * 71.0, 170)), Color(0.6, 0.7, 0.9, 0.35), 1.5)
		draw_rect(Rect2(40, 50, 170, 190), Art.INK, false, 5.0)
		draw_line(Vector2(125, 50), Vector2(125, 240), Art.INK, 4.0)
		# Regal rechts
		for r in 3:
			var y := 70.0 + r * 70.0
			draw_rect(Rect2(450, y + 50, 150, 8), Color("3b2a1e"))
			for k in 4:
				var h := 20.0 + float((k * 7 + r * 11) % 5) * 6.0
				draw_rect(Rect2(458 + k * 36, y + 50 - h, 26, h), Color("1c2338").lerp(Color("3a4468"), float((k + r) % 3) / 3.0))
		# Lampenlicht
		for i in 9:
			draw_circle(Vector2(315, 300), 300 - i * 30, Color(0.91, 0.69, 0.29, 0.03))
		# Tresen
		draw_rect(Rect2(0, 395, W, 105), Color("4a3224"))
		draw_rect(Rect2(0, 395, W, 10), Color("6a4630"))
		draw_rect(Rect2(0, 405, W, 4), Color("2a1c14"))
		# Lichtfleck auf dem Tresen
		Art.ell(self, Vector2(315, 402), 170, 14, Color(0.91, 0.69, 0.29, 0.18))
		# Spieluhr (gross)
		Art.ell(self, Vector2(315, 412), 120, 12, Color(0, 0, 0, 0.35))
		Art.draw_item(self, "musicbox", Rect2(190, 215, 250, 250))
		# Musiknoten
		var notes := [Vector2(470, 270), Vector2(495, 232), Vector2(465, 196), Vector2(505, 170)]
		for i in notes.size():
			var p: Vector2 = notes[i]
			var a := 0.85 - i * 0.18
			draw_circle(p, 6, Color(0.91, 0.69, 0.29, a))
			draw_line(p + Vector2(5, 0), p + Vector2(5, -22), Color(0.91, 0.69, 0.29, a), 2.5)
			draw_line(p + Vector2(5, -22), p + Vector2(13, -16), Color(0.91, 0.69, 0.29, a), 2.5)
		# Titel
		var f := ThemeDB.fallback_font
		for line in [["LOST PROPERTY", 62, 40], ["NIGHT SHIFT", 62, 98]]:
			var s: String = line[0]
			var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 46).x
			var x := (W - w) / 2.0
			draw_string(f, Vector2(x + 3, line[2] + 4 + 20), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 46, Color("0a0e1c"))
			draw_string(f, Vector2(x, line[2] + 20), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 46, Art.AMBER)
		var sub := "Three nights. One music box nobody claims."
		var sw := f.get_string_size(sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x
		draw_string(f, Vector2((W - sw) / 2.0, 478), sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Art.PAPER)

func _initialize() -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(630, 500)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var c := Cover.new()
	c.size = Vector2(630, 500)
	vp.add_child(c)
	await create_timer(0.5).timeout
	await process_frame
	vp.get_texture().get_image().save_png("res://media/cover-630x500.png")
	quit()
