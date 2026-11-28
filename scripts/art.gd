class_name Art
## Alle Grafik wird im Code gezeichnet (selbst gebaut, keine externen Bilder).

const INK := Color("1b1620")
const PAPER := Color("f1e6c8")
const AMBER := Color("e8b04a")

static func ell(ci: CanvasItem, c: Vector2, rx: float, ry: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 28:
		var a := TAU * i / 28.0
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	ci.draw_colored_polygon(pts, col)

static func rr(ci: CanvasItem, r: Rect2, col: Color, outline := true) -> void:
	ci.draw_rect(r, col)
	if outline:
		ci.draw_rect(r, INK, false, 2.0)

static func ring(ci: CanvasItem, c: Vector2, r: float, col: Color, w := 3.0) -> void:
	ci.draw_arc(c, r, 0, TAU, 32, col, w)

## Zeichnet ein Fundstück im 100x100-Raum, skaliert in rect. flip spiegelt (Rückseite).
static func draw_item(ci: CanvasItem, id: String, rect: Rect2, flip := false) -> void:
	var sx := rect.size.x / 100.0
	var sy := rect.size.y / 100.0
	if flip:
		ci.draw_set_transform(rect.position + Vector2(rect.size.x, 0), 0, Vector2(-sx, sy))
	else:
		ci.draw_set_transform(rect.position, 0, Vector2(sx, sy))
	match id:
		"timer": _timer(ci)
		"pocketwatch": _pocketwatch(ci)
		"scarf_blue": _scarf(ci, Color("3d62a8"), Color("f1e6c8"), true)
		"scarf_red": _scarf(ci, Color("b83b3b"), Color("e8b04a"), false)
		"teddy": _teddy(ci)
		"rabbit": _rabbit(ci)
		"thermos": _thermos(ci)
		"lunchbox": _lunchbox(ci)
		"lantern": _lantern(ci)
		"harmonica": _harmonica(ci, flip)
		"violin": _violin(ci)
		"hat": _hat(ci)
		"cap": _cap(ci)
		"umbrella": _umbrella(ci)
		"glasses": _glasses(ci)
		"key": _key(ci)
		"glove": _glove(ci)
		"book": _book(ci)
		"camera": _camera(ci)
		"musicbox": _musicbox(ci)
	ci.draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)

static func _timer(ci: CanvasItem) -> void:
	rr(ci, Rect2(42, 8, 16, 10), Color("8a2f22"))
	ell(ci, Vector2(50, 54), 38, 36, INK)
	ell(ci, Vector2(50, 54), 35, 33, Color("d9553f"))
	ell(ci, Vector2(50, 54), 27, 25, PAPER)
	for i in 12:
		var a := TAU * i / 12.0
		ci.draw_line(Vector2(50, 54) + Vector2(cos(a), sin(a)) * 21, Vector2(50, 54) + Vector2(cos(a), sin(a)) * 25, INK, 2.0)
	ci.draw_line(Vector2(50, 54), Vector2(62, 44), INK, 3.0)
	ci.draw_circle(Vector2(50, 54), 3, INK)

static func _pocketwatch(ci: CanvasItem) -> void:
	ring(ci, Vector2(50, 14), 8, Color("c79a2e"), 4.0)
	rr(ci, Rect2(45, 18, 10, 8), Color("c79a2e"))
	ell(ci, Vector2(50, 58), 36, 36, INK)
	ell(ci, Vector2(50, 58), 33, 33, Color("d8b04a"))
	ell(ci, Vector2(50, 58), 26, 26, PAPER)
	for i in 12:
		var a := TAU * i / 12.0
		ci.draw_circle(Vector2(50, 58) + Vector2(cos(a), sin(a)) * 21, 1.8, INK)
	ci.draw_line(Vector2(50, 58), Vector2(50, 42), INK, 3.0)
	ci.draw_line(Vector2(50, 58), Vector2(61, 63), INK, 2.5)

