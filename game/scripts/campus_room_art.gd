extends RefCounted
const Labs = preload("res://scripts/campus_labs.gd")
const FONT = preload("res://assets/fonts/campus_pixel.fnt")
const Layout = preload("res://scripts/campus_room_layout.gd")
const Painter = preload("res://scripts/pixel_painter.gd")
const UPHOLSTERY := [Color("#397b7c"), Color("#a45542"), Color("#405f86"), Color("#636d45")]
const MATERIALS := [Color("#bc8756"), Color("#c99966"), Color("#b48258"), Color("#ca9e75")]
const CHALK := Color("#ebf7dd")
const ACCENT := Color("#ffdb86")
static var _chairs: Dictionary = {}
static var _brick_tile: Texture2D


static func draw(canvas: CanvasItem, layout: Dictionary, room: String, lines: Array = [], subject: String = "") -> void:
	var extent: Vector2 = layout["size"]
	var kind: String = layout["kind"]
	var classroom := kind in Layout.TEACHING_ROOMS
	var servers := kind == "data_center"
	var brick: bool = not layout["panelled"] and (kind in ["classroom", "computer_lab", "chemistry_lab"] or layout["id"] in ["fis_mat", "basicas"])
	var floor_color := Color("#b4aa90") if brick else Color("#9bafa9")
	if servers:
		floor_color = Color("#465864")
	canvas.draw_rect(Rect2(Vector2.ZERO, extent), Color("#202b30"))
	var floor_area := Rect2(16, 24, extent.x - 32, extent.y - 36)
	canvas.draw_rect(floor_area, floor_color)
	# Grid lines scale with width + height, instead of redrawing every tile.
	var seam := floor_color.darkened(0.08)
	for y in range(32, int(extent.y - 12), 24):
		canvas.draw_rect(Rect2(16, y, floor_area.size.x, 1), seam)
	for x in range(24, int(extent.x - 16), 24):
		canvas.draw_rect(Rect2(x, 24, 1, floor_area.size.y), seam)
	if (classroom and kind != "classroom") or servers:
		_aisle(canvas, extent, servers, UPHOLSTERY[layout["variant"]])
	_wall(canvas, extent, brick, layout["panelled"], classroom)
	if servers:
		_server_wall(canvas, extent)
	else:
		_windows(canvas, extent, brick)
	if Labs.LESSONS.has(room):
		_chalkboard(canvas, layout, Labs.LESSONS[room][0], Labs.board(room) if lines.is_empty() else lines)
	elif classroom:
		_chalkboard(canvas, layout, subject, lines)
	elif not servers:
		_notice(canvas, extent, room)
	for item in layout["items"]:
		_furniture(canvas, item, layout, room)
	# Illustrative safety detail, not a confirmed real extinguisher location.
	canvas.draw_rect(Rect2(extent.x - 36, extent.y - 62, 7, 16), Color("#b7554d"))
	canvas.draw_rect(Rect2(extent.x - 35, extent.y - 65, 5, 4), Color("#424c4f"))


static func _wall(canvas: CanvasItem, extent: Vector2, brick: bool, panelled: bool, classroom: bool) -> void:
	var area := Rect2(16, 16, extent.x - 32, 72 if classroom else 24)
	canvas.draw_rect(area, Color("#e5d9bf"))
	if brick:
		if _brick_tile == null:
			var tile := Painter.new(48, 16)
			tile.rect(0, 0, 48, 16, Color("#d9ac8c"))
			for row in 2:
				for col in range(-1, 2):
					var x := col * 24 + row * 12
					tile.rect(x, row * 8, 22, 7, Color("#aa644a") if col == 0 else Color("#c37b57"))
					tile.rect(x, row * 8, 22, 1, Color("#cf8967"))
			_brick_tile = tile.texture()
		canvas.draw_texture_rect(_brick_tile, area, true)
	elif panelled:
		canvas.draw_rect(Rect2(16, 35, area.size.x, 53), Color("#77472f"))
		for x in range(16, int(area.end.x - 8), 8):
			canvas.draw_rect(Rect2(x, 38, 7, 46), Color("#ad6c3e") if x % 24 else Color("#995b35"))
			canvas.draw_rect(Rect2(x, 38, 1, 46), Color("#d89a5a"))
	if classroom:
		canvas.draw_rect(Rect2(16, 87, area.size.x, 5), Color("#62493a"))
		# Front windows flank the board. All details are drawn in game coordinates.
		for x in [extent.x * 0.5 - 348, extent.x * 0.5 + 212]:
			_wide_window(canvas, Vector2(x, 25), panelled)


