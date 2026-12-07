extends Node2D
## Neon Blocks - puzzle blok buah bertema neon.
## Geser potongan buah ke grid 8x8; baris/kolom penuh akan meledak.

const COLS := 8
const ROWS := 8
const CELL := 44.0
const BOARD_ORIGIN := Vector2(64.0, 236.0)
const TRAY_XS := [96.0, 240.0, 384.0]
const TRAY_Y := 664.0
const SAVE_PATH := "user://neon_blocks.cfg"
const CLEAR_TIME := 0.4
const HOLD_RECT := Rect2(20.0, 736.0, 150.0, 48.0)
const MUTE_RECT := Rect2(412.0, 736.0, 52.0, 48.0)

const BackgroundScript := preload("res://scripts/background.gd")
const PieceScript := preload("res://scripts/piece.gd")
const HudScript := preload("res://scripts/hud.gd")
const SfxScript := preload("res://scripts/sfx.gd")

const COLORS: Array[Color] = [
	Color("ff5a6e"), Color("ffd166"), Color("ff2bd6"),
	Color("c08a5a"), Color("b22bff"), Color("ff4d7d"),
	Color("ffb347"), Color("8d5cff"),
]

const FRUITS: Array[Texture2D] = [
	preload("res://assets/fruits/apple1.png"),
	preload("res://assets/fruits/banana1.png"),
	preload("res://assets/fruits/cherry_1.png"),
	preload("res://assets/fruits/coconut.png"),
	preload("res://assets/fruits/grape.png"),
	preload("res://assets/fruits/strawberry.png"),
	preload("res://assets/fruits/pineapple_0.png"),
	preload("res://assets/fruits/blackberry_0.png"),
]

const SHAPES: Array = [
	["X"],
	["XX"], ["X", "X"],
	["XXX"], ["X", "X", "X"],
	["XXXX"], ["X", "X", "X", "X"],
	["XX", "XX"],
	["XXX", "XXX"], ["XX", "XX", "XX"],
	["X.", "XX"], [".X", "XX"], ["XX", "X."], ["XX", ".X"],
	["X..", "XXX"], ["XXX", "X.."], ["..X", "XXX"], ["XXX", "..X"],
	["XXX", ".X."], [".X.", "XXX"],
	["XX.", ".XX"], [".XX", "XX."],
	["X.", "XX", "X."], [".X", "XX", ".X"],
]

enum State { TITLE, PLAYING, OVER }

var board: Array = []
var pieces: Array = []
var score := 0
var best := 0
var combo := 0
var state: State = State.TITLE
var clearing: Array = []
var rng := RandomNumberGenerator.new()
var hud
var sfx
var dragging_piece = null
var drag_grab := Vector2.ZERO
var drag_lift := 0.0
var preview_cells: Array[Vector2i] = []
var preview_valid := false
var time := 0.0
var demo := false
var demo_timer := 0.0

var held_cells: Array[Vector2i] = []
var held_ci := -1
var hold_used := false
var spawn_count := 0
var muted := false
var particles: Array = []
var shake := 0.0
var flash: Array = []


func _ready() -> void:
	rng.randomize()
	demo = "--demo" in OS.get_cmdline_user_args()
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_load_cfg()

	var bg = BackgroundScript.new()
	add_child(bg)

	hud = HudScript.new()
	add_child(hud)

	sfx = SfxScript.new()
	add_child(sfx)
	sfx.set_muted(muted)

	hud.set_best(best)
	_reset_board()
	hud.set_score(0)
	hud.show_title(best)
	state = State.TITLE
	if demo:
		_start_game()


func _process(delta: float) -> void:
	time += delta
	var i := clearing.size() - 1
	while i >= 0:
		clearing[i].t += delta
		if clearing[i].t >= CLEAR_TIME:
			clearing.remove_at(i)
		i -= 1
	i = particles.size() - 1
	while i >= 0:
		var pt: Dictionary = particles[i]
		pt.life -= delta
		if pt.life <= 0.0:
			particles.remove_at(i)
		else:
			pt.vel += Vector2(0.0, 320.0) * delta
			pt.pos += pt.vel * delta
		i -= 1
	i = flash.size() - 1
	while i >= 0:
		var fl: Dictionary = flash[i]
		fl.t += delta
		if fl.t >= 0.22:
			flash.remove_at(i)
		i -= 1
	shake = maxf(0.0, shake - delta * 26.0)
	if demo:
		_demo_tick(delta)
	queue_redraw()