static func _scarf(ci: CanvasItem, base: Color, stripe: Color, short_end: bool) -> void:
	var pts := PackedVector2Array([Vector2(8, 30), Vector2(80, 22), Vector2(90, 46), Vector2(20, 56)])
	ci.draw_colored_polygon(pts, base)
	for i in 5:
		var x := 22.0 + i * 13.0
		ci.draw_line(Vector2(x, 26 - i * 0.6 + 1), Vector2(x + 7, 52 - i * 0.6), stripe, 3.5)
	ci.draw_polyline(PackedVector2Array([Vector2(8, 30), Vector2(80, 22), Vector2(90, 46), Vector2(20, 56), Vector2(8, 30)]), INK, 2.0)
	var h1 := 32.0
	var h2 := 22.0 if short_end else 32.0
	var p1 := PackedVector2Array([Vector2(20, 54), Vector2(40, 52), Vector2(44, 52 + h1), Vector2(24, 54 + h1)])
	ci.draw_colored_polygon(p1, base)
	ci.draw_polyline(p1, INK, 2.0)
	var p2 := PackedVector2Array([Vector2(62, 46), Vector2(82, 44), Vector2(84, 44 + h2 + 6), Vector2(66, 46 + h2 + 6)])
	ci.draw_colored_polygon(p2, base)
	ci.draw_polyline(p2, INK, 2.0)
	for k in 3:
		ci.draw_line(Vector2(66 + k * 6, 46 + h2 + 6), Vector2(66 + k * 6, 52 + h2 + 6), stripe, 2.0)
		ci.draw_line(Vector2(26 + k * 6, 54 + h1), Vector2(26 + k * 6, 60 + h1), stripe, 2.0)

static func _teddy(ci: CanvasItem) -> void:
	var br := Color("9a6b3c")
	ell(ci, Vector2(26, 62), 9, 9, INK); ell(ci, Vector2(26, 62), 8, 8, br)
	ell(ci, Vector2(74, 62), 9, 9, INK); ell(ci, Vector2(74, 62), 8, 8, Color("b78a58"))
	ell(ci, Vector2(50, 70), 26, 24, INK); ell(ci, Vector2(50, 70), 24, 22, br)
	ell(ci, Vector2(36, 90), 9, 6, br); ell(ci, Vector2(64, 90), 9, 6, br)
	ell(ci, Vector2(30, 20), 10, 10, INK); ell(ci, Vector2(30, 20), 8, 8, br)
	ell(ci, Vector2(70, 20), 10, 10, INK); ell(ci, Vector2(70, 20), 8, 8, br)
	ell(ci, Vector2(50, 38), 25, 22, INK); ell(ci, Vector2(50, 38), 23, 20, br)
	ell(ci, Vector2(50, 46), 11, 8, Color("d8b890"))
	ci.draw_circle(Vector2(50, 43), 3, INK)
	ci.draw_circle(Vector2(38, 32), 5, Color("2b2b55"))
	ci.draw_circle(Vector2(36.5, 31), 1, PAPER); ci.draw_circle(Vector2(39.5, 31), 1, PAPER)
	ci.draw_line(Vector2(59, 29), Vector2(67, 35), INK, 2.0); ci.draw_line(Vector2(59, 35), Vector2(67, 29), INK, 2.0)

static func _rabbit(ci: CanvasItem) -> void:
	var g := Color("a8a8b4")
	ell(ci, Vector2(36, 18), 8, 20, INK); ell(ci, Vector2(36, 18), 6, 18, g)
	ell(ci, Vector2(64, 18), 8, 20, INK); ell(ci, Vector2(64, 18), 6, 18, g)
	ell(ci, Vector2(50, 74), 24, 22, INK); ell(ci, Vector2(50, 74), 22, 20, g)
	ell(ci, Vector2(50, 46), 22, 20, INK); ell(ci, Vector2(50, 46), 20, 18, g)
	ell(ci, Vector2(36, 44), 5, 5, INK); ell(ci, Vector2(64, 44), 5, 5, INK)
	ci.draw_circle(Vector2(36, 44), 3, Color("2b2b55")); ci.draw_circle(Vector2(64, 44), 3, Color("2b2b55"))
	ell(ci, Vector2(50, 54), 4, 3, Color("d98a9a"))