static func _wide_window(canvas: CanvasItem, p: Vector2, panelled: bool) -> void:
	var height := 28 if panelled else 52
	canvas.draw_rect(Rect2(p, Vector2(136, height)), Color("#394848"))
	for col in 4:
		var corner := p + Vector2(3 + col * 33, 3)
		canvas.draw_rect(Rect2(corner, Vector2(31, height - 6)), Color("#c0e2ed"))
		canvas.draw_rect(Rect2(corner + Vector2(0, 9), Vector2(31, height - 15)), Color("#f7f7d8"))
		canvas.draw_rect(Rect2(corner + Vector2(0, 8), Vector2(31, 2)), Color("#475856"))
		if not panelled:
			for i in 4:
				var leaves := 6 + (col * 12 + i * 3) % 15
				canvas.draw_rect(Rect2(corner + Vector2(7 * i, 46 - leaves), Vector2(10, leaves)), Color("#9fc7a0"))
	canvas.draw_rect(Rect2(p + Vector2(-2, height), Vector2(140, 4)), Color("#e5d9bf"))


static func _aisle(canvas: CanvasItem, extent: Vector2, servers: bool, accent: Color) -> void:
	var center := extent.x * 0.5
	var stripe := Color("#68dbd2") if servers else accent
	for side: int in [-1, 1]:
		var x := center + side * (Layout.AISLE_HALF_WIDTH - 10)
		canvas.draw_rect(Rect2(x - 2, 156, 4, extent.y - 204), Color("#22353b", 0.22))
		canvas.draw_rect(Rect2(x - 1, 156, 2, extent.y - 204), stripe)
		for y in range(172, int(extent.y - 64), 92):
			canvas.draw_rect(Rect2(x - 3, y, 6, 8), Color("#f3dfa6"))
	# Inlaid arrows at the entrance point towards the teaching area.
	for step in 5:
		for side in [-1, 1]:
			canvas.draw_rect(Rect2(center - 2 + side * step * 4, extent.y - 112 + step * 3, 5, 4), stripe)


static func _windows(canvas: CanvasItem, extent: Vector2, brick: bool) -> void:
	# Tall windows and ochre curtains observed in the RTvU classroom photograph.
	for side in [24.0, extent.x - 36]:
		for y in range(70, int(extent.y - 94), 72):
			canvas.draw_rect(Rect2(side, y, 12, 46), Color("#4f7680"))
			canvas.draw_rect(Rect2(side + 2, y + 2, 8, 20), Color("#95bdba"))
			canvas.draw_rect(Rect2(side + 2, y + 25, 8, 18), Color("#79a7ac"))
			if brick:
				canvas.draw_rect(Rect2(side - 3, y - 2, 4, 50), Color("#b18b5d"))
				canvas.draw_rect(Rect2(side + 11, y - 2, 4, 50), Color("#8c6849"))


static func _notice(canvas: CanvasItem, extent: Vector2, room: String) -> void:
	var board := Rect2(extent.x / 2 - 100, 30, 200, 30)
	canvas.draw_rect(board.grow(3), Color("#867a5b"))
	canvas.draw_rect(board, Color("#31594e"))
	canvas.draw_string(FONT, board.position + Vector2(8, 20), room, HORIZONTAL_ALIGNMENT_LEFT, 188, 9, CHALK)
	for x in [extent.x * 0.28, extent.x * 0.72]:
		canvas.draw_rect(Rect2(x - 20, 68, 40, 4), Color("#eff0cc"))