func _demo_tick(delta: float) -> void:
	demo_timer -= delta
	if demo_timer > 0.0:
		return
	if state == State.OVER:
		demo_timer = 1.2
		_restart()
		return
	demo_timer = 0.18
	if pieces.is_empty():
		return
	var p = pieces[rng.randi() % pieces.size()]
	var spots: Array[Vector2i] = []
	for y in ROWS:
		for x in COLS:
			if _can_place(p.cells, Vector2i(x, y)):
				spots.append(Vector2i(x, y))
	if spots.is_empty():
		return
	_place(p, spots[rng.randi() % spots.size()])
	if rng.randf() < 0.04:
		_do_hold()


# ------------------------------------------------------------------ papan

func _reset_board() -> void:
	board.clear()
	for y in ROWS:
		var row: Array[int] = []
		for x in COLS:
			row.append(-1)
		board.append(row)


func _can_place(cells: Array[Vector2i], at: Vector2i) -> bool:
	for c in cells:
		var g := at + c
		if g.x < 0 or g.y < 0 or g.x >= COLS or g.y >= ROWS:
			return false
		if board[g.y][g.x] != -1:
			return false
	return true


func _has_spot(cells: Array[Vector2i]) -> bool:
	for y in ROWS:
		for x in COLS:
			if _can_place(cells, Vector2i(x, y)):
				return true
	return false


func _board_empty() -> bool:
	for y in ROWS:
		for x in COLS:
			if board[y][x] != -1:
				return false
	return true


func _clear_lines() -> int:
	var full_rows: Array[int] = []
	var full_cols: Array[int] = []
	for y in ROWS:
		var full := true
		for x in COLS:
			if board[y][x] == -1:
				full = false
				break
		if full:
			full_rows.append(y)
	for x in COLS:
		var full := true
		for y in ROWS:
			if board[y][x] == -1:
				full = false
				break
		if full:
			full_cols.append(x)
	var lines := full_rows.size() + full_cols.size()
	if lines == 0:
		return 0
	for y in full_rows:
		for x in COLS:
			var v: int = board[y][x]
			clearing.append({"cell": Vector2i(x, y), "color": v, "t": 0.0})
			_burst(BOARD_ORIGIN + (Vector2(x, y) + Vector2(0.5, 0.5)) * CELL, COLORS[v])
			board[y][x] = -1
	for x in full_cols:
		for y in ROWS:
			if board[y][x] != -1:
				var v: int = board[y][x]
				clearing.append({"cell": Vector2i(x, y), "color": v, "t": 0.0})
				_burst(BOARD_ORIGIN + (Vector2(x, y) + Vector2(0.5, 0.5)) * CELL, COLORS[v])
				board[y][x] = -1
	return lines


func _blast(at: Vector2i) -> int:
	var n := 0
	for x in COLS:
		var v: int = board[at.y][x]
		if v != -1:
			clearing.append({"cell": Vector2i(x, at.y), "color": v, "t": 0.0})
			_burst(BOARD_ORIGIN + (Vector2(x, at.y) + Vector2(0.5, 0.5)) * CELL, COLORS[v])
			board[at.y][x] = -1
			n += 1
	for y in ROWS:
		if y == at.y:
			continue
		var v: int = board[y][at.x]
		if v != -1:
			clearing.append({"cell": Vector2i(at.x, y), "color": v, "t": 0.0})
			_burst(BOARD_ORIGIN + (Vector2(at.x, y) + Vector2(0.5, 0.5)) * CELL, COLORS[v])
			board[y][at.x] = -1
			n += 1
	return n


# ------------------------------------------------------------------ potongan

