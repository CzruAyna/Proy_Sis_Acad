extends SceneTree
## Verify measured sign rectangles using the same coordinates as the artwork.
const Signs = preload("res://scripts/campus_service_art.gd")
const Map = preload("res://scripts/campus_map.gd")
const World = preload("res://scripts/campus_world.gd")
const Daily = preload("res://scripts/campus_daily.gd")

var _count := 0
var _failures := 0


func _check(ok: bool, reason: String) -> void:
	_count += 1
	if not ok:
		push_error(reason)
		_failures += 1


func _initialize() -> void:
	for view in [Rect2(), Rect2(0, 0, 300, 120)]:
		var small := Signs.new(view, Vector2.ZERO, Vector2.INF, 152)
		small.add(Vector2.ZERO, "Sin espacio", Rect2(0, 0, 30, 20))
		_check(small.layout().is_empty(), "Una vista sin espacio espera a completar el ajuste del HUD.")
	var positions := World.vendor_positions().duplicate()
	positions.merge(World.service_positions())
	_check(positions.size() == Signs.STALLS.size(), "Cada puesto tiene una fachada.")
	for id in positions:
		_check(Signs.STALLS.has(id) and (Daily.VENDORS.has(id) or Daily.COPY_SHOPS.has(id)), "Servicio representado y operativo " + id)
	var spawn_view := Rect2(Map.SPAWN - Vector2(200, 130), Vector2(400, 260))
	var signs := Signs.new(spawn_view, Map.SPAWN, Vector2.INF, 70.2)
	for id in ["tienda", "pollo", "cafe", "camion"]:
		signs.add(positions[id], Signs.STALLS[id][0], Signs.stall_bounds(id, positions[id]))
	_check(signs.layout().size() == 5, "Al aparecer se distinguen el ingreso y los cuatro comercios exteriores.")
	for extent in [Vector2(300, 213), Vector2(400, 260), Vector2(480, 270)]:
		for id in positions:
			_scene(positions[id], Signs.STALLS[id][0], extent, positions)
		for block in Map.buildings():
			_scene(block["door"], block["name"], extent, positions)
	print("CAMPUS_SIGNS_TESTS: %d assertions, %d failures" % [_count, _failures])
	quit(0 if _failures == 0 else 1)


func _scene(goal: Vector2, title: String, extent: Vector2, positions: Dictionary) -> void:
	var player := goal + Vector2(0, 10)
	var view := Rect2(player - extent * 0.5, extent)
	var signs := Signs.new(view, player, goal, extent.y * 0.34)
	for block in Map.buildings():
		if view.grow(80).intersects(block["rect"]):
			signs.add_building(block)
	for id: String in positions:
		var bounds := Signs.stall_bounds(id, positions[id])
		if view.intersects(bounds):
			signs.add(positions[id], Signs.STALLS[id][0], bounds)
	var reserved := signs._taken.duplicate()
	var labels := signs.layout()
	_check(signs.layout() == labels, "Recalcular el rótulo conserva su posición.")
	_check(not labels.is_empty() and labels[0]["title"] == title, "Destino visible " + title + " " + str(extent))
	for item in labels:
		var box: Rect2 = item["box"]
		_check(signs._area.encloses(box), "Letrero completo dentro del campo visible")
		_check(not reserved.any(func(r: Rect2) -> bool: return r.intersects(box)), "Sin solapar al personaje, edificios, servicios ni otros letreros")
		reserved.append(box)