static func _furniture(canvas: CanvasItem, item: Dictionary, layout: Dictionary, room: String) -> void:
	var rect: Rect2 = item["rect"]
	var p := rect.position
	var kind: String = item["kind"]
	var room_kind: String = layout["kind"]
	var id: String = layout["id"]
	if kind == "tablet_chair":
		canvas.draw_texture_rect(_chair(item["detail"], item["left_handed"], layout["panelled"]), rect, false)
		return
	canvas.draw_rect(Rect2(p + Vector2(3, 4), rect.size), Color("#142630", 0.24))
	if kind in ["computer", "lectern"]:
		_station(canvas, item, layout["variant"], room)
		return
	if kind == "rack":
		_server_rack(canvas, rect)
		return
	if kind == "console":
		_console(canvas, rect)
		return
	canvas.draw_rect(rect, Color("#706e61"))
	if kind in ["books", "cabinet"]:
		canvas.draw_rect(rect.grow(-2), Color("#967957"))
		for y in range(int(p.y + 6), int(rect.end.y - 4), 12):
			canvas.draw_rect(Rect2(p.x + 3, y + 6, rect.size.x - 6, 2), Color("#bbac84"))
			for x in range(int(p.x + 5), int(rect.end.x - 4), 7):
				canvas.draw_rect(Rect2(x, y, 4, 6), [Color("#789594"), Color("#bc9e6b"), Color("#9b6b65")][posmod(x + y, 3)])
		return
	var top := Rect2(p + Vector2(2, 2), Vector2(rect.size.x - 4, rect.size.y - 14))
	canvas.draw_rect(top, Color("#b8986c") if kind != "experiment" else Color("#a9b9ac"))
	canvas.draw_rect(Rect2(p.x + 4, p.y + 3, rect.size.x - 8, 2), Color("#dfc494"))
	# Seats fit inside the same collision rectangle as the table.
	for x in range(int(p.x + 8), int(rect.end.x - 24), 42):
		canvas.draw_rect(Rect2(x, rect.end.y - 10, 24, 8), Color("#5d7980"))
		canvas.draw_rect(Rect2(x + 2, rect.end.y - 8, 20, 3), Color("#c09a69"))
	if kind == "counter":
		canvas.draw_rect(Rect2(p + Vector2(9, 6), Vector2(16, 10)), Color("#e8dec0"))
		canvas.draw_line(p + Vector2(12, 8), p + Vector2(20, 12), Color("#657778"), 1, false)
	elif kind == "hood":
		canvas.draw_rect(Rect2(p + Vector2(5, 3), Vector2(rect.size.x - 10, 21)), Color("#395b63"))
		canvas.draw_rect(Rect2(p + Vector2(8, 4), Vector2(rect.size.x - 16, 3)), Color("#c6d7ca"))
		canvas.draw_rect(Rect2(p + Vector2(18, 11), Vector2(9, 10)), Color("#8abda6"))
	elif kind == "bed":
		canvas.draw_rect(rect.grow(-3), Color("#d9ded0"))
		canvas.draw_rect(Rect2(p + Vector2(7, 6), Vector2(24, rect.size.y - 12)), Color("#f2eedb"))
		canvas.draw_rect(Rect2(p + Vector2(38, 6), Vector2(rect.size.x - 46, rect.size.y - 12)), Color("#85a9ac"))
	elif kind == "experiment":
		if room_kind in ["chemistry_lab", "physics_lab"]:
			Labs.experiment(canvas, p, room_kind == "chemistry_lab")
		else:
			var color := Color("#b98152") if id.begins_with("metal") else Color("#709797")
			canvas.draw_rect(Rect2(p + Vector2(15, 5), Vector2(28, 20)), color)
			canvas.draw_rect(Rect2(p + Vector2(68, 8), Vector2(48, 12)), Color("#435862"))
			canvas.draw_rect(Rect2(p + Vector2(80, 11), Vector2(12, 6)), Color("#c7d1a2"))