func _parse_shape(lines: Array) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for y in lines.size():
		var line: String = lines[y]
		for x in line.length():
			if line[x] == "X":
				cells.append(Vector2i(x, y))
	return cells


func _random_cells() -> Array[Vector2i]:
	var shape: Array = SHAPES[rng.randi() % SHAPES.size()]
	return _parse_shape(shape)


func _star_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = [Vector2i.ZERO]
	return cells


func _spawn_one(slot: int, cells: Array[Vector2i], ci: int, special := false) -> void:
	var p = PieceScript.new()
	p.setup(cells, ci, COLORS[ci], FRUITS[ci], CELL)
	p.special = special
	add_child(p)
	var sz: Vector2 = p.pixel_size()
	var s := minf(1.0, minf(132.0 / sz.x, 92.0 / sz.y))
	p.set_home(Vector2(TRAY_XS[slot] - sz.x * s * 0.5, TRAY_Y - sz.y * s * 0.5), s)
	pieces.insert(slot, p)


func _spawn_tray() -> void:
	hold_used = false
	for i in 3:
		spawn_count += 1
		if spawn_count % 9 == 0:
			_spawn_one(i, _star_cells(), 0, true)
		else:
			_spawn_one(i, _random_cells(), rng.randi() % COLORS.size())


func _do_hold() -> void:
	if hold_used or pieces.is_empty() or state != State.PLAYING:
		return
	var p = pieces[0]
	for q in pieces:
		if q.home.x < p.home.x:
			p = q
	if p.special:
		return
	hold_used = true
	var cur_cells: Array[Vector2i] = p.cells
	var cur_ci: int = p.color_index
	var slot: int = pieces.find(p)
	pieces.remove_at(slot)
	p.queue_free()
	if held_ci == -1:
		held_cells = cur_cells
		held_ci = cur_ci
		spawn_count += 1
		_spawn_one(slot, _random_cells(), rng.randi() % COLORS.size())
	else:
		var old_cells := held_cells
		var old_ci := held_ci
		held_cells = cur_cells
		held_ci = cur_ci
		_spawn_one(slot, old_cells, old_ci)
	sfx.play("hold")


func _place(p, at: Vector2i) -> void:
	var special: bool = p.special
	var ci: int = p.color_index
	var n_cells: int = p.cells.size()
	if special:
		board[at.y][at.x] = ci
		flash.append({"cell": at, "color": ci, "t": 0.0})
	else:
		for c in p.cells:
			var g: Vector2i = at + c
			board[g.y][g.x] = ci
			flash.append({"cell": g, "color": ci, "t": 0.0})
	pieces.erase(p)
	p.queue_free()
	score += n_cells
	sfx.play("place")
	var units := 0
	if special:
		units = _blast(at)
		if units > 0:
			sfx.play("star")
	else:
		units = _clear_lines()
	if units > 0:
		combo += 1
		var gained := units * 100 * combo
		score += gained
		hud.show_combo("+%d%s" % [gained, ("  COMBO x%d" % combo) if combo > 1 else ""], combo > 1)
		if not special:
			sfx.play("combo" if combo > 1 else "clear")
		_add_shake(3.0 + units * 1.3)
		if _board_empty():
			score += 1000
			hud.show_combo("+1000  BERSIH!", true)
			sfx.play("best")
	else:
		combo = 0
	hud.set_score(score)
	if pieces.is_empty():
		_spawn_tray()
	_check_game_over()


func _check_game_over() -> void:
	for p in pieces:
		if _has_spot(p.cells):
			return
	if not hold_used and held_ci != -1 and _has_spot(held_cells):
		return
	state = State.OVER
	var new_best := score > best
	if new_best:
		best = score
		_save_cfg()
	hud.set_best(best)
	hud.show_game_over(score, best, new_best)
	if new_best:
		sfx.play("best")
	else:
		sfx.play("over")