static func _thermos(ci: CanvasItem) -> void:
	rr(ci, Rect2(34, 22, 32, 66), Color("3f8a55"))
	rr(ci, Rect2(32, 8, 36, 16), Color("2b5e3a"))
	ci.draw_line(Vector2(34, 50), Vector2(66, 50), INK, 2.0)
	ci.draw_line(Vector2(34, 74), Vector2(66, 74), INK, 2.0)
	ci.draw_line(Vector2(40, 30), Vector2(40, 46), Color("7fc294"), 3.0)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(34, 60), Vector2(38, 64), Vector2(34, 68)]), Color("2b5e3a"))

static func _lunchbox(ci: CanvasItem) -> void:
	ci.draw_arc(Vector2(50, 36), 16, PI, TAU, 16, INK, 4.0)
	rr(ci, Rect2(14, 36, 72, 44), Color("3f8a55"))
	ci.draw_line(Vector2(14, 52), Vector2(86, 52), INK, 2.0)
	rr(ci, Rect2(44, 48, 12, 10), Color("c8c8c8"))

static func _lantern(ci: CanvasItem) -> void:
	ci.draw_arc(Vector2(50, 22), 20, PI, TAU, 16, INK, 4.0)
	rr(ci, Rect2(30, 22, 40, 8), INK)
	rr(ci, Rect2(32, 30, 36, 46), Color("f2c14e"))
	ell(ci, Vector2(50, 54), 8, 12, Color("fff2b0"))
	ci.draw_line(Vector2(50, 30), Vector2(50, 76), INK, 2.0)
	rr(ci, Rect2(28, 76, 44, 10), INK)

static func _harmonica(ci: CanvasItem, flip: bool) -> void:
	rr(ci, Rect2(12, 36, 76, 28), Color("b9c2cc"))
	if not flip:
		for i in 10:
			ci.draw_rect(Rect2(17 + i * 7, 44, 4, 12), INK)
		ci.draw_line(Vector2(12, 38), Vector2(88, 38), PAPER, 2.0)
	else:
		ell(ci, Vector2(50, 50), 9, 9, Color("f2e08a"))
		ell(ci, Vector2(54, 48), 8, 8, Color("b9c2cc"))

static func _violin(ci: CanvasItem) -> void:
	var w := Color("a65b2a")
	rr(ci, Rect2(46, 6, 8, 40), Color("3b2a1e"))
	ell(ci, Vector2(50, 66), 24, 18, INK); ell(ci, Vector2(50, 66), 22, 16, w)
	ell(ci, Vector2(50, 46), 17, 13, INK); ell(ci, Vector2(50, 46), 15, 11, w)
	ci.draw_rect(Rect2(44, 52, 12, 10), w)
	ci.draw_line(Vector2(40, 66), Vector2(40, 74), INK, 2.0); ci.draw_line(Vector2(60, 66), Vector2(60, 74), INK, 2.0)
	ci.draw_line(Vector2(50, 10), Vector2(50, 82), PAPER, 1.5)
	ci.draw_line(Vector2(14, 90), Vector2(86, 30), Color("5a3a22"), 2.0)

static func _hat(ci: CanvasItem) -> void:
	var g := Color("8a8f98")
	ell(ci, Vector2(50, 66), 42, 12, INK); ell(ci, Vector2(50, 65), 40, 10, g)
	rr(ci, Rect2(26, 24, 48, 42), g)
	ell(ci, Vector2(50, 24), 24, 7, Color("a2a7b0"))
	ci.draw_rect(Rect2(26, 52, 48, 10), Color("3b3d46"))
	ci.draw_colored_polygon(PackedVector2Array([Vector2(66, 54), Vector2(84, 28), Vector2(78, 52)]), Color("b0703a"))
	ci.draw_polyline(PackedVector2Array([Vector2(66, 54), Vector2(84, 28), Vector2(78, 52)]), INK, 1.5)