static func _chair(detail: int, left_handed: bool, metal: bool) -> Texture2D:
	# Bake the wood grain, attached writing tablet and legs once per variation.
	var key := Vector3i(detail, int(left_handed), int(metal))
	if _chairs.has(key):
		return _chairs[key]
	var p := Painter.new(46, 48)
	var ink := Color("#53392b")
	var legs := Color("#37444a") if metal else Color("#72422c")
	var wood: Color = MATERIALS[detail % MATERIALS.size()]
	var edge := wood.lightened(0.39)
	p.rect(4, 26, 38, 18, Color("#34281c", 0.24))
	for x in [6, 28]:
		p.rect(x, 17, 4, 23, legs)
		p.rect(x - 2, 27, 4, 21, legs)
		p.rect(x - 2, 29, 1, 17, legs.lightened(0.38))
	p.rect(7, 40, 19, 3, legs)
	p.rect(2, 13, 30, 20, ink)
	p.rect(4, 14, 26, 16, wood)
	p.rect(5, 16, 19, 2, edge)
	p.rect(8, 19, 13, 1, wood.darkened(0.2))
	# Long inner edge joins the tablet to the side of the chair.
	p.rect(30, 5, 6, 31, legs)
	p.rect(35, 12, 4, 23, legs)
	p.rect(12, 0, 34, 16, ink)
	p.rect(33, 12, 13, 16, ink)
	p.rect(13, 1, 32, 12, wood)
	p.rect(34, 12, 11, 13, wood)
	p.rect(14, 2, 30, 2, edge)
	p.rect(34, 12, 2, 12, edge)
	if detail in [1, 3]:
		p.rect(17, 2, 17, 9, Color("#f6f4dd"))
		for row in 3:
			p.rect(19, 4 + row * 2, 11 - row, 1, Color("#8093a2"))
		p.rect(36, 3, 2, 10, Color("#345f88"))
	elif detail == 2:
		p.rect(16, 2, 14, 10, Color("#496677"))
		p.rect(18, 2, 1, 10, edge)
		p.rect(20, 4, 8, 2, Color("#f1dcbe"))
	# Curved wooden backrest with two exposed fasteners.
	p.rect(0, 24, 32, 10, ink)
	p.rect(2, 22, 28, 14, ink)
	p.rect(2, 24, 28, 9, wood.darkened(0.18))
	p.rect(3, 24, 26, 2, edge)
	p.rect(5, 28, 2, 2, ink)
	p.rect(25, 28, 2, 2, ink)
	if left_handed:
		p.image.flip_x()
	_chairs[key] = p.texture()
	return _chairs[key]


static func _station(canvas: CanvasItem, item: Dictionary, variant: int, room: String) -> void:
	var rect: Rect2 = item["rect"]
	var p := rect.position
	var wood: Color = MATERIALS[variant]
	var steel := Color("#31434a")
	var top := Rect2(p, Vector2(rect.size.x, 32))
	var detail: int = item.get("detail", 0)
	canvas.draw_rect(top, steel)
	canvas.draw_rect(top.grow(-2), wood.darkened(0.28))
	canvas.draw_rect(Rect2(p + Vector2(2, 2), top.size - Vector2(4, 8)), wood)
	canvas.draw_rect(Rect2(p.x + 3, p.y + 2, rect.size.x - 6, 2), wood.lightened(0.4))
	if item["kind"] == "lectern":
		_monitor(canvas, p + Vector2(8, 2), 1)
		_book(canvas, p + Vector2(54, 8), Color("#e8cb86"))
		canvas.draw_rect(Rect2(p + Vector2(88, 10), Vector2(10, 10)), Color("#456776"))
		for x in [89, 92, 96]:
			canvas.draw_rect(Rect2(p + Vector2(x, 5), Vector2(2, 8)), ACCENT)
		canvas.draw_rect(Rect2(p + Vector2(6, 32), Vector2(rect.size.x - 12, 6)), steel)
		return
	var seat_color: Color = UPHOLSTERY[variant]
	var seat := Vector2(p.x + item["seat_x"] - 13, p.y + 30)
	canvas.draw_rect(Rect2(seat, Vector2(26, 18)), steel)
	canvas.draw_rect(Rect2(seat + Vector2(2, 2), Vector2(22, 9)), seat_color)
	canvas.draw_rect(Rect2(seat + Vector2(2, 12), Vector2(22, 4)), seat_color.lightened(0.35))
	canvas.draw_rect(Rect2(seat + Vector2(5, 13), Vector2(16, 1)), seat_color.lightened(0.7))
	_monitor(canvas, p + Vector2(15, 2), detail)
	Labs.workstation(canvas, p, room, detail)


