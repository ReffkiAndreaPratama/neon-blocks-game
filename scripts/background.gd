class_name FruitBackground
extends Node2D
## Latar wallpaper buah (CC0) yang di-tile, dengan overlay gelap bergradasi.

const W := 480.0
const H := 800.0
const WALLPAPER := preload("res://assets/fruits/wallpaper.png")

var t := 0.0


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _process(delta: float) -> void:
	t += delta
	queue_redraw()


func _draw() -> void:
	var s := 2.0
	var tw := float(WALLPAPER.get_width()) * s
	var th := float(WALLPAPER.get_height()) * s
	var cols := int(ceil(W / tw)) + 1
	var rows := int(ceil(H / th)) + 1
	for y in rows:
		for x in cols:
			draw_texture_rect(WALLPAPER, Rect2(float(x) * tw, float(y) * th, tw, th), false)

	# overlay gelap supaya papan terbaca
	draw_rect(Rect2(0.0, 0.0, W, H), Color(0.03, 0.01, 0.07, 0.70))
	var bands := 24
	for i in bands:
		var f := float(i) / float(bands)
		draw_rect(Rect2(0.0, H * f, W, H / float(bands) + 1.0), Color(0.02, 0.0, 0.05, 0.10 + 0.30 * f))
