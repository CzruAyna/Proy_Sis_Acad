extends RefCounted
## Original pixel geometry, inspired by the plan and reference photographs.
const Geo = preload("res://scripts/campus_cartography.gd")
const FONT = preload("res://assets/fonts/campus_pixel.fnt")


static func building(canvas: CanvasItem, data: Dictionary, view: Rect2 = Rect2()) -> void:
	var rect: Rect2 = data["rect"]
	var id := str(data["id"])
	var points: PackedVector2Array = data["footprint"]
	var roof_colors := [Color("#9a5e49"), Color("#796653"), Color("#59747a"), Color("#8b7456")]
	var roof: Color = roof_colors[posmod(id.hash(), roof_colors.size())]
	if id.begins_with("sis_"):
		# Metallic/ochre roofs seen in the campus satellite view, not career UI colour.
		roof = Color("#ad996e") if id in ["sis_a", "sis_b"] else Color("#89948d")
	elif id in ["fis_mat", "basicas"]:
		roof = Color("#557f94")
	elif id.begins_with("quirquincho"):
		roof = Color("#a49d82") if id.ends_with("quimica") else (Color("#8a9b98") if id.ends_with("fisica") else Color("#9c9f91"))
	# Extruded silhouette, facade and roof all follow the same footprint.
	canvas.draw_colored_polygon(_offset(points, Vector2(7, 18)), Color("#425447"))
	canvas.draw_colored_polygon(_offset(points, Vector2(0, 12)), Color("#c7ac77") if id.begins_with("sis_") else Color("#bb8662"))
	canvas.draw_colored_polygon(points, roof.darkened(0.25))
	var visible := rect if not view.has_area() else rect.intersection(view.grow(12))
	for y in range(maxi(int(rect.position.y + 4), floori(visible.position.y / 6) * 6), mini(int(rect.end.y - 2), ceili(visible.end.y)), 6):
		for x in range(maxi(int(rect.position.x + 4), floori(visible.position.x / 8) * 8), mini(int(rect.end.x - 2), ceili(visible.end.x)), 8):
			var point := Vector2(x, y)
			if Geometry2D.is_point_in_polygon(point, points):
				canvas.draw_rect(Rect2(point, Vector2(6, 3)), roof.lightened(0.08 if posmod(x + y, 3) else 0.18))
	# Edge highlights and glazing only belong to actual exterior segments.
	for index in range(points.size()):
		var a := points[index]
		var b := points[(index + 1) % points.size()]
		canvas.draw_line(a, b, roof.lightened(0.3), 2, false)
		if absf(a.y - b.y) < 1 and b.x < a.x:
			for x in range(int(b.x + 8), int(a.x - 8), 18):
				canvas.draw_rect(Rect2(x, a.y + 3, 11, 7), Color("#29444c"))
				canvas.draw_rect(Rect2(x + 4, a.y + 3, 2, 7), Color("#c8baa0"))
	var center := rect.get_center().snapped(Vector2(2, 2))
	if id in ["fis_mat", "basicas"]:
		for index in range(1, 4):
			var y := rect.position.y + rect.size.y * index / 4
			var a := Vector2(rect.position.x + 4, y)
			var b := Vector2(rect.end.x - 4, y)
			for x in range(int(a.x), int(b.x), 24):
				var p := Vector2(x, y)
				if Geometry2D.is_point_in_polygon(p, points) and (not view.has_area() or view.has_point(p)):
					canvas.draw_rect(Rect2(p, Vector2(16, 5)), Color("#d8c273"))
	elif id == "sis_a":
		# Staggered wings, network roof equipment, covered entry.
		canvas.draw_rect(Rect2(center - Vector2(10, 16), Vector2(20, 8)), Color("#bac5b9"))
		canvas.draw_line(center - Vector2(0, 8), center - Vector2(0, 26), Color("#c6d1c0"), 2)
	elif id == "sis_b":
		canvas.draw_rect(Rect2(rect.position + Vector2(8, 8), Vector2(20, rect.size.y - 16)), Color("#86a2a5"))
		for y in range(int(rect.position.y + 12), int(rect.end.y - 8), 10):
			canvas.draw_rect(Rect2(rect.position.x + 10, y, 16, 3), Color("#c3d3c9"))
	elif id == "sis_c":
		for y in range(int(rect.position.y + 10), int(rect.end.y - 6), 18):
			canvas.draw_rect(Rect2(rect.position.x + 9, y, rect.size.x - 18, 6), Color("#a2b1a9"))
	elif id == "sis_e":
		canvas.draw_rect(Rect2(center - Vector2(16, 8), Vector2(32, 16)), Color("#182e35"))
		canvas.draw_string(FONT, center + Vector2(-13, 4), "PLAY", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("#9fde98"))
	elif id == "coliseo":
		# Stepped barrel roof: a distinct volume rather than another classroom.
		for strip in range(6):
			var inset := absf(strip - 2.5) * 3
			canvas.draw_rect(Rect2(rect.position + Vector2(inset + 2, strip * rect.size.y / 6), Vector2(rect.size.x - inset * 2 - 4, rect.size.y / 6 - 1)), Color("#a6aaa0").darkened(absf(strip - 2.5) * 0.1))
	elif id == "decanato":
		canvas.draw_rect(Rect2(center - Vector2(14, 14), Vector2(28, 20)), Color("#cbb78d"))
		canvas.draw_rect(Rect2(center - Vector2(9, 10), Vector2(18, 12)), Color("#6d9197"))
	elif id.begins_with("quirquincho"):
		for strip in range(12):
			var x := rect.position.x + rect.size.x * strip / 12
			var shade := absf((strip + 0.5) / 12 - 0.5) * 0.6
			for y in range(int(rect.position.y + 8), int(rect.end.y - 8), 12):
				var p := Vector2(x + 4, y)
				if Geometry2D.is_point_in_polygon(p, points) and (not view.has_area() or view.grow(12).has_point(p)):
					canvas.draw_rect(Rect2(p, Vector2(rect.size.x / 12 - 3, 9)), roof.lightened(0.2 - shade))
		for rib in range(7):
			var line := PackedVector2Array()
			var x := rect.position.x + rect.size.x * (0.14 + rib * 0.12)
			for step in range(17):
				var t := step / 16.0
				line.append(Vector2(x + sin(t * PI) * (rib - 3) * 5, rect.position.y + rect.size.y * (0.15 + t * 0.7)).snapped(Vector2(2, 2)))
			canvas.draw_polyline(line, roof.lightened(0.28), 3, false)
		var symbol := "pH" if id.ends_with("quimica") else ("F=ma" if id.ends_with("fisica") else "x+y")
		canvas.draw_string(FONT, center - Vector2(18, 0), symbol, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#e9dfb9"))
	elif data["kind"] == "lab":
		# Industrial vents and skylights vary with the building's stable ID.
		for index in range(1 + posmod(id.hash(), 3)):
			var point := rect.position + Vector2(12 + index * 18, 12)
			if rect.grow(-6).has_point(point + Vector2(12, 12)):
				canvas.draw_rect(Rect2(point + Vector2(2, 3), Vector2(12, 9)), Color("#32434a"))
				canvas.draw_rect(Rect2(point, Vector2(12, 7)), Color("#a3bfc2"))


static func entrance(canvas: CanvasItem, block: Dictionary, active: bool) -> void:
	var door: Vector2 = block["door"]
	var top: bool = block.get("door_top", false)
	var p := door - Vector2(18, -1 if top else 28)
	# Some mapped wings stop short of the door. Join the threshold to the
	# nearest facade with paving, without changing the playable footprint.
	var outline: PackedVector2Array = block["footprint"]
	var closest := Vector2.INF
	for i in outline.size():
		var foot := Geometry2D.get_closest_point_to_segment(door, outline[i], outline[(i + 1) % outline.size()])
		if foot.distance_squared_to(door) < closest.distance_squared_to(door):
			closest = foot
	if door.distance_squared_to(closest) > 28 * 28:
		canvas.draw_line(door, closest, Color("#7d7058"), 32)
		canvas.draw_line(door, closest, Color("#d2bd96"), 27)
		canvas.draw_dashed_line(door, closest, Color("#a79172"), 21, 6, false)
	var dean: bool = block["id"] == "decanato"
	var trim := Color("#eabc68") if dean else (Color("#75bccd") if block["id"].begins_with("sis_") else Color("#83c7a6"))
	var stone := Color("#f1d6a3") if dean else Color("#ccc4a6")
	canvas.draw_rect(Rect2(p + Vector2(2, 4), Vector2(36, 27)), Color("#26374088"))
	canvas.draw_rect(Rect2(p, Vector2(36, 28)), Color("#1c3240"))
	canvas.draw_rect(Rect2(p + Vector2(-2, 0), Vector2(40, 5)), trim)
	for x in [2, 29]:
		canvas.draw_rect(Rect2(p + Vector2(x, 5), Vector2(5, 22)), stone)
		canvas.draw_rect(Rect2(p + Vector2(x - 1, 5), Vector2(7, 3)), stone.darkened(0.2))
		canvas.draw_rect(Rect2(p + Vector2(x - 1, 23), Vector2(7, 4)), stone.darkened(0.15))
	for x in [9, 19]:
		canvas.draw_rect(Rect2(p + Vector2(x, 8), Vector2(8, 18)), Color("#275b65"))
		canvas.draw_rect(Rect2(p + Vector2(x, 8), Vector2(8, 4)), Color("#70acac"))
		canvas.draw_rect(Rect2(p + Vector2(x + (5 if x == 9 else 1), 17), Vector2(2, 5)), Color("#ecda9e"))
	if dean:
		for step in 4:
			canvas.draw_rect(Rect2(p + Vector2(1 + step * 4, -2 * (step + 1)), Vector2(34 - step * 8, 2)), stone)
		canvas.draw_rect(Rect2(p + Vector2(16, -5), Vector2(4, 4)), Color("#916441"))
	var threshold := door - Vector2(15, 2)
	canvas.draw_rect(Rect2(threshold, Vector2(30, 5)), Color("#1e3238"))
	canvas.draw_rect(Rect2(threshold + Vector2(1, 1), Vector2(28, 3)), Color("#fff8a2") if active else Color("#77eac1"))
	if active:
		canvas.draw_rect(Rect2(p - Vector2(3, 1), Vector2(42, 30)), Color("#fff8a2"), false, 1)


static func _offset(points: PackedVector2Array, displacement: Vector2) -> PackedVector2Array:
	var shifted := PackedVector2Array()
	for point in points:
		shifted.append(point + displacement)
	return shifted


static func tree(canvas: CanvasItem, point: Vector2) -> void:
	var variation := posmod(int(point.x * 3 + point.y * 7), 5)
	var tall := variation in [1, 3]
	canvas.draw_rect(Rect2(point + Vector2(-10, 5), Vector2(25, 8)), Color("#526b50"))
	canvas.draw_rect(Rect2(point + Vector2(-2, -6), Vector2(4, 18)), Color("#786048"))
	if variation == 3:
		# Cypress / conifer, narrow and tall.
		for row in range(6):
			var half := float(row + 2) * 2
			canvas.draw_rect(Rect2(point + Vector2(-half, -40 + row * 6), Vector2(half * 2, 7)), Color("#314e48").lightened(0.04 * (5 - row)))
	else:
		var height := 36 if tall else 24
		var width := 18 if tall else (30 if variation == 2 else 24)
		var base := Color("#4c7050") if variation != 4 else Color("#7e8752")
		for row in range(5):
			var inset := 4 if row in [0, 4] else (0 if row == 2 else 2)
			canvas.draw_rect(Rect2(point + Vector2(-width * 0.5 + inset, -height + row * height / 5), Vector2(width - inset * 2, height / 5 + 1)), base.darkened(float(row) * 0.045))
		canvas.draw_rect(Rect2(point + Vector2(-width * 0.5 + 5, -height + 5), Vector2(6, 7)), base.lightened(0.15))
		if variation == 4:
			canvas.draw_line(point + Vector2(0, -4), point + Vector2(-6, -15), Color("#75664f"), 2, false)


static func court(canvas: CanvasItem, row: Array, rect: Rect2) -> void:
	var name := str(row[0])
	var field := rect.grow(-8)
	var ink := Color("#d6dac0")
	var football := name.begins_with("FÚTBOL")
	var tennis := name == "TENIS"
	var sand := name in ["FÚTBOL TIERRA", "VOLEIBOL"]
	var outline := Geo.shape("courts", name)
	if not outline.is_empty():
		var color := Color("#b29a74") if sand else (Color("#658351") if football else Color("#586f72"))
		canvas.draw_colored_polygon(outline, color)
		for index in range(outline.size()):
			canvas.draw_line(outline[index], outline[(index + 1) % outline.size()], ink, 2, false)
		if outline.size() == 4:
			var midpoint := (outline[0] + outline[2]) / 2
			var side := 0 if outline[0].distance_to(outline[1]) > outline[1].distance_to(outline[2]) else 1
			canvas.draw_line((outline[side] + outline[side + 1]) / 2, (outline[(side + 2) % 4] + outline[(side + 3) % 4]) / 2, ink, 2, false)
			canvas.draw_arc(midpoint, minf(rect.size.x, rect.size.y) * 0.09, 0, TAU, 24, ink, 2, false)
		return
	canvas.draw_rect(rect.grow(4), Color("#777d68"))
	canvas.draw_rect(rect, Color("#b29a74") if sand else (Color("#658351") if football else Color("#586f72")))
	if football and not sand:
		for strip in range(8):
			canvas.draw_rect(Rect2(rect.position + Vector2(strip * rect.size.x / 8, 0), Vector2(rect.size.x / 16, rect.size.y)), Color("#6c8b57"))
	canvas.draw_rect(field, ink, false, 2)
	if tennis:
		# Two separate tennis courts, each with service boxes and a net.
		for index in range(2):
			var sub := Rect2(field.position + Vector2(index * field.size.x / 2 + 6, 4), Vector2(field.size.x / 2 - 12, field.size.y - 8))
			canvas.draw_rect(sub, ink, false, 1)
			canvas.draw_rect(Rect2(sub.position + sub.size * Vector2(0.15, 0.2), sub.size * Vector2(0.7, 0.6)), ink, false, 1)
			canvas.draw_line(Vector2(sub.position.x, sub.get_center().y), Vector2(sub.end.x, sub.get_center().y), Color("#233e48"), 3, false)
			canvas.draw_line(sub.get_center() - Vector2(0, sub.size.y * 0.25), sub.get_center() + Vector2(0, sub.size.y * 0.25), ink, 1, false)
	else:
		canvas.draw_line(Vector2(field.get_center().x, field.position.y), Vector2(field.get_center().x, field.end.y), ink, 2, false)
		if football:
			canvas.draw_arc(field.get_center(), minf(field.size.x, field.size.y) * 0.16, 0, TAU, 16, ink, 2, false)
			for side in [0, 1]:
				var x := field.position.x if side == 0 else field.end.x - field.size.x * 0.16
				canvas.draw_rect(Rect2(x, field.position.y + field.size.y * 0.25, field.size.x * 0.16, field.size.y * 0.5), ink, false, 2)
				var goal_x := rect.position.x - 4 if side == 0 else rect.end.x - 2
				canvas.draw_rect(Rect2(goal_x, rect.get_center().y - 12, 6, 24), Color("#e4dfca"), false, 2)
		elif name == "VOLEIBOL":
			canvas.draw_line(Vector2(field.get_center().x, rect.position.y - 3), Vector2(field.get_center().x, rect.end.y + 3), Color("#30454a"), 3, false)
		else:
			for x in [field.position.x + 4, field.end.x - 4]:
				canvas.draw_rect(Rect2(x - 2, field.get_center().y - 7, 4, 14), Color("#e5d8b8"))
				canvas.draw_arc(Vector2(x, field.get_center().y), 13, -PI / 2, PI / 2, 12, ink, 1, false)
	# Bleachers and fence posts. Roofed courts keep an open cutaway to see play.
	for x in range(int(rect.position.x), int(rect.end.x), 18):
		canvas.draw_rect(Rect2(x, rect.position.y - 6, 2, 5), Color("#455956"))
	for step in range(3):
		canvas.draw_rect(Rect2(rect.position.x + 8, rect.end.y + 7 + step * 4, rect.size.x - 16, 3), Color("#aaa18a").darkened(step * 0.1))
	if name in ["POLIF. QUÍMICA", "POLIF. MINAS", "POLIF. CIVIL"]:
		var ridge := PackedVector2Array([rect.position + Vector2(-6, 8), rect.position + Vector2(8, -10), Vector2(rect.get_center().x, rect.position.y - 16), Vector2(rect.end.x - 8, rect.position.y - 10), Vector2(rect.end.x + 6, rect.position.y + 8)])
		canvas.draw_polyline(ridge, Color("#b8bcae"), 5, false)
		for x in [rect.position.x - 4, rect.end.x + 4]:
			canvas.draw_rect(Rect2(x, rect.position.y + 6, 3, rect.size.y), Color("#536a72"))
		if name == "POLIF. CIVIL":
			# Covered blue barrel visible in Google Maps; exact measurements pending.
			for strip in range(12):
				var amount := absf((strip + 0.5) / 12 - 0.5)
				var p := rect.position + Vector2(strip * rect.size.x / 12, 0)
				canvas.draw_rect(Rect2(p, Vector2(rect.size.x / 12 - 2, rect.size.y)), Color("#566b89").lightened(0.2 - amount * 0.5))