static func _book(canvas: CanvasItem, p: Vector2, cover: Color) -> void:
	canvas.draw_rect(Rect2(p, Vector2(24, 16)), cover)
	canvas.draw_rect(Rect2(p + Vector2(1, 1), Vector2(22, 12)), Color("#f8edcb"))
	canvas.draw_rect(Rect2(p + Vector2(11, 1), Vector2(2, 13)), Color("#bda576"))
	for line in [4, 8]:
		canvas.draw_rect(Rect2(p + Vector2(3, line), Vector2(6, 1)), Color("#698492"))
		canvas.draw_rect(Rect2(p + Vector2(15, line), Vector2(6, 1)), Color("#698492"))


static func _monitor(canvas: CanvasItem, p: Vector2, detail: int) -> void:
	canvas.draw_rect(Rect2(p, Vector2(32, 18)), Color("#122833"))
	canvas.draw_rect(Rect2(p + Vector2(2, 2), Vector2(28, 13)), Color("#275462"))
	for line in 3:
		var width := 5 + (line * 7 + detail * 3) % 16
		canvas.draw_rect(Rect2(p + Vector2(5, 4 + line * 4), Vector2(width, 2)), ACCENT if line == 1 else Color("#8de5c2"))
	canvas.draw_rect(Rect2(p + Vector2(2, 19), Vector2(28, 5)), Color("#d1d5c5"))
	canvas.draw_rect(Rect2(p + Vector2(5, 21), Vector2(22, 1)), Color("#708b8a"))
	canvas.draw_rect(Rect2(p + Vector2(35, 18), Vector2(5, 6)), Color("#d1d5c5"))


static func _server_wall(canvas: CanvasItem, extent: Vector2) -> void:
	var p := Vector2(extent.x * 0.5 - 155, 24)
	canvas.draw_rect(Rect2(p, Vector2(310, 48)), Color("#172a38"))
	canvas.draw_rect(Rect2(p + Vector2(4, 4), Vector2(302, 40)), Color("#315263"))
	canvas.draw_string(FONT, p + Vector2(0, 20), "CENTRO DE DATOS", HORIZONTAL_ALIGNMENT_CENTER, 310, 14, CHALK)
	canvas.draw_string(FONT, p + Vector2(0, 36), "RED  ·  CÓMPUTO  ·  ALMACENAMIENTO", HORIZONTAL_ALIGNMENT_CENTER, 310, 10, Color("#8de5c2"))
	for side: int in [-1, 1]:
		var x := extent.x * 0.5 + side * 84
		canvas.draw_rect(Rect2(x, 72, 4, 416), Color("#7bb8be"))
		for y in [216, 330, 444]:
			canvas.draw_rect(Rect2(x if side > 0 else x - 210, y, 210, 4), Color("#7bb8be"))