static func _cap(ci: CanvasItem) -> void:
	var c := Color("5d6e4e")
	ell(ci, Vector2(46, 54), 34, 24, INK); ell(ci, Vector2(46, 53), 32, 22, c)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(60, 62), Vector2(94, 66), Vector2(88, 74), Vector2(56, 72)]), Color("3e4a34"))
	ci.draw_circle(Vector2(46, 34), 3, Color("3e4a34"))
	ci.draw_line(Vector2(20, 54), Vector2(72, 54), INK, 1.5)

static func _umbrella(ci: CanvasItem) -> void:
	var pts := PackedVector2Array()
	for i in 17:
		var a := PI + PI * i / 16.0
		pts.append(Vector2(50 + cos(a) * 42, 52 + sin(a) * 38))
	ci.draw_colored_polygon(pts, Color("b83b3b"))
	ci.draw_line(Vector2(50, 14), Vector2(50, 52), Color("8a2a2a"), 2.0)
	ci.draw_line(Vector2(30, 52), Vector2(34, 36), Color("8a2a2a"), 2.0)
	ci.draw_line(Vector2(70, 52), Vector2(66, 36), Color("8a2a2a"), 2.0)
	ci.draw_polyline(pts, INK, 2.0)
	ci.draw_line(Vector2(50, 52), Vector2(50, 86), INK, 4.0)
	ci.draw_arc(Vector2(58, 86), 8, PI, PI * 0.0 + 2.6 * PI * 0.5 + 0.3, 12, INK, 4.0)

static func _glasses(ci: CanvasItem) -> void:
	ring(ci, Vector2(30, 52), 16, INK, 4.0); ring(ci, Vector2(70, 52), 16, INK, 4.0)
	ell(ci, Vector2(30, 52), 14, 14, Color(0.7, 0.85, 1.0, 0.25)); ell(ci, Vector2(70, 52), 14, 14, Color(0.7, 0.85, 1.0, 0.25))
	ci.draw_arc(Vector2(50, 50), 6, PI, TAU, 8, INK, 3.0)
	ci.draw_line(Vector2(14, 48), Vector2(6, 40), INK, 3.0); ci.draw_line(Vector2(86, 48), Vector2(94, 40), INK, 3.0)

static func _key(ci: CanvasItem) -> void:
	var b := Color("c79a2e")
	ring(ci, Vector2(26, 38), 16, INK, 10.0); ring(ci, Vector2(26, 38), 16, b, 6.0)
	ci.draw_line(Vector2(40, 48), Vector2(86, 84), INK, 9.0); ci.draw_line(Vector2(40, 48), Vector2(86, 84), b, 5.0)
	ci.draw_line(Vector2(74, 74), Vector2(66, 86), INK, 7.0); ci.draw_line(Vector2(74, 74), Vector2(66, 86), b, 4.0)
	ci.draw_line(Vector2(82, 80), Vector2(76, 90), INK, 7.0); ci.draw_line(Vector2(82, 80), Vector2(76, 90), b, 4.0)

static func _glove(ci: CanvasItem) -> void:
	var l := Color("7a4a2a")
	rr(ci, Rect2(30, 52, 40, 40), l)
	rr(ci, Rect2(30, 84, 40, 10), Color("5a3520"))
	for i in 4:
		rr(ci, Rect2(30 + i * 10, 14 + abs(i - 1.5) * 4, 9, 40), l)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(30, 66), Vector2(10, 52), Vector2(16, 44), Vector2(34, 54)]), l)
	ci.draw_polyline(PackedVector2Array([Vector2(30, 66), Vector2(10, 52), Vector2(16, 44), Vector2(34, 54)]), INK, 2.0)

