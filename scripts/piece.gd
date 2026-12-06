class_name PuzzlePiece
extends Node2D
## Satu potongan blok buah yang bisa digeser ke papan.

var cells: Array[Vector2i] = []
var color: Color = Color.WHITE
var tex: Texture2D
var color_index := 0
var cell_size := 44.0
var home_scale := 1.0
var home := Vector2.ZERO
var dragging := false
var special := false


func setup(cell_list: Array[Vector2i], ci: int, c: Color, fruit_tex: Texture2D, cs: float) -> void:
	cells = cell_list
	color_index = ci
	color = c
	tex = fruit_tex
	cell_size = cs
	home_scale = 1.0
	scale = Vector2.ONE


func grid_size() -> Vector2i:
	var mx := 0
	var my := 0
	for c in cells:
		mx = maxi(mx, c.x)
		my = maxi(my, c.y)
	return Vector2i(mx + 1, my + 1)


func pixel_size() -> Vector2:
	return Vector2(grid_size()) * cell_size


func contains_point(global_p: Vector2) -> bool:
	var local: Vector2 = (global_p - global_position) / scale.x
	return Rect2(Vector2.ZERO, pixel_size()).has_point(local)


func set_home(pos: Vector2, s: float) -> void:
	home = pos
	home_scale = s
	position = home
	scale = Vector2.ONE * s


func snap_home() -> void:
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(self, "position", home, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "scale", Vector2.ONE * home_scale, 0.12)
	dragging = false


func _process(_delta: float) -> void:
	if special:
		queue_redraw()


func _draw() -> void:
	var t := Time.get_ticks_msec() / 1000.0
	for c in cells:
		var r := Rect2(Vector2(c) * cell_size, Vector2(cell_size, cell_size))
		if special:
			BlockArt.draw_star(self, r, t)
		else:
			BlockArt.draw_block(self, r, color, tex)