# ------------------------------------------------------------------ input

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT or mb.button_index == MOUSE_BUTTON_RIGHT:
			if mb.pressed:
				_press(mb.position, false)
			else:
				_release()
	elif event is InputEventMouseMotion:
		if dragging_piece != null:
			_drag((event as InputEventMouseMotion).position)
	elif event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed:
			_press(st.position, true)
		else:
			_release()
	elif event is InputEventScreenDrag:
		if dragging_piece != null:
			_drag((event as InputEventScreenDrag).position)
	elif event is InputEventKey:
		var k := event as InputEventKey
		if k.pressed and not k.echo:
			if k.keycode == KEY_M:
				_toggle_mute()
			elif k.keycode == KEY_H and state == State.PLAYING:
				_do_hold()
			elif k.keycode == KEY_R and state != State.TITLE:
				_restart()
			elif k.keycode == KEY_SPACE:
				if state == State.TITLE:
					_start_game()
				elif state == State.OVER:
					_restart()


func _press(pos: Vector2, touch: bool) -> void:
	if MUTE_RECT.has_point(pos):
		_toggle_mute()
		return
	if state == State.TITLE:
		_start_game()
		return
	if state == State.OVER:
		_restart()
		return
	if HOLD_RECT.has_point(pos):
		_do_hold()
		return
	_grab(pos, touch)


func _grab(pos: Vector2, touch: bool) -> void:
	for i in range(pieces.size() - 1, -1, -1):
		var p = pieces[i]
		if p.contains_point(pos):
			dragging_piece = p
			p.dragging = true
			p.z_index = 10
			var local_grab: Vector2 = (pos - p.global_position) / p.scale.x
			p.scale = Vector2.ONE
			drag_grab = local_grab
			drag_lift = 64.0 if touch else 0.0
			p.position = pos - drag_grab - Vector2(0.0, drag_lift)
			_update_preview()
			return


func _drag(pos: Vector2) -> void:
	dragging_piece.position = pos - drag_grab - Vector2(0.0, drag_lift)
	_update_preview()


func _release() -> void:
	if dragging_piece == null:
		return
	var p = dragging_piece
	var target := _piece_target()
	dragging_piece = null
	preview_cells.clear()
	if _can_place(p.cells, target):
		_place(p, target)
	else:
		p.z_index = 0
		p.snap_home()
		sfx.play("denied")


func _piece_target() -> Vector2i:
	var local: Vector2 = dragging_piece.position - BOARD_ORIGIN
	return Vector2i(roundi(local.x / CELL), roundi(local.y / CELL))


func _update_preview() -> void:
	preview_cells.clear()
	preview_valid = false
	if dragging_piece == null:
		return
	var target := _piece_target()
	preview_valid = _can_place(dragging_piece.cells, target)
	for c in dragging_piece.cells:
		preview_cells.append(target + c)


func _start_game() -> void:
	_restart()
	sfx.start_music()


func _restart() -> void:
	for p in pieces:
		p.queue_free()
	pieces.clear()
	clearing.clear()
	particles.clear()
	held_cells.clear()
	held_ci = -1
	hold_used = false
	shake = 0.0
	_reset_board()
	_spawn_tray()
	score = 0
	combo = 0
	state = State.PLAYING
	hud.hide_game_over()
	hud.hide_title()
	hud.set_score(0)
	sfx.play("start")


func _toggle_mute() -> void:
	muted = not muted
	sfx.set_muted(muted)
	_save_cfg()


# ------------------------------------------------------------------ simpan

func _load_cfg() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		best = int(cfg.get_value("score", "best", 0))
		muted = bool(cfg.get_value("audio", "muted", false))


func _save_cfg() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("score", "best", best)
	cfg.set_value("audio", "muted", muted)
	cfg.save(SAVE_PATH)


# ------------------------------------------------------------------ efek

func _add_shake(amount: float) -> void:
	shake = minf(shake + amount, 12.0)


func _burst(pos: Vector2, color: Color, n := 6) -> void:
	for i in n:
		particles.append({
			"pos": pos,
			"vel": Vector2(rng.randf_range(-90.0, 90.0), rng.randf_range(-170.0, -30.0)),
			"life": rng.randf_range(0.30, 0.65),
			"max": 0.65,
			"color": color,
			"size": rng.randf_range(2.0, 4.5),
		})
	while particles.size() > 260:
		particles.remove_at(0)