static func _book(ci: CanvasItem) -> void:
	rr(ci, Rect2(20, 12, 60, 78), Color("2f5a73"))
	rr(ci, Rect2(20, 12, 10, 78), Color("1f3c4d"))
	rr(ci, Rect2(38, 26, 34, 20), PAPER)
	ci.draw_line(Vector2(42, 34), Vector2(68, 34), INK, 2.0); ci.draw_line(Vector2(42, 40), Vector2(62, 40), INK, 2.0)
	ci.draw_line(Vector2(70, 12), Vector2(70, 40), AMBER, 4.0)

static func _camera(ci: CanvasItem) -> void:
	rr(ci, Rect2(14, 34, 72, 46), Color("4a4f59"))
	rr(ci, Rect2(24, 26, 20, 10), Color("c8c8c8"))
	ell(ci, Vector2(50, 58), 17, 17, INK); ell(ci, Vector2(50, 58), 13, 13, Color("5b86b0"))
	ci.draw_circle(Vector2(46, 54), 4, Color(1, 1, 1, 0.5))
	rr(ci, Rect2(68, 40, 12, 8), Color("e8b04a"))

static func _musicbox(ci: CanvasItem) -> void:
	var w := Color("7a4a2a")
	rr(ci, Rect2(12, 46, 76, 40), w)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(12, 46), Vector2(20, 24), Vector2(80, 24), Vector2(88, 46)]), Color("8f5a34"))
	ci.draw_polyline(PackedVector2Array([Vector2(12, 46), Vector2(20, 24), Vector2(80, 24), Vector2(88, 46)]), INK, 2.0)
	ci.draw_rect(Rect2(20, 54, 60, 24), Color("5a3520"), false, 2.0)
	ell(ci, Vector2(50, 66), 7, 7, Color("d8b04a"))
	ci.draw_line(Vector2(50, 66), Vector2(50, 58), INK, 2.0)
	ci.draw_line(Vector2(88, 66), Vector2(96, 60), Color("d8b04a"), 4.0)
	ci.draw_circle(Vector2(96, 58), 3, Color("d8b04a"))

## ---- Besucher (400x400-Raum) ----
const LOOKS := {
	"mara": {"skin": "e0b090", "hair": "2a1c1c", "coat": "3f7a5a", "style": "bob"},
	"teodor": {"skin": "d8aa88", "hair": "e8e8e8", "coat": "5a5f6a", "style": "white", "glasses": true},
	"ines": {"skin": "e8bf9c", "hair": "6a3a1a", "coat": "e0b020", "style": "pigtails", "small": true},
	"kuno": {"skin": "c89870", "hair": "3a2a1a", "coat": "e0742a", "style": "cap"},
	"pia": {"skin": "b8825a", "hair": "2a1a2a", "coat": "7a4a9a", "style": "beanie"},
	"bram": {"skin": "d8a080", "hair": "d0d0d0", "coat": "6a4a30", "style": "bald", "beard": true},
}