static func _server_rack(canvas: CanvasItem, rect: Rect2) -> void:
	var p := rect.position
	canvas.draw_rect(rect, Color("#12232e"))
	canvas.draw_rect(rect.grow(-2), Color("#455763"))
	canvas.draw_rect(Rect2(p + Vector2(4, 3), Vector2(rect.size.x - 8, 3)), Color("#99bdc6"))
	for row in 5:
		var y := 9 + row * 10
		canvas.draw_rect(Rect2(p + Vector2(5, y), Vector2(rect.size.x - 10, 8)), Color("#172a38"))
		canvas.draw_rect(Rect2(p + Vector2(8, y + 2), Vector2(rect.size.x - 31, 3)), Color("#335364"))
		canvas.draw_rect(Rect2(p + Vector2(rect.size.x - 18, y + 2), Vector2(4, 3)), Color("#70ebbc"))
		canvas.draw_rect(Rect2(p + Vector2(rect.size.x - 12, y + 2), Vector2(3, 3)), ACCENT if row % 2 else Color("#68c7ee"))


static func _console(canvas: CanvasItem, rect: Rect2) -> void:
	canvas.draw_rect(rect, Color("#152733"))
	canvas.draw_rect(rect.grow(-2), Color("#668693"))
	canvas.draw_rect(Rect2(rect.position + Vector2(2, 35), Vector2(rect.size.x - 4, 7)), Color("#314554"))
	for col in 3:
		_monitor(canvas, rect.position + Vector2(10 + 46 * col, 6), col)


static func _chalkboard(canvas: CanvasItem, layout: Dictionary, subject: String, lines: Array) -> void:
	var board := Rect2(layout["size"].x * 0.5 - 196, 20, 392, 78)
	var p := board.position
	var projection: bool = layout["panelled"]
	var ink := Color("#233d5b") if projection else CHALK
	var accent := Color("#8e3824") if projection else ACCENT
	canvas.draw_rect(board.grow(5), Color("#443f36"))
	canvas.draw_rect(board.grow(3), Color("#667881") if projection else Color("#c89b67"))
	canvas.draw_rect(board, Color("#d4e4e7") if projection else Color("#163e3e"))
	canvas.draw_rect(board.grow(-2), Color("#f8fbfa") if projection else Color("#214f48"))
	canvas.draw_rect(Rect2(p + Vector2(6, 78), Vector2(380, 4)), Color("#bfc5c5") if projection else Color("#dfc38d"))
	for i in 3:
		canvas.draw_rect(Rect2(p + Vector2(28 + i * 14, 76), Vector2(10, 2)), accent if i == 1 else ink)
	canvas.draw_rect(Rect2(p + Vector2(322, 70), Vector2(24, 8)), Color("#ac8251"))
	canvas.draw_rect(Rect2(p + Vector2(322, 76), Vector2(24, 2)), Color("#414945"))
	canvas.draw_rect(Rect2(p + Vector2(76, 8), Vector2(1, 62)), Color("#729589"))
	if projection:
		# A white projection field, top rail and ceiling-mounted lens.
		canvas.draw_rect(Rect2(p + Vector2(80, 3), Vector2(308, 66)), Color("#e4f5fa"))
		canvas.draw_rect(Rect2(p + Vector2(78, -6), Vector2(312, 6)), Color("#456579"))
		canvas.draw_rect(Rect2(p + Vector2(181, -18), Vector2(30, 12)), Color("#4a5961"))
		canvas.draw_rect(Rect2(p + Vector2(182, -16), Vector2(28, 7)), Color("#e7ebe1"))
		canvas.draw_rect(Rect2(p + Vector2(198, -14), Vector2(8, 8)), Color("#2c4559"))
		canvas.draw_rect(Rect2(p + Vector2(200, -12), Vector2(4, 5)), Color("#93efff"))
		for slot in 4:
			canvas.draw_rect(Rect2(p + Vector2(184 + 3 * slot, -15), Vector2(1, 4)), Color("#485759"))
	if subject.is_empty():
		subject = _room_theme(layout)
	canvas.draw_string(FONT, p + Vector2(4, 19), subject, HORIZONTAL_ALIGNMENT_CENTER, 68, 10, accent)
	_diagram(canvas, p + Vector2(14, 26), subject, ink, accent)
	if lines.is_empty():
		lines = _idle_board(layout, subject)
	var count := mini(lines.size(), 4)
	for index in count:
		var label := str(lines[index])
		var baseline := p + Vector2(88, 44 - 8 * (count - 1) + index * 16)
		var font_size := 12 if FONT.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x <= 296 else 10
		canvas.draw_string(FONT, baseline, label, HORIZONTAL_ALIGNMENT_LEFT, 296, font_size, accent if index == 0 else ink)


