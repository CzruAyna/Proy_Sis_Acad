extends RefCounted
## Illustrative proportions, not a surveyed institutional floor plan.
const TEACHING_ROOMS := ["classroom", "computer_lab", "physics_virtual"]
const CLASSROOM_SIZES := [Vector2(880, 624), Vector2(800, 720), Vector2(960, 640), Vector2(848, 672)]
const AISLE_HALF_WIDTH := 60
const FIRST_ROW := 184
const CHAIR_SIZE := Vector2i(34, 36)
const COMPUTER_SIZE := Vector2i(62, 48)
const CROSS_AISLE := 44

static var _cache: Dictionary = {}


static func make(kind: String, id: String, room: String) -> Dictionary:
	var key := kind + "/" + id + "/" + room
	if _cache.has(key):
		return _cache[key]
	var room_seed := key.hash()
	var variant := posmod(room_seed, CLASSROOM_SIZES.size())
	var extent := Vector2(576, 416)
	if kind == "classroom":
		extent = CLASSROOM_SIZES[variant]
	elif kind in ["computer_lab", "physics_virtual"]:
		extent = Vector2(912, 640) if variant % 2 == 0 else Vector2(832, 704)
	elif kind == "data_center":
		extent = Vector2(816, 600)
	elif kind in ["physics_lab", "chemistry_lab"]:
		extent = Vector2(800, 512)
	elif kind == "lab":
		extent = Vector2(640, 480)
	elif kind == "library":
		extent = Vector2(608, 480)
	elif kind == "office":
		extent = Vector2(560, 400)
	elif kind == "social":
		extent = Vector2(720, 480) if id == "comedor" else Vector2(576, 416)
	elif kind == "games_room":
		extent = Vector2(480, 320) # Preserve the minigame interaction stations.
	elif kind == "restroom":
		extent = Vector2(480, 320)
	var items: Array[Dictionary] = []
	var center := extent.x / 2
	if kind == "restroom":
		for x in [60, 144, 300, 384]:
			_add(items, "cabinet", Rect2(x, 88, 42, 74))
	elif kind in TEACHING_ROOMS:
		_furnish_classroom(items, kind, extent, room_seed)
	elif kind == "data_center":
		_add(items, "console", Rect2(center - 242, 98, 152, 44))
		_add(items, "console", Rect2(center + 90, 98, 152, 44))
		for y in [206, 320, 434]:
			for side in [-1, 1]:
				for col in 3:
					_add(items, "rack", Rect2(center + side * (118 + col * 88) - 29, y, 58, 62))
	elif kind in ["physics_lab", "chemistry_lab", "lab"]:
		for y in range(132, int(extent.y - 90), 42 + CROSS_AISLE):
			for side in [-1, 1]:
				_add(items, "experiment", Rect2(center - 222 if side < 0 else center + 82, y, 140, 42))
	elif kind == "library":
		for x in [54, 136, 414, 496]:
			_add(items, "books", Rect2(x, 112, 48, 196))
		_add(items, "bench", Rect2(56, 356, 142, 38))
		_add(items, "bench", Rect2(410, 356, 142, 38))
	elif kind == "office":
		_add(items, "counter", Rect2(60, 140, 148, 42))
		_add(items, "counter", Rect2(352, 140, 148, 42))
		_add(items, "cabinet", Rect2(52, 216, 42, 78))
		_add(items, "bench", Rect2(376, 270, 108, 36))
	elif kind == "social":
		if id == "comedor":
			for y in [140, 236, 332]:
				_add(items, "bench", Rect2(70, y, 192, 42))
				_add(items, "bench", Rect2(458, y, 192, 42))
		else:
			_add(items, "counter", Rect2(56, 140, 152, 42))
			_add(items, "bench", Rect2(370, 206, 140, 42))
			_add(items, "cabinet", Rect2(60, 234, 40, 72))
	if kind in ["physics_lab", "chemistry_lab", "lab"]:
		_add(items, "cabinet", Rect2(extent.x - 74, 44, 30, 44))
	if kind == "chemistry_lab":
		_add(items, "hood", Rect2(54, 46, 94, 34))
	elif kind == "physics_lab":
		_add(items, "experiment", Rect2(48, 46, 140, 34))
	elif id == "posta":
		_add(items, "bed", Rect2(340, 126, 160, 54))
	var obstacles: Array[Rect2] = []
	for item in items:
		obstacles.append(item["rect"])
		item.make_read_only()
	# Drawing and collisions share one layout for the entire session.
	items.make_read_only()
	obstacles.make_read_only()
	var layout := {"kind": kind, "id": id, "variant": variant, "size": extent, "items": items, "obstacles": obstacles,
		"panelled": kind == "classroom" and variant % 2 == 1,
		"spawn": Vector2(center, extent.y - 42), "exit": Vector2(center, extent.y - 34), "provisional": true}
	layout.make_read_only()
	_cache[key] = layout
	return layout


static func _add(items: Array[Dictionary], kind: String, rect: Rect2) -> void:
	items.append({"kind": kind, "rect": rect})


static func _furnish_classroom(items: Array[Dictionary], kind: String, extent: Vector2, room_seed: int) -> void:
	# A private stream makes the layout repeatable without changing gameplay rolls.
	var rng := RandomNumberGenerator.new()
	rng.seed = room_seed
	var computers := kind != "classroom"
	var center := extent.x * 0.5
	_add(items, "lectern", Rect2(74, 100, 114, 38))
	_add(items, "rack" if computers else "books", Rect2(extent.x - 144, 76, 78, 62))
	var station_size := COMPUTER_SIZE if computers else CHAIR_SIZE
	var row_pitch := station_size.y + CROSS_AISLE
	var rows := floori((extent.y - FIRST_ROW - station_size.y - 72) / row_pitch) + 1
	# Every slot contains the whole workstation, including its displaced seats.
	# Keep a cross aisle between rows and a clear route along each side wall.
	var columns := floori((center - AISLE_HALF_WIDTH - 68) / (80 if computers else 66))
	var pitch := floori((center - AISLE_HALF_WIDTH - 68) / columns)
	var width := station_size.x
	var omission := rng.randi_range(10, 34)
	for row in rows:
		var y := FIRST_ROW + row * row_pitch
		for side: int in [-1, 1]:
			var reserved := rng.randi_range(0, columns - 1)
			for col in columns:
				if col != reserved and rng.randi_range(0, 99) < omission:
					continue
				var offset := AISLE_HALF_WIDTH + col * pitch + rng.randi_range(2, pitch - width - 2)
				var x := center + offset if side > 0 else center - offset - width
				var rect := Rect2(x, y + rng.randi_range(-4, 4), width, station_size.y)
				if computers:
					items.append({"kind": "computer", "rect": rect,
						"seat_x": roundi(width * 0.5) + rng.randi_range(-5, 5), "detail": rng.randi_range(0, 5)})
				else:
					items.append({"kind": "tablet_chair", "rect": rect,
						"left_handed": rng.randi_range(0, 7) == 0, "detail": rng.randi_range(0, 5)})
