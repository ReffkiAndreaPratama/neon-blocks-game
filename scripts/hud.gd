class_name BlocksHud
extends CanvasLayer
## UI Neon Blocks: skor, best, combo, dan layar game over.

var score_label: Label
var best_label: Label
var combo_label: Label
var over_root: Control
var over_score: Label
var over_best: Label
var retry_label: Label
var combo_tween: Tween
var pulse_tween: Tween


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()


func _build() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	score_label = _make_label("0", 56, Color("eaffff"), 12)
	score_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	score_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	score_label.offset_top = 30.0
	score_label.offset_bottom = 110.0
	root.add_child(score_label)

	best_label = _make_label("BEST 0", 18, Color("ffd166"), 6)
	best_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	best_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	best_label.offset_top = 112.0
	best_label.offset_bottom = 140.0
	root.add_child(best_label)

	combo_label = _make_label("", 28, Color("22e8ff"), 8)
	combo_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	combo_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	combo_label.offset_top = 156.0
	combo_label.offset_bottom = 196.0
	combo_label.modulate.a = 0.0
	root.add_child(combo_label)

	# ---------- layar game over ----------
	over_root = Control.new()
	over_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	over_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	over_root.visible = false
	root.add_child(over_root)

	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.02, 0.0, 0.05, 0.72)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	over_root.add_child(dim)

	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 10)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	over_root.add_child(box)

	box.add_child(_make_label("GAME OVER", 46, Color("ff2e6e"), 10))
	over_score = _make_label("0", 72, Color.WHITE, 12)
	box.add_child(over_score)
	over_best = _make_label("BEST 0", 20, Color("c9b8ff"), 5)
	box.add_child(over_best)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0.0, 30.0)
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(spacer)

	retry_label = _make_label("TAP TO RETRY", 26, Color.WHITE, 8)
	box.add_child(retry_label)


func _make_label(text: String, size: int, color: Color, outline := 8) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ls := LabelSettings.new()
	ls.font_size = size
	ls.font_color = color
	ls.outline_size = outline
	ls.outline_color = Color(0.03, 0.01, 0.08)
	ls.shadow_size = outline
	ls.shadow_color = Color(0.0, 0.0, 0.0, 0.35)
	ls.shadow_offset = Vector2(0.0, 4.0)
	l.label_settings = ls
	return l


# ------------------------------------------------------------------ public

func set_score(v: int) -> void:
	score_label.text = str(v)


func set_best(v: int) -> void:
	best_label.text = "BEST %d" % v


func show_combo(text: String, big: bool) -> void:
	combo_label.text = text
	combo_label.label_settings.font_color = Color("ffd166") if big else Color("22e8ff")
	combo_label.pivot_offset = combo_label.size * 0.5
	combo_label.scale = Vector2(1.25, 1.25) if big else Vector2.ONE
	combo_label.modulate.a = 1.0
	if combo_tween != null and combo_tween.is_valid():
		combo_tween.kill()
	combo_tween = create_tween()
	combo_tween.set_parallel(true)
	combo_tween.tween_property(combo_label, "scale", Vector2.ONE, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	combo_tween.tween_interval(0.45)
	combo_tween.tween_property(combo_label, "modulate:a", 0.0, 0.35)


func show_game_over(final_score: int, best: int) -> void:
	over_root.visible = true
	over_score.text = str(final_score)
	over_best.text = "BEST %d" % best
	if pulse_tween != null and pulse_tween.is_valid():
		pulse_tween.kill()
	pulse_tween = create_tween().set_loops()
	pulse_tween.tween_property(retry_label, "modulate:a", 0.25, 0.55).set_trans(Tween.TRANS_SINE)
	pulse_tween.tween_property(retry_label, "modulate:a", 1.0, 0.55).set_trans(Tween.TRANS_SINE)


func hide_game_over() -> void:
	over_root.visible = false
	if pulse_tween != null and pulse_tween.is_valid():
		pulse_tween.kill()
	retry_label.modulate.a = 1.0
