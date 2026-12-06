class_name BlockArt
## Helper gambar blok bertema buah: tile berwarna + ikon buah.

static func draw_block(ci: CanvasItem, rect: Rect2, color: Color, tex: Texture2D, alpha := 1.0) -> void:
	var a := Color(1.0, 1.0, 1.0, alpha)
	# bayangan
	ci.draw_rect(Rect2(rect.position + Vector2(0.0, 3.0), rect.size), Color(0.0, 0.0, 0.0, 0.35 * alpha))
	# tile
	ci.draw_rect(rect, color.darkened(0.60) * a)
	var inner := rect.grow(-2.0)
	ci.draw_rect(inner, color.darkened(0.22) * a)
	# gradasi atas
	ci.draw_rect(Rect2(inner.position, Vector2(inner.size.x, inner.size.y * 0.35)), color.lightened(0.22) * a)
	# buah
	if tex != null:
		var pad := rect.size.x * 0.10
		ci.draw_texture_rect(tex, rect.grow(-pad), false, Color(1.0, 1.0, 1.0, alpha))
	# kilau
	ci.draw_rect(Rect2(inner.position + Vector2(3.0, 3.0), Vector2(inner.size.x - 6.0, 2.0)), Color(1.0, 1.0, 1.0, 0.35 * alpha))


static func draw_star(ci: CanvasItem, rect: Rect2, t: float, alpha := 1.0) -> void:
	var a := Color(1.0, 1.0, 1.0, alpha)
	var pulse := 0.5 + 0.5 * sin(t * 5.0)
	# bayangan
	ci.draw_rect(Rect2(rect.position + Vector2(0.0, 3.0), rect.size), Color(0.0, 0.0, 0.0, 0.35 * alpha))
	# tile emas
	ci.draw_rect(rect, Color(0.48, 0.32, 0.04) * a)
	var inner := rect.grow(-2.0)
	ci.draw_rect(inner, Color(0.95, 0.72, 0.16) * a)
	ci.draw_rect(Rect2(inner.position, Vector2(inner.size.x, inner.size.y * 0.35)), Color(1.0, 0.90, 0.45) * a)
	# bintang berdenyut
	var c := rect.get_center()
	var r := rect.size.x * (0.30 + 0.045 * pulse)
	var pts := PackedVector2Array()
	for i in 10:
		var ang := -PI / 2.0 + float(i) * PI / 5.0
		var rr := r if i % 2 == 0 else r * 0.45
		pts.append(c + Vector2(cos(ang), sin(ang)) * rr)
	ci.draw_colored_polygon(pts, Color(1.0, 1.0, 0.86) * a)
	ci.draw_circle(c, r * 0.16, Color(1.0, 0.92, 0.55, 0.9 * alpha))
	# kilau
	ci.draw_rect(Rect2(inner.position + Vector2(3.0, 3.0), Vector2(inner.size.x - 6.0, 2.0)), Color(1.0, 1.0, 1.0, 0.35 * alpha))
