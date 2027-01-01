extends RefCounted
## Original street furniture and labels for the playable campus.
const Map = preload("res://scripts/campus_map.gd")
const Geo = preload("res://scripts/campus_cartography.gd")
const FONT = preload("res://assets/fonts/campus_pixel.fnt")
const INK := Color("#142838")
const CREAM := Color("#fff1ce")
const GOLD := Color("#ffdb75")
const MINT := Color("#80e1c5")
const STALLS := {
	"comedor": ["COMEDOR", Color("#419b87")],
	"kiosco": ["KIOSCO", Color("#d68e39")],
	"tienda": ["TIENDA", Color("#4289b7")],
	"pollo": ["POLLO", Color("#d95740")],
	"cafe": ["CAFÉ", Color("#ab6854")],
	"camion": ["MILANESAS", Color("#d97e39")],
	"fotocopias": ["FOTOCOPIAS", Color("#7472be")],
	"copias_basicas": ["FOTOCOPIAS", Color("#4678b0")]
}
const PURPOSE := {
	"decanato": "Trámites", "admin_sis": "Dirección", "sis_a": Map.DATA_ROOM,
	"basicas": "Clases", "fis_mat": "Talleres"
}

var _player: Vector2
var _goal: Vector2
var _area: Rect2
var _taken: Array[Rect2] = []
var _pending: Array[Dictionary] = []


func _init(view: Rect2, player: Vector2, goal: Vector2, top: float) -> void:
	_player = player
	_goal = goal
	# Leave the upper HUD, minimap and keyboard hints unobstructed.
	var available := Vector2(view.size.x - 8, view.size.y * 0.8 - top)
	if available.x <= 0 or available.y <= 0:
		return # A first resize may precede the final HUD dimensions.
	_area = Rect2(view.position + Vector2(4, top), available)
	_taken.append(Rect2(player - Vector2(13, 29), Vector2(26, 34)))
	var gate := Geo.anchor("gate")
	if view.grow(30).has_point(gate):
		add(gate, "INGRESO FNI", Rect2(gate - Vector2(27, 4), Vector2(54, 16)))


func add(point: Vector2, title: String, bounds: Rect2, detail: String = "") -> void:
	if not _area.has_area():
		return
	_taken.append(bounds)
	if _area.grow(42).has_point(point) and _area.intersects(bounds.grow(8)):
		_pending.append({"title": title, "detail": detail, "bounds": bounds,
			"priority": -1.0 if point.is_equal_approx(_goal) else point.distance_squared_to(_player)})


func add_building(block: Dictionary) -> void:
	var id: String = block["id"]
	var point: Vector2 = block["door"]
	var detail := Map.levels_label(id)
	if PURPOSE.has(id):
		detail += " · " + str(PURPOSE[id])
	var bounds := Rect2(point - Vector2(22, 37), Vector2(44, 43))
	if block.get("door_top", false):
		bounds.position.y = point.y - 5
	add(point, block["name"], bounds, detail)


static func stall_bounds(id: String, point: Vector2) -> Rect2:
	var bounds := Rect2(point - Vector2(27, 37), Vector2(54, 39))
	return bounds.grow_side(SIDE_RIGHT, 17) if id == "camion" else bounds


func draw_stalls(canvas: CanvasItem, view: Rect2, positions: Dictionary) -> void:
	for id: String in positions:
		var point: Vector2 = positions[id]
		var bounds := stall_bounds(id, point)
		if not view.intersects(bounds):
			continue
		_stall(canvas, id, point.round(), STALLS[id][1])
		add(point, STALLS[id][0], bounds)


