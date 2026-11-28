extends Control
## Zeichnet ein Fundstück (Icon im Regal oder große Ansicht).
var item_id := ""
var flip := false:
	set(v):
		flip = v
		queue_redraw()

func _init(id := "") -> void:
	item_id = id
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
	if item_id != "":
		var s := minf(size.x, size.y)
		Art.draw_item(self, item_id, Rect2((size - Vector2(s, s)) / 2.0, Vector2(s, s)), flip)
