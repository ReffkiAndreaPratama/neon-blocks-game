extends Node2D
## Neon Blocks - puzzle blok arcade bertema synthwave.
## Geser potongan blok ke grid 8x8; baris/kolom penuh akan meledak.

const COLS := 8
const ROWS := 8
const CELL := 44.0
const BOARD_ORIGIN := Vector2(64.0, 236.0)
const TRAY_XS := [96.0, 240.0, 384.0]
const TRAY_Y := 664.0
const SAVE_PATH := "user://neon_blocks.cfg"
const CLEAR_TIME := 0.4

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

enum State { PLAYING, OVER }

var board: Array = []
var pieces: Array = []
var score := 0
var best := 0
var combo := 0
var state: State = State.PLAYING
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


func _ready() -> void:
	rng.randomize()
	demo = "--demo" in OS.get_cmdline_user_args()
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

	var bg = BackgroundScript.new()
	add_child(bg)

	hud = HudScript.new()
	add_child(hud)

	sfx = SfxScript.new()
	add_child(sfx)

	best = _load_best()
	hud.set_best(best)
	_reset_board()
	_spawn_tray()
	hud.set_score(0)


func _process(delta: float) -> void:
	time += delta
	var i := clearing.size() - 1
	while i >= 0:
		clearing[i].t += delta
		if clearing[i].t >= CLEAR_TIME:
			clearing.remove_at(i)
		i -= 1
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
			clearing.append({"cell": Vector2i(x, y), "color": board[y][x], "t": 0.0})
			board[y][x] = -1
	for x in full_cols:
		for y in ROWS:
			if board[y][x] != -1:
				clearing.append({"cell": Vector2i(x, y), "color": board[y][x], "t": 0.0})
				board[y][x] = -1
	return lines


# ------------------------------------------------------------------ potongan

func _parse_shape(lines: Array) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for y in lines.size():
		var line: String = lines[y]
		for x in line.length():
			if line[x] == "X":
				cells.append(Vector2i(x, y))
	return cells


func _spawn_tray() -> void:
	for i in 3:
		var p = PieceScript.new()
		var shape: Array = SHAPES[rng.randi() % SHAPES.size()]
		var cells := _parse_shape(shape)
		var ci := rng.randi() % COLORS.size()
		p.setup(cells, ci, COLORS[ci], FRUITS[ci], CELL)
		add_child(p)
		var sz: Vector2 = p.pixel_size()
		var s := minf(1.0, minf(132.0 / sz.x, 92.0 / sz.y))
		p.set_home(Vector2(TRAY_XS[i] - sz.x * s * 0.5, TRAY_Y - sz.y * s * 0.5), s)
		pieces.append(p)


func _place(p, at: Vector2i) -> void:
	for c in p.cells:
		var g: Vector2i = at + c
		board[g.y][g.x] = p.color_index
	pieces.erase(p)
	var gained_cells: int = p.cells.size()
	p.queue_free()
	score += gained_cells
	sfx.play("place")
	var lines := _clear_lines()
	if lines > 0:
		combo += 1
		var gained := lines * 100 * combo
		score += gained
		hud.show_combo("+%d%s" % [gained, ("  COMBO x%d" % combo) if combo > 1 else ""], combo > 1)
		sfx.play("combo" if combo > 1 else "clear")
	else:
		combo = 0
	hud.set_score(score)
	if pieces.is_empty():
		_spawn_tray()
	_check_game_over()


func _check_game_over() -> void:
	for p in pieces:
		for y in ROWS:
			for x in COLS:
				if _can_place(p.cells, Vector2i(x, y)):
					return
	state = State.OVER
	if score > best:
		best = score
		_save_best()
	hud.set_best(best)
	hud.show_game_over(score, best)
	sfx.play("over")


# ------------------------------------------------------------------ input

func _unhandled_input(event: InputEvent) -> void:
	if state == State.OVER:
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				_restart()
		elif event is InputEventScreenTouch:
			var st := event as InputEventScreenTouch
			if st.pressed:
				_restart()
		return

	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT or mb.button_index == MOUSE_BUTTON_RIGHT:
			if mb.pressed:
				_grab(mb.position, false)
			else:
				_release()
	elif event is InputEventMouseMotion:
		if dragging_piece != null:
			_drag((event as InputEventMouseMotion).position)
	elif event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed:
			_grab(st.position, true)
		else:
			_release()
	elif event is InputEventScreenDrag:
		if dragging_piece != null:
			_drag((event as InputEventScreenDrag).position)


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


func _restart() -> void:
	for p in pieces:
		p.queue_free()
	pieces.clear()
	clearing.clear()
	_reset_board()
	_spawn_tray()
	score = 0
	combo = 0
	state = State.PLAYING
	hud.hide_game_over()
	hud.set_score(0)
	sfx.play("start")


# ------------------------------------------------------------------ simpan

func _load_best() -> int:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		return int(cfg.get_value("score", "best", 0))
	return 0


func _save_best() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("score", "best", best)
	cfg.save(SAVE_PATH)


# ------------------------------------------------------------------ gambar

func _draw() -> void:
	draw_rect(Rect2(0.0, 0.0, 480.0, 800.0), Color(0.02, 0.0, 0.06, 0.55))

	# panel papan
	var panel := Rect2(BOARD_ORIGIN - Vector2(10.0, 10.0), Vector2(COLS * CELL + 20.0, ROWS * CELL + 20.0))
	draw_rect(panel, Color(0.02, 0.0, 0.08, 0.75))
	var glow := 0.30 + 0.12 * sin(time * 2.0)
	draw_rect(panel, Color(0.13, 0.9, 1.0, glow), false, 2.0)

	for y in ROWS:
		for x in COLS:
			var r := Rect2(BOARD_ORIGIN + Vector2(x, y) * CELL, Vector2(CELL, CELL))
			var slot := r.grow(-3.0)
			draw_rect(slot, Color(0.05, 0.03, 0.12, 0.85))
			draw_rect(slot, Color(0.20, 0.15, 0.40, 0.35), false, 1.0)
			var v: int = board[y][x]
			if v != -1:
				BlockArt.draw_block(self, slot, COLORS[v], FRUITS[v])

	# animasi baris/kolom meledak
	for e in clearing:
		var t: float = e.t / CLEAR_TIME
		var r := Rect2(BOARD_ORIGIN + Vector2(e.cell) * CELL, Vector2(CELL, CELL)).grow(-3.0)
		var center := r.get_center()
		var rr := Rect2(center - r.size * 0.5 * (1.0 - t), r.size * (1.0 - t))
		BlockArt.draw_block(self, rr, COLORS[e.color], FRUITS[e.color], 1.0 - t * t)

	# preview penempatan
	for c in preview_cells:
		if c.x < 0 or c.y < 0 or c.x >= COLS or c.y >= ROWS:
			continue
		var r := Rect2(BOARD_ORIGIN + Vector2(c) * CELL, Vector2(CELL, CELL)).grow(-3.0)
		if preview_valid:
			BlockArt.draw_block(self, r, COLORS[dragging_piece.color_index], FRUITS[dragging_piece.color_index], 0.42)
		else:
			draw_rect(r, Color(1.0, 0.2, 0.3, 0.35))

	# panel tray
	draw_rect(Rect2(0.0, TRAY_Y - 58.0, 480.0, 116.0), Color(0.02, 0.0, 0.08, 0.45))