static func _room_theme(layout: Dictionary) -> String:
	match layout["id"]:
		"sis_a", "sis_b", "sis_c", "sis_d": return "SIS"
		"quimica_aulas", "quirquincho_quimica": return "QMC"
		"quirquincho_fisica", "electrica_aulas": return "FIS"
		"geologia", "min_sc", "minas": return "GEO"
		"civil": return "CIV"
		"basicas", "fis_mat": return "HORARIO"
	return "MAT"


static func _idle_board(layout: Dictionary, theme: String) -> Array:
	if layout["kind"] == "physics_virtual":
		return ["Laboratorio virtual de Física", "E  ·  Consulta el horario del taller"]
	match theme:
		"HORARIO": return ["Clases y talleres", "E  ·  Consulta el horario del aula"]
		"SIS": return ["Recorrido de una lista", "datos = [2, 5, 8]", "suma = 2 + 5 + 8 = 15"]
		"FIS": return ["Circuito simple", "R = 3 Ω    I = 2 A", "V = I × R = 6 V"]
		"QMC": return ["Formación del agua", "2 H₂ + O₂ → 2 H₂O"]
		"GEO": return ["Densidad de una muestra", "ρ = masa / volumen", "120 g / 40 cm³ = 3 g/cm³"]
		"CIV": return ["Pendiente de una rampa", "Desnivel 1 m   ·   Avance 20 m", "Pendiente = 1 / 20 = 5 %"]
	return ["Función lineal", "f(x) = 2x + 1", "f(3) = 2 × 3 + 1 = 7"]


static func _diagram(canvas: CanvasItem, p: Vector2, subject: String, ink: Color, accent: Color) -> void:
	match subject.left(3):
		"SIS", "INF":
			canvas.draw_rect(Rect2(p + Vector2(2, 2), Vector2(44, 30)), ink, false, 2)
			canvas.draw_string(FONT, p + Vector2(8, 21), ">_01", HORIZONTAL_ALIGNMENT_LEFT, 36, 12, accent)
			canvas.draw_rect(Rect2(p + Vector2(14, 36), Vector2(22, 2)), ink)
		"FIS":
			canvas.draw_rect(Rect2(p + Vector2(2, 16), Vector2(44, 2)), ink)
			for i in 21:
				var y := 16 + roundi(11 * sin(i * PI / 10))
				canvas.draw_rect(Rect2(p + Vector2(3 + i * 2, y), Vector2(3, 4)), accent)
		"QMC":
			canvas.draw_rect(Rect2(p + Vector2(18, 2), Vector2(12, 16)), ink, false, 2)
			for i in 8:
				canvas.draw_rect(Rect2(p + Vector2(18 - i * 2, 16 + i * 2), Vector2(12 + i * 4, 2)), accent if i > 3 else ink)
			canvas.draw_rect(Rect2(p + Vector2(4, 32), Vector2(40, 2)), ink)
		"HOR":
			canvas.draw_rect(Rect2(p + Vector2(5, 4), Vector2(38, 32)), ink, false, 2)
			canvas.draw_rect(Rect2(p + Vector2(5, 12), Vector2(38, 2)), accent)
			for i in 4:
				canvas.draw_rect(Rect2(p + Vector2(10 + i * 8, 20), Vector2(4, 4)), ink)
		_:
			canvas.draw_rect(Rect2(p + Vector2(4, 32), Vector2(42, 2)), ink)
			canvas.draw_rect(Rect2(p + Vector2(4, 2), Vector2(2, 32)), ink)
			for i in 12:
				canvas.draw_rect(Rect2(p + Vector2(8 + i * 3, 28 - i * 2), Vector2(4, 3)), accent)
