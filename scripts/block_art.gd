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