func layout() -> Array[Dictionary]:
	_pending.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["priority"] < b["priority"])
	var occupied := _taken.duplicate()
	var visible: Array[Dictionary] = []
	for item in _pending:
		var detail: String = item["detail"]
		var wide := maxf(FONT.get_string_size(item["title"], HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x,
			FONT.get_string_size(detail, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x)
		var extent := Vector2(ceilf(wide) + 10, 15 if detail.is_empty() else 26)
		var bounds: Rect2 = item["bounds"]
		var center := bounds.get_center()
		if extent.x > _area.size.x:
			continue
		var left := clampf(center.x - extent.x / 2, ceilf(_area.position.x), floorf(_area.end.x - extent.x))
		var options := [
			Vector2(left, bounds.position.y - extent.y - 4),
			Vector2(bounds.end.x + 5, center.y - extent.y / 2),
			Vector2(bounds.position.x - extent.x - 5, center.y - extent.y / 2),
			Vector2(left, bounds.end.y + 5),
			Vector2(left, bounds.end.y + 22)
		]
		for origin: Vector2 in options:
			var box := Rect2(origin.round(), extent)
			if not _area.encloses(box) or occupied.any(func(r: Rect2) -> bool: return r.intersects(box.grow(2))):
				continue
			occupied.append(box)
			item["box"] = box
			visible.append(item)
			break
	return visible


func draw_signs(canvas: CanvasItem) -> void:
	for item in layout():
		var box: Rect2 = item["box"]
		var bounds: Rect2 = item["bounds"]
		var origin := bounds.get_center().clamp(box.position, box.end)
		var accent := GOLD if item["priority"] < 0 else MINT
		canvas.draw_line(origin, origin.clamp(bounds.position, bounds.end), INK, 2)
		canvas.draw_rect(box, INK)
		canvas.draw_rect(Rect2(box.position, Vector2(2, box.size.y)), accent)
		canvas.draw_string(FONT, box.position + Vector2(6, 11), item["title"], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, CREAM)
		if not item["detail"].is_empty():
			canvas.draw_string(FONT, box.position + Vector2(6, 21), item["detail"], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, accent)


static func _stall(canvas: CanvasItem, id: String, point: Vector2, trim: Color) -> void:
	var base := point - Vector2(24, 34)
	canvas.draw_rect(Rect2(base + Vector2(-1, 29), Vector2(52, 6)), Color("#16203065"))
	canvas.draw_rect(Rect2(base, Vector2(48, 33)), INK)
	canvas.draw_rect(Rect2(base + Vector2(2, 2), Vector2(44, 29)), trim.darkened(0.25))
	canvas.draw_rect(Rect2(base + Vector2(4, 6), Vector2(40, 18)), Color("#2b3942"))
	canvas.draw_rect(Rect2(base + Vector2(2, 23), Vector2(44, 3)), CREAM)
	canvas.draw_rect(Rect2(base + Vector2(8, 27), Vector2(32, 3)), trim)
	if id == "camion":
		_truck(canvas, base, trim)
	elif id in ["fotocopias", "copias_basicas"]:
		_copier(canvas, base)
	else:
		# Striped awning with a short scalloped edge.
		for i in 9:
			var cloth := CREAM if i % 2 else trim
			var p := base + Vector2(i * 6 - 3, -1)
			canvas.draw_rect(Rect2(p, Vector2(6, 8)), cloth)
			canvas.draw_rect(Rect2(p + Vector2(0, 5), Vector2(6, 3)), cloth.darkened(0.23))
			canvas.draw_rect(Rect2(p + Vector2(1, 8), Vector2(4, 1)), cloth.darkened(0.32))
	if id in ["kiosco", "tienda"]:
		canvas.draw_rect(Rect2(base + Vector2(5, 15), Vector2(38, 1)), trim)
		for i in 5:
			var x := 7 + 7 * i
			var color: Color = [MINT, GOLD, CREAM, Color("#fa7457"), Color("#7dabe1")][i]
			canvas.draw_rect(Rect2(base + Vector2(x, 10), Vector2(5, 5)), color)
			canvas.draw_rect(Rect2(base + Vector2(x + 1, 10), Vector2(3, 1)), CREAM)
			if id == "tienda":
				canvas.draw_rect(Rect2(base + Vector2(x, 17), Vector2(5, 6)), color.darkened(0.16))
				canvas.draw_rect(Rect2(base + Vector2(x, 17), Vector2(1, 6)), CREAM)
			else:
				canvas.draw_rect(Rect2(base + Vector2(x + 1, 18), Vector2(3, 5)), color)
				canvas.draw_rect(Rect2(base + Vector2(x + 2, 17), Vector2(1, 1)), CREAM)
	elif id == "cafe":
		canvas.draw_rect(Rect2(base + Vector2(26, 15), Vector2(9, 6)), CREAM, false, 2)
		canvas.draw_rect(Rect2(base + Vector2(14, 14), Vector2(16, 8)), CREAM)
		canvas.draw_rect(Rect2(base + Vector2(16, 15), Vector2(12, 2)), trim)
		for x in [18, 23, 28]:
			canvas.draw_rect(Rect2(base + Vector2(x, 10), Vector2(1, 3)), Color("#bcd9d2"))
	elif id == "pollo":
		for x in [9, 22, 35]:
			canvas.draw_rect(Rect2(base + Vector2(x + 2, 11), Vector2(3, 6)), CREAM)
			canvas.draw_rect(Rect2(base + Vector2(x, 15), Vector2(7, 7)), GOLD)
			canvas.draw_rect(Rect2(base + Vector2(x, 18), Vector2(7, 4)), Color("#de863f"))
	elif id == "comedor":
		for x in [7, 25]:
			canvas.draw_rect(Rect2(base + Vector2(x, 15), Vector2(15, 7)), Color("#9cb8b4"))
			canvas.draw_rect(Rect2(base + Vector2(x - 1, 14), Vector2(17, 2)), CREAM)
			canvas.draw_rect(Rect2(base + Vector2(x + 5, 12), Vector2(5, 2)), GOLD)


static func _copier(canvas: CanvasItem, base: Vector2) -> void:
	canvas.draw_rect(Rect2(base + Vector2(-2, -1), Vector2(52, 5)), Color("#b9d4f6"))
	canvas.draw_rect(Rect2(base + Vector2(17, 5), Vector2(14, 9)), CREAM)
	for y in [7, 9]:
		canvas.draw_rect(Rect2(base + Vector2(19, y), Vector2(9, 1)), INK)
	canvas.draw_rect(Rect2(base + Vector2(10, 12), Vector2(28, 9)), Color("#a3b9c9"))
	canvas.draw_rect(Rect2(base + Vector2(13, 16), Vector2(21, 4)), INK)
	canvas.draw_rect(Rect2(base + Vector2(16, 18), Vector2(15, 5)), CREAM)
	canvas.draw_rect(Rect2(base + Vector2(34, 13), Vector2(2, 2)), MINT)


static func _truck(canvas: CanvasItem, base: Vector2, trim: Color) -> void:
	canvas.draw_rect(Rect2(base + Vector2(47, 9), Vector2(14, 21)), INK)
	canvas.draw_rect(Rect2(base + Vector2(48, 10), Vector2(12, 19)), trim)
	canvas.draw_rect(Rect2(base + Vector2(49, 12), Vector2(10, 9)), Color("#8fc8d5"))
	canvas.draw_rect(Rect2(base + Vector2(59, 22), Vector2(7, 8)), trim)
	canvas.draw_rect(Rect2(base + Vector2(64, 23), Vector2(2, 3)), CREAM)
	for x in [7, 51]:
		canvas.draw_rect(Rect2(base + Vector2(x, 27), Vector2(9, 9)), INK)
		canvas.draw_rect(Rect2(base + Vector2(x + 2, 29), Vector2(5, 5)), Color("#b6c9c2"))
	for x in [8, 26]:
		canvas.draw_rect(Rect2(base + Vector2(x + 2, 11), Vector2(10, 10)), GOLD)
		canvas.draw_rect(Rect2(base + Vector2(x, 13), Vector2(14, 2)), GOLD)
		canvas.draw_rect(Rect2(base + Vector2(x, 15), Vector2(14, 2)), MINT)
		canvas.draw_rect(Rect2(base + Vector2(x, 17), Vector2(14, 2)), Color("#c96a3b"))
