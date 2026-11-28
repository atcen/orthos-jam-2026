extends Control
## Hintergrund (Bahnhofs-Fundbüro bei Nacht) und Besucher-Porträt.
var who := ""
var presence := 0.0      # 0..1 Ein-/Ausblenden
var talking := false
var night := 1
var _t := 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(delta: float) -> void:
	_t += delta
	queue_redraw()

func _draw() -> void:
	var W := size.x
	var H := size.y
	# Wand
	for i in 12:
		draw_rect(Rect2(0, i * 40, W, 41), Color("141b2d").lerp(Color("2a3556"), i / 11.0))
	# Fenster mit Regen oder Schnee
	draw_rect(Rect2(70, 60, 300, 220), Color("0c1020"))
	for i in 24:
		var x := fposmod(i * 37.0 + _t * (60.0 if night < 3 else 15.0), 296.0)
		var y := fposmod(i * 53.0 + _t * (260.0 if night < 3 else 40.0), 216.0)
		if night < 3:
			draw_line(Vector2(72 + x, 62 + y), Vector2(70 + x, 74 + y), Color(0.6, 0.7, 0.9, 0.5), 1.5)
		else:
			draw_circle(Vector2(72 + x + sin(_t + i) * 6, 62 + y), 2.2, Color(1, 1, 1, 0.8))
	draw_rect(Rect2(70, 60, 300, 220), Art.INK, false, 6.0)
	draw_line(Vector2(220, 60), Vector2(220, 280), Art.INK, 4.0)
	# Regal rechts
	for r in 3:
		var y := 90.0 + r * 85.0
		draw_rect(Rect2(930, y + 60, 280, 10), Color("3b2a1e"))
		for k in 5:
			var h := 24.0 + float((k * 7 + r * 11) % 5) * 7.0
			draw_rect(Rect2(945 + k * 52, y + 60 - h, 36, h), Color("1c2338").lerp(Color("3a4468"), float((k + r) % 3) / 3.0))
	# Lampenlicht
	for i in 6:
		draw_circle(Vector2(640, 40), 340 - i * 45, Color(0.91, 0.69, 0.29, 0.025))
	# Besucher
	if who != "" and presence > 0.0:
		var sc := 1.08
		var off := Vector2(W / 2.0 - 200.0 * sc, 10.0 + (1.0 - presence) * 40.0)
		draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
		Art.draw_visitor(self, who, _t, talking, off, sc)
		draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	# Tresen
	draw_rect(Rect2(0, 432, W, H - 432), Color("4a3224"))
	draw_rect(Rect2(0, 432, W, 12), Color("6a4630"))
	draw_rect(Rect2(0, 444, W, 4), Color("2a1c14"))