# ------------------------------------------------------------------ gambar

func _draw() -> void:
	draw_rect(Rect2(0.0, 0.0, 480.0, 800.0), Color(0.02, 0.0, 0.06, 0.55))

	var off := Vector2.ZERO
	if shake > 0.0:
		off = Vector2(rng.randf_range(-1.0, 1.0), rng.randf_range(-1.0, 1.0)) * shake
	draw_set_transform(off)

	# panel papan
	var panel := Rect2(BOARD_ORIGIN - Vector2(10.0, 10.0), Vector2(COLS * CELL + 20.0, ROWS * CELL + 20.0))
	draw_rect(panel, Color(0.02, 0.0, 0.08, 0.75))
	var glow := 0.30 + 0.12 * sin(time * 2.0)
	draw_rect(panel, Color(0.13, 0.9, 1.0, glow), false, 2.0)
	if dragging_piece != null:
		draw_rect(panel, Color(0.2, 1.0, 0.5, 0.40) if preview_valid else Color(1.0, 0.3, 0.4, 0.40), false, 3.0)

	for y in ROWS:
		for x in COLS:
			var r := Rect2(BOARD_ORIGIN + Vector2(x, y) * CELL, Vector2(CELL, CELL))
			var slot := r.grow(-3.0)
			draw_rect(slot, Color(0.09, 0.07, 0.20, 0.90))
			draw_rect(slot, Color(0.35, 0.28, 0.65, 0.45), false, 1.0)
			var v: int = board[y][x]
			if v != -1:
				BlockArt.draw_block(self, slot, COLORS[v], FRUITS[v])

	# kilatan saat potongan ditempatkan
	for e in flash:
		var ft: float = e.t / 0.22
		var fr := Rect2(BOARD_ORIGIN + Vector2(e.cell) * CELL, Vector2(CELL, CELL)).grow(-3.0)
		var fcol: Color = COLORS[e.color]
		draw_rect(fr, Color(1.0, 1.0, 1.0, (1.0 - ft) * 0.55))
		draw_rect(fr, Color(fcol.r, fcol.g, fcol.b, 1.0 - ft), false, 3.0)

	# hint awal
	if state == State.PLAYING and score == 0 and _board_empty():
		var hint_a := 0.45 + 0.25 * sin(time * 3.0)
		draw_string(ThemeDB.fallback_font, BOARD_ORIGIN + Vector2(0.0, ROWS * CELL * 0.5 + 6.0), "GESER BUAH KE SINI", HORIZONTAL_ALIGNMENT_CENTER, COLS * CELL, 16, Color(0.85, 0.95, 1.0, hint_a))

	# hint baris/kolom yang tinggal 1 sel
	var pulse := 0.35 + 0.25 * sin(time * 4.0)
	for y in ROWS:
		var empty_x := -1
		var cnt := 0
		for x in COLS:
			if board[y][x] == -1:
				cnt += 1
				empty_x = x
		if cnt == 1:
			var rr := Rect2(BOARD_ORIGIN + Vector2(empty_x, y) * CELL, Vector2(CELL, CELL)).grow(-3.0)
			draw_rect(rr, Color(1.0, 0.85, 0.35, pulse * 0.35), false, 2.0)
	for x in COLS:
		var empty_y := -1
		var cnt := 0
		for y in ROWS:
			if board[y][x] == -1:
				cnt += 1
				empty_y = y
		if cnt == 1:
			var rr := Rect2(BOARD_ORIGIN + Vector2(x, empty_y) * CELL, Vector2(CELL, CELL)).grow(-3.0)
			draw_rect(rr, Color(1.0, 0.85, 0.35, pulse * 0.35), false, 2.0)

	# animasi baris/kolom meledak
	for e in clearing:
		var t: float = e.t / CLEAR_TIME
		var r := Rect2(BOARD_ORIGIN + Vector2(e.cell) * CELL, Vector2(CELL, CELL)).grow(-3.0)
		var center := r.get_center()
		var rr := Rect2(center - r.size * 0.5 * (1.0 - t), r.size * (1.0 - t))
		BlockArt.draw_block(self, rr, COLORS[e.color], FRUITS[e.color], 1.0 - t * t)

	# partikel
	for pt in particles:
		var a: float = clampf(float(pt.life) / float(pt.max), 0.0, 1.0)
		var col: Color = pt.color
		draw_circle(pt.pos, float(pt.size) * a, Color(col.r, col.g, col.b, a))

	draw_set_transform(Vector2.ZERO)

	# preview penempatan
	for c in preview_cells:
		if c.x < 0 or c.y < 0 or c.x >= COLS or c.y >= ROWS:
			continue
		var r := Rect2(BOARD_ORIGIN + Vector2(c) * CELL, Vector2(CELL, CELL)).grow(-3.0)
		if preview_valid:
			if dragging_piece.special:
				BlockArt.draw_star(self, r, time, 0.55)
			else:
				BlockArt.draw_block(self, r, COLORS[dragging_piece.color_index], FRUITS[dragging_piece.color_index], 0.42)
		else:
			draw_rect(r, Color(1.0, 0.2, 0.3, 0.35))

	# panel tray
	draw_rect(Rect2(0.0, TRAY_Y - 58.0, 480.0, 116.0), Color(0.02, 0.0, 0.08, 0.45))

	_draw_hold()
	_draw_mute()