static func draw_visitor(ci: CanvasItem, id: String, t: float, talking: bool, origin: Vector2, sc: float) -> void:
	var L: Dictionary = LOOKS.get(id, LOOKS["mara"])
	var skin := Color(L["skin"]); var hair := Color(L["hair"]); var coat := Color(L["coat"])
	var small: bool = L.get("small", false)
	var bob := sin(t * 1.6) * 2.5
	if small:
		ci.draw_set_transform(origin + Vector2(40, 90) * sc, 0, Vector2(sc, sc) * 0.78)
	else:
		ci.draw_set_transform(origin, 0, Vector2(sc, sc))
	var y := bob
	ell(ci, Vector2(200, 400 + y), 140, 120, INK); ell(ci, Vector2(200, 400 + y), 136, 116, coat)
	ci.draw_rect(Rect2(172, 250 + y, 56, 50), skin)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(172, 290 + y), Vector2(200, 330 + y), Vector2(228, 290 + y), Vector2(228, 300 + y), Vector2(200, 345 + y), Vector2(172, 300 + y)]), coat.darkened(0.3))
	var st: String = L["style"]
	if st == "pigtails":
		ell(ci, Vector2(122, 230 + y), 20, 26, hair); ell(ci, Vector2(278, 230 + y), 20, 26, hair)
	if st == "white" or st == "bob":
		ell(ci, Vector2(200, 215 + y), 72, 80, hair)
	ell(ci, Vector2(200, 190 + y), 62, 72, INK); ell(ci, Vector2(200, 190 + y), 59, 69, skin)
	if st == "hood":
		pass
	match st:
		"bob":
			ci.draw_colored_polygon(PackedVector2Array([Vector2(138, 200 + y), Vector2(145, 130 + y), Vector2(200, 110 + y), Vector2(255, 130 + y), Vector2(262, 200 + y), Vector2(246, 160 + y), Vector2(200, 140 + y), Vector2(154, 160 + y)]), hair)
		"white":
			ci.draw_colored_polygon(PackedVector2Array([Vector2(140, 180 + y), Vector2(150, 125 + y), Vector2(200, 112 + y), Vector2(250, 125 + y), Vector2(260, 180 + y), Vector2(244, 150 + y), Vector2(200, 138 + y), Vector2(156, 150 + y)]), hair)
		"pigtails", "beanie":
			ci.draw_colored_polygon(PackedVector2Array([Vector2(141, 175 + y), Vector2(150, 128 + y), Vector2(200, 116 + y), Vector2(250, 128 + y), Vector2(259, 175 + y), Vector2(240, 150 + y), Vector2(200, 142 + y), Vector2(160, 150 + y)]), hair)
		"cap":
			ci.draw_colored_polygon(PackedVector2Array([Vector2(136, 160 + y), Vector2(150, 108 + y), Vector2(200, 96 + y), Vector2(250, 108 + y), Vector2(264, 160 + y), Vector2(200, 150 + y)]), Color("2a3a5a"))
			ci.draw_rect(Rect2(150, 150 + y, 140, 10), INK)
		"bald":
			ci.draw_arc(Vector2(200, 190 + y), 60, PI * 1.05, PI * 1.95, 16, Color(1, 1, 1, 0.18), 6.0)
	if st == "beanie":
		ell(ci, Vector2(200, 130 + y), 62, 30, Color("c8403a"))
		ci.draw_rect(Rect2(140, 140 + y, 120, 14), Color("8a2a28"))
		ci.draw_circle(Vector2(200, 96 + y), 9, PAPER)
	if L.get("beard", false):
		ci.draw_colored_polygon(PackedVector2Array([Vector2(146, 205 + y), Vector2(200, 240 + y), Vector2(254, 205 + y), Vector2(246, 250 + y), Vector2(200, 268 + y), Vector2(154, 250 + y)]), hair)
	# Gesicht
	var blink := fmod(t, 4.0) > 3.85
	var ey := 188.0 + y
	if blink:
		ci.draw_line(Vector2(172, ey), Vector2(186, ey), INK, 3.0); ci.draw_line(Vector2(214, ey), Vector2(228, ey), INK, 3.0)
	else:
		ci.draw_circle(Vector2(179, ey), 5, INK); ci.draw_circle(Vector2(221, ey), 5, INK)
	if L.get("glasses", false):
		ring(ci, Vector2(179, ey), 14, INK, 3.0); ring(ci, Vector2(221, ey), 14, INK, 3.0)
		ci.draw_line(Vector2(193, ey), Vector2(207, ey), INK, 3.0)
	ci.draw_line(Vector2(168, ey - 18), Vector2(190, ey - 20), hair if st != "bald" else INK, 3.0)
	ci.draw_line(Vector2(210, ey - 20), Vector2(232, ey - 18), hair if st != "bald" else INK, 3.0)
	if talking and int(t * 9.0) % 2 == 0:
		ell(ci, Vector2(200, 226 + y), 10, 7, INK)
	else:
		ci.draw_arc(Vector2(200, 218 + y), 14, 0.35, PI - 0.35, 10, INK, 3.0)
	ci.draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