func _draw_hold() -> void:
	var enabled := not hold_used and state == State.PLAYING
	var a := 1.0 if enabled else 0.45
	draw_rect(HOLD_RECT, Color(0.04, 0.02, 0.10, 0.75))
	draw_rect(HOLD_RECT, Color(0.35, 0.85, 1.0, 0.5 * a), false, 1.5)
	if held_ci != -1:
		var gs := Vector2i(1, 1)
		for c in held_cells:
			gs.x = maxi(gs.x, c.x + 1)
			gs.y = maxi(gs.y, c.y + 1)
		var cs := 16.0
		var ps := Vector2(gs) * cs
		var origin: Vector2 = HOLD_RECT.position + Vector2(6.0 + (40.0 - ps.x) * 0.5, (HOLD_RECT.size.y - ps.y) * 0.5)
		for c in held_cells:
			BlockArt.draw_block(self, Rect2(origin + Vector2(c) * cs, Vector2(cs, cs)), COLORS[held_ci], FRUITS[held_ci], a)
	var font := ThemeDB.fallback_font
	var tx := HOLD_RECT.position.x + 52.0
	draw_string(font, Vector2(tx, HOLD_RECT.position.y + 31.0), "HOLD", HORIZONTAL_ALIGNMENT_CENTER, HOLD_RECT.size.x - 58.0, 16, Color(0.85, 0.95, 1.0, a))


func _draw_mute() -> void:
	draw_rect(MUTE_RECT, Color(0.04, 0.02, 0.10, 0.75))
	draw_rect(MUTE_RECT, Color(0.35, 0.85, 1.0, 0.5), false, 1.5)
	var c := MUTE_RECT.get_center()
	var white := Color(0.85, 0.95, 1.0)
	draw_rect(Rect2(c + Vector2(-12.0, -5.0), Vector2(6.0, 10.0)), white)
	draw_colored_polygon(PackedVector2Array([
		c + Vector2(-6.0, -9.0), c + Vector2(2.0, -5.0), c + Vector2(2.0, 5.0), c + Vector2(-6.0, 9.0),
	]), white)
	if muted:
		draw_line(c + Vector2(-10.0, -10.0), c + Vector2(12.0, 10.0), Color(1.0, 0.3, 0.35), 3.0)
	else:
		draw_arc(c + Vector2(4.0, 0.0), 8.0, -0.9, 0.9, 10, white, 2.0)
		draw_arc(c + Vector2(4.0, 0.0), 13.0, -0.9, 0.9, 12, Color(0.85, 0.95, 1.0, 0.6), 2.0)
