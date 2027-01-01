extends Control

signal progress_changed(state: Dictionary)
signal menu_requested
signal map_requested
signal activity_requested(building: Dictionary, room: String)
signal minigame_requested(id: String)
signal context_changed(text: String)
signal clock_changed(text: String)
signal landmark_requested(id: String)
signal actor_requested(id: String)
signal stairs_requested(id: String)
signal vendor_requested(id: String)
signal copies_requested(id: String)
signal bottle_found(message: String)
signal backpack_requested

const Map = preload("res://scripts/campus_map.gd")
const Neon = preload("res://scripts/neon_visuals.gd")
const Architecture = preload("res://scripts/campus_architecture.gd")
const ServiceArt = preload("res://scripts/campus_service_art.gd")
const GameTables = preload("res://scripts/minigame_preview.gd")
const Land = preload("res://scripts/campus_landscape.gd")
const Terrain = preload("res://scripts/campus_terrain.gd")
const Perimeter = preload("res://scripts/campus_perimeter.gd")
const Foliage = preload("res://scripts/campus_foliage.gd")
const LandmarkArt = preload("res://scripts/campus_landmark_art.gd")
const Cast = preload("res://scripts/campus_cast.gd")
const Floors = preload("res://scripts/campus_floor_plan.gd")
const RoomArt = preload("res://scripts/campus_room_art.gd")
const Scale = preload("res://scripts/campus_scale.gd")
const AmbientCast = preload("res://scripts/campus_life.gd")
const Collision = preload("res://scripts/campus_collision.gd")
const Daily = preload("res://scripts/campus_daily.gd")
const Labs = preload("res://scripts/campus_labs.gd")
const Classes = preload("res://scripts/campus_classes.gd")
const SPEED := Scale.WALK_SPEED
const PLAYER_RADIUS := Scale.FOOT_RADIUS
const MINUTES_PER_DAY := 1440
const LIGHTING_RATE := 4.0
const MORNING := 540.0
const DEAN_OFFICE := "decanato"
const ASSISTANT_OFFICE := "admin_sis"

var player := Map.SPAWN
var camera := Map.SPAWN
var room_id := ""
var room_name := ""
var floor_level := 0
var visited: Array[String] = []
var buildings: Array[Dictionary] = Map.buildings()
var facing := Vector2.DOWN
var stride := 0.0
var moving := false
var zoom := 2.0
var hud_bottom := 150.0
var paused := false
var _held: Dictionary = {}
var player_program := ""
var _last_context := ""
var _outside := Map.SPAWN
var _exterior_facing := Vector2.UP
var _tree_positions: Array[Vector2] = []
var _collision_building := ""
var _collision_room := ""
var _collision_floor := -1
var _interior_bounds := Rect2()
var _interior_walls: Array[Rect2] = []
var animations_enabled := true
var daily := Daily.new()
var lighting_minutes: float:
	get: return daily.minutes
	set(value): daily.minutes = value
var class_schedule: Array[Dictionary] = []
var destination := Vector2.INF
var _lesson: Dictionary = {}
var _board_lines := 0
static var _vendors: Dictionary = {}
static var _services: Dictionary = {}
static var _bottles: Dictionary = {}
var _ambient_phase := 0.0
var _ambient_tick := 0.0
var cast_instances: Array[Dictionary] = []
var ambient_cast := AmbientCast.new()
var _cast_tick := 0.0
var _context_tick := 0.0
var _progress_tick := 0.0
var _life_saved: Dictionary = {}
var life_enabled := true
var _life_revision := -1


func _ready() -> void:
	focus_mode = Control.FOCUS_ALL
	clip_contents = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_STOP
	_take_focus.call_deferred()
	_tree_positions = Foliage.all()
	ambient_cast.build(_can_stand_outside, _life_saved)
	cast_instances = ambient_cast.actors
	set_process(true)


func _take_focus() -> void:
	if is_inside_tree() and is_visible_in_tree():
		grab_focus()


func restore(saved: Dictionary) -> void:
	player = Map.SPAWN
	_exterior_facing = Vector2.UP
	facing = _exterior_facing
	room_id = ""
	room_name = ""
	floor_level = 0
	_life_saved = {}
	daily.restore(saved.get("daily"))
	visited.clear()
	var from_map := str(saved.get("map_id", ""))
	var version: Variant = saved.get("version")
	if from_map not in [Map.ID, Map.PREVIOUS_ID, Map.LEGACY_ID] or not (version is int or version is float) or version != 1:
		camera = player
		return
	if saved.get("life") is Dictionary:
		_life_saved = saved["life"].duplicate(true)
	var heading: Variant = saved.get("exterior_facing", [])
	if heading is Array and heading.size() == 2 and (heading[0] is float or heading[0] is int) and (heading[1] is float or heading[1] is int):
		var direction := Vector2(heading[0], heading[1])
		if direction.is_finite() and direction.length_squared() > 0.001:
			_exterior_facing = direction.normalized()
			facing = _exterior_facing
	AmbientCast.migrate_positions(_life_saved, from_map)
	var stored: Variant = saved.get("position", [])
	if stored is Array and stored.size() == 2 and (stored[0] is float or stored[0] is int) and (stored[1] is float or stored[1] is int):
		var point := Vector2(float(stored[0]), float(stored[1]))
		if point.is_finite():
			player = _safe_outside_position(Map.migrate_outside(point, from_map))
	var previous: Variant = saved.get("visited", [])
	if previous is Array:
		for id in previous:
			if id is String and not visited.has(id) and _valid_visit(id):
				visited.append(id)
	var building := Map.building(str(saved.get("room_id", "")))
	var stored_room := str(saved.get("room_name", ""))
	if not building.is_empty() and stored_room == Map.LEGACY_ROOMS.get(building["id"], "__none__"):
		stored_room = "" # Old whole-block interiors now resume in their corridor.
	if not building.is_empty() and (Map.room_floor(building["id"], stored_room) >= 0 or (stored_room.is_empty() and building["rooms"].size() > 1)):
		_outside = building["door"]
		room_id = building["id"]
		room_name = stored_room
		var stored_floor: Variant = saved.get("floor")
		if not room_name.is_empty():
			floor_level = Map.room_floor(room_id, room_name)
		elif (stored_floor is int or stored_floor is float) and is_finite(float(stored_floor)):
			floor_level = int(clampf(float(stored_floor), 0, Map.floor_count(room_id) - 1))
		player = Map.hall_spawn(room_id) if room_name.is_empty() else Map.room_spawn(room_id, room_name)
	camera = player


func _valid_visit(id: String) -> bool:
	var parts := id.split("/", true, 1)
	if parts.size() != 2:
		return false
	return parts[1] == Map.LEGACY_ROOMS.get(parts[0]) or Map.room_floor(parts[0], parts[1]) >= 0


func snapshot() -> Dictionary:
	var outside := player if room_id.is_empty() else _outside
	return {"version": 1, "map_id": Map.ID, "position": [outside.x, outside.y], "exterior_facing": [_exterior_facing.x, _exterior_facing.y], "room_id": room_id, "room_name": room_name, "floor": floor_level, "visited": visited.duplicate(), "life": ambient_cast.snapshot() if not ambient_cast.actors.is_empty() else _life_saved.duplicate(true), "daily": daily.snapshot()}


func _process(delta: float) -> void:
	if paused:
		return
	_advance_lighting(delta)
	var was_moving := moving
	var direction := Vector2(float(_pressed(KEY_D) or _pressed(KEY_RIGHT)) - float(_pressed(KEY_A) or _pressed(KEY_LEFT)), float(_pressed(KEY_S) or _pressed(KEY_DOWN)) - float(_pressed(KEY_W) or _pressed(KEY_UP)))
	move_player(direction, delta, _pressed(KEY_SHIFT))
	_context_tick += delta
	_progress_tick += delta
	if _context_tick >= 0.1:
		_context_tick = 0
		var current := interaction_text()
		if current != _last_context:
			_last_context = current
			context_changed.emit(current)
	if moving or was_moving:
		queue_redraw()
	if life_enabled:
		_cast_tick += delta
		if _cast_tick >= 0.1:
			var outdoor_player := player if room_id.is_empty() else Vector2.INF
			if ambient_cast.advance(_cast_tick, outdoor_player):
				queue_redraw()
			if ambient_cast.state_revision != _life_revision:
				_life_revision = ambient_cast.state_revision
				if not room_id.is_empty():
					queue_redraw()
			_cast_tick = 0
	if animations_enabled and room_id.is_empty():
		_ambient_tick += delta
		var previous_frame := floori(_ambient_phase * 20)
		_ambient_phase += delta
		if floori(_ambient_phase * 20) != previous_frame and Perimeter.near_road(camera, 360):
			queue_redraw()
		if _ambient_tick > 0.2:
			_ambient_tick = 0
			if Terrain.lawn_near(camera):
				queue_redraw()
			for fountain in Land.fountains():
				if player.distance_to(fountain["point"]) < 420:
					queue_redraw()
			if Terrain._bounds(Land.polygon(Land.POND)).grow(420).has_point(player):
				queue_redraw()


func _advance_lighting(delta: float) -> void:
	var previous := floori(lighting_minutes)
	daily.advance(delta * LIGHTING_RATE)
	if floori(lighting_minutes) != previous:
		clock_changed.emit(clock_text())
		if animations_enabled and room_id.is_empty():
			queue_redraw()
		if room_id in [Classes.BUILDING, "fis_mat"]:
			_update_lesson()


func _update_lesson() -> void:
	var lesson := Classes.active(class_schedule, room_name, daily.minutes) if room_id in [Classes.BUILDING, "fis_mat"] else {}
	var count := 0 if lesson.is_empty() or daily.needs_glasses() else Classes.visible_lines(lesson, daily.minutes)
	if lesson != _lesson or count != _board_lines:
		_lesson = lesson
		_board_lines = count
		queue_redraw()


func clock_text() -> String:
	var minute := posmod(floori(lighting_minutes), MINUTES_PER_DAY)
	return "Día %d · %02d:%02d" % [floori(lighting_minutes / MINUTES_PER_DAY) + 1, minute / 60, minute % 60]


func _night_strength() -> float:
	var minute := fposmod(lighting_minutes, MINUTES_PER_DAY)
	var daylight := smoothstep(300.0, 435.0, minute) * (1.0 - smoothstep(1050.0, 1200.0, minute))
	return 1.0 - daylight


func _pressed(key: Key) -> bool:
	return bool(_held.get(key, false))


func _input(event: InputEvent) -> void:
	if paused or not is_visible_in_tree():
		return
	if event is InputEventKey:
		var key: int = event.physical_keycode if event.physical_keycode != 0 else event.keycode
		if key in [KEY_W, KEY_A, KEY_S, KEY_D, KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT, KEY_SHIFT]:
			_held[key] = event.pressed
			get_viewport().set_input_as_handled()
		if event.pressed and not event.echo:
			if key in [KEY_E, KEY_ENTER]:
				get_viewport().set_input_as_handled()
				interact()
			elif key in [KEY_P, KEY_ESCAPE]:
				_held.clear()
				paused = true
				get_viewport().set_input_as_handled()
				menu_requested.emit()
			elif key == KEY_M:
				_held.clear()
				paused = true
				get_viewport().set_input_as_handled()
				map_requested.emit()
			elif key in [KEY_TAB, KEY_B]:
				_held.clear()
				paused = true
				get_viewport().set_input_as_handled()
				backpack_requested.emit()


func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT]:
		_held.clear()


func move_player(direction: Vector2, delta: float, running: bool = false) -> void:
	if paused or not direction.is_finite() or not is_finite(delta) or delta <= 0:
		return
	var speed := SPEED if room_id.is_empty() else Scale.INDOOR_SPEED
	if maxf(daily.hunger, daily.thirst) >= 85.0:
		speed *= 0.82
	var motion := direction.limit_length() * speed * (Scale.RUN_MULTIPLIER if running else 1.0) * minf(delta, 0.1)
	moving = motion.length_squared() > 0.001
	if moving:
		facing = direction.normalized()
		if room_id.is_empty():
			_exterior_facing = facing
		stride += motion.length() * (0.24 if room_id.is_empty() else 0.12)
		var steps := maxi(1, ceili(motion.length() / 4.0))
		var offset := motion / float(steps)
		for step in range(steps):
			if offset.x != 0:
				var candidate := player + Vector2(offset.x, 0)
				if _can_stand(candidate):
					player = candidate
			if offset.y != 0:
				var candidate := player + Vector2(0, offset.y)
				if _can_stand(candidate):
					player = candidate
		if _progress_tick >= 0.25:
			_progress_tick = 0
			progress_changed.emit(snapshot())
	camera = player.round()


func _can_stand(point: Vector2) -> bool:
	if not point.is_finite():
		return false
	if room_id.is_empty():
		return _can_stand_outside(point)
	if _collision_building != room_id or _collision_room != room_name or _collision_floor != floor_level:
		var extent := Map.hall_size(room_id) if room_name.is_empty() else Map.room_size(room_id, room_name)
		_interior_bounds = Rect2(Vector2(22, 30), extent - Vector2(44, 50)).grow(-PLAYER_RADIUS)
		_interior_walls = Map.interior_obstacles(room_id, room_name, floor_level).duplicate()
		for index in range(_interior_walls.size()):
			_interior_walls[index] = _interior_walls[index].grow(PLAYER_RADIUS)
		_collision_building = room_id
		_collision_room = room_name
		_collision_floor = floor_level
	if not _interior_bounds.has_point(point):
		return false
	for obstacle in _interior_walls:
		if obstacle.has_point(point):
			return false
	return true


func _can_stand_outside(point: Vector2, radius: float = Scale.OUTDOOR_RADIUS) -> bool:
	return Collision.can_stand(point, radius)


static func _safe_outside_position(point: Vector2) -> Vector2:
	if Collision.can_stand(point):
		return point
	# An older, smaller footprint may have stood too close to a wall.
	for radius in [8, 16, 24, 32, 48, 64]:
		for index in range(8):
			var candidate: Vector2 = (point + Vector2.from_angle(index * TAU / 8) * float(radius)).snapped(Vector2(2, 2))
			if Collision.can_stand(candidate):
				return candidate
	return Map.SPAWN


func nearby_building() -> Dictionary:
	var closest := {}
	var distance := Scale.OUTDOOR_REACH * Scale.OUTDOOR_REACH
	for building in buildings:
		var candidate := player.distance_squared_to(building["door"])
		if candidate < distance:
			closest = building
			distance = candidate
	return closest


func interaction_text() -> String:
	if not room_id.is_empty():
		if room_name.is_empty():
			if player.distance_to(Map.hall_exit(room_id)) < 36:
				return "E · Salir al campus · Camina por el pasillo para elegir aula"
			if _near_stairs():
				return "E · Escalera · %s · %s recreados" % [Map.floor_label(floor_level), Map.levels_label(room_id)]
			var space := nearby_room()
			return "E · Entrar a " + str(space["name"]) if not space.is_empty() else "Pasillo · Acércate a una puerta iluminada y pulsa E"
		if player.distance_to(Map.room_exit(room_id, room_name)) < 36:
			return "E · Volver al pasillo" if Map.building(room_id)["rooms"].size() > 1 else "E · Salir al campus"
		if Map.room_kind(room_id, room_name) == "games_room":
			var station := nearby_game()
			if not station.is_empty():
				return "E · Ver mesa de " + str(station["title"])
			return "Sala de juegos · Acércate a una mesa o al cartel del fondo"
		var action := _indoor_action()
		if not action.is_empty():
			return "E · " + action
		var feature := nearby_feature()
		if not feature.is_empty():
			return "E · " + str(feature["title"])
		if room_name == Map.DATA_ROOM:
			return "Centro de datos · Acércate a las consolas del fondo"
		return room_name + " · Acércate al tablero o a la puerta"
	var building := nearby_building()
	if not building.is_empty():
		return "E · Entrar a %s · %s en el juego" % [building["name"], Map.levels_label(building["id"])]
	var copies := _closest_stall(service_positions())
	if not copies.is_empty():
		return "E · " + str(Daily.COPY_SHOPS[copies])
	var vendor := nearby_vendor()
	if not vendor.is_empty():
		return "E · " + str(Daily.VENDORS[vendor][0])
	var feature := nearby_feature()
	if not feature.is_empty():
		return "E · " + str(feature.get("title", "Conocer este diseño"))
	return "Acércate a una puerta o a un puesto y pulsa E"


# The hint and the key must always pick the same action, even near a classmate.
func _indoor_action() -> String:
	var kind := Map.room_kind(room_id, room_name)
	if player.y < 150:
		if kind == "data_center":
			return "Operar las consolas del centro de datos"
		if room_id in [Classes.BUILDING, "fis_mat"] and kind in ["classroom", "physics_virtual"]:
			return "Horario y pizarra del aula"
		if kind in ["computer_lab", "physics_lab", "chemistry_lab"]:
			return "Consultar práctica de laboratorio"
	if player.y >= 92:
		return ""
	if room_id == DEAN_OFFICE:
		return "Trámites en Decanato"
	if room_id == ASSISTANT_OFFICE:
		return "Auxiliaturas en Dirección de Carrera"
	return "Consultar actividades del bloque"


func interact() -> void:
	if paused:
		return
	if not room_id.is_empty():
		if room_name.is_empty():
			if player.distance_to(Map.hall_exit(room_id)) < 36:
				leave_room()
			elif _near_stairs():
				paused = true
				_held.clear()
				stairs_requested.emit(room_id)
			else:
				var space := nearby_room()
				if not space.is_empty():
					enter_room(room_id, str(space["name"]))
		elif player.distance_to(Map.room_exit(room_id, room_name)) < 36:
			if Map.building(room_id)["rooms"].size() > 1:
				return_to_hall()
			else:
				leave_room()
		else:
			var station := nearby_game()
			var action := _indoor_action()
			var feature := nearby_feature()
			if station.is_empty() and action.is_empty() and feature.is_empty():
				return
			paused = true
			_held.clear()
			if not station.is_empty():
				minigame_requested.emit(str(station["id"]))
			elif not action.is_empty():
				activity_requested.emit(Map.building(room_id), room_name)
			else:
				actor_requested.emit(feature["id"])
	else:
		var building := nearby_building()
		if not building.is_empty():
			enter_building(str(building["id"]))
		else:
			var copies := _closest_stall(service_positions())
			if not copies.is_empty():
				paused = true
				_held.clear()
				copies_requested.emit(copies)
				return
			var vendor := nearby_vendor()
			if not vendor.is_empty():
				paused = true
				_held.clear()
				vendor_requested.emit(vendor)
				return
			var feature := nearby_feature()
			if not feature.is_empty():
				paused = true
				_held.clear()
				if feature["kind"] == "bottle":
					var message := daily.collect_bottle(feature["id"], ambient_cast.seed_value)
					progress_changed.emit(snapshot())
					bottle_found.emit(message)
				elif feature["kind"] == "statue":
					landmark_requested.emit(feature["id"])
				else:
					actor_requested.emit(feature["id"])


static func bottle_positions() -> Dictionary:
	if _bottles.is_empty():
		_bottles = {
			"vidrio_verde": _safe_outside_position(Map.building("comedor")["door"] + Vector2(-86, 52)),
			"vidrio_ambar": _safe_outside_position(Map.building("minas")["door"] + Vector2(72, 46)),
			"dorada": _safe_outside_position(Map.building("civil")["door"] + Vector2(142, 110))
		}
	return _bottles


static func vendor_positions() -> Dictionary:
	if _vendors.is_empty():
		var gate := Perimeter.gate()
		_vendors = {
			"comedor": _safe_outside_position(Vector2(Map.building("comedor")["door"]) + Vector2(78, 26)),
			"kiosco": _safe_outside_position(gate + Vector2(82, -70)),
			"pollo": _safe_outside_position(gate + Vector2(-82, 94)),
			"cafe": _safe_outside_position(gate + Vector2(89, 94)),
			"tienda": _safe_outside_position(gate + Vector2(-176, 100)),
			"camion": _safe_outside_position(gate + Vector2(180, 77))
		}
	return _vendors


static func service_positions() -> Dictionary:
	if _services.is_empty():
		_services = {
			"fotocopias": _safe_outside_position(Map.building(DEAN_OFFICE)["door"] + Vector2(-92, 60)),
			"copias_basicas": _safe_outside_position(Map.building(Classes.BUILDING)["door"] + Vector2(96, 58))
		}
	return _services


func nearby_vendor() -> String:
	return _closest_stall(vendor_positions())


func _closest_stall(positions: Dictionary) -> String:
	var best := 42.0 * 42.0
	var found := ""
	for id: String in positions:
		var distance := player.distance_squared_to(positions[id])
		if distance < best:
			best = distance
			found = id
	return found


func _classmate_point(index: int) -> Vector2:
	var x := Map.room_size(room_id, room_name).x * 0.5
	return Vector2(x + (-38 if index % 2 == 0 else 38), 202 + (index / 2) * 92)


func nearby_feature() -> Dictionary:
	if not room_id.is_empty():
		var count := 0
		for actor in cast_instances:
			if actor.get("state", "") == "CLASS" and actor["building_id"] == room_id and actor["room_name"] == room_name:
				var point := _classmate_point(count)
				if player.distance_to(point) < 45:
					return {"kind": "actor", "id": actor["instance_id"], "title": "Conversar · clase simulada"}
				count += 1
				if count == 4:
					break
		return {}
	for id in bottle_positions():
		if not daily.finds.has(id) and player.distance_to(bottle_positions()[id]) < Scale.OUTDOOR_REACH:
			return {"id": id, "kind": "bottle", "title": "Recoger botella"}
	for item in Land.landmarks():
		if player.distance_to(item["approach"]) < Scale.OUTDOOR_REACH:
			return item
	for item in cast_instances:
		if item.get("state", "WAIT") != "CLASS" and player.distance_to(item["point"]) < Scale.OUTDOOR_REACH:
			return {"kind": "actor", "id": item["instance_id"], "title": "Acariciar compañero" if ambient_cast.is_dog(item) else "Conversar · rutina simulada"}
	return {}


func _near_stairs() -> bool:
	return not room_id.is_empty() and room_name.is_empty() and Map.floor_count(room_id) > 1 and player.distance_to(Vector2(360, Map.hall_size(room_id).y - 108)) < 32


func nearby_room() -> Dictionary:
	for space in Map.hall_rooms(room_id, floor_level):
		if player.distance_to(space["door"]) < 30:
			return space
	return {}


func nearby_game() -> Dictionary:
	if room_id != "sis_e" or room_name.is_empty():
		return {}
	for station in Map.game_stations():
		if player.distance_to(station["approach"]) < 32:
			return station
	return {}


func enter_building(id: String) -> bool:
	var building := Map.building(id)
	if building.is_empty():
		return false
	if building["rooms"].size() == 1:
		return enter_room(id, str(building["rooms"][0]))
	_outside = building["door"]
	room_id = id
	room_name = ""
	floor_level = 0
	player = Map.hall_spawn(id)
	camera = player
	_held.clear()
	progress_changed.emit(snapshot())
	_last_context = interaction_text()
	context_changed.emit(_last_context)
	queue_redraw()
	return true


func return_to_hall() -> void:
	var previous_room := room_name
	if room_id.is_empty() or Map.building(room_id).get("rooms", []).size() < 2:
		return
	room_name = ""
	_update_lesson()
	player = Map.hall_spawn(room_id)
	for space in Map.hall_rooms(room_id, floor_level):
		if space["name"] == previous_room:
			player = space["door"]
			break
	camera = player
	_held.clear()
	progress_changed.emit(snapshot())
	_last_context = interaction_text()
	context_changed.emit(_last_context)
	queue_redraw()


func enter_room(id: String, selected_room: String) -> bool:
	var building := Map.building(id)
	var level := Map.room_floor(id, selected_room)
	if building.is_empty() or level < 0:
		return false
	_outside = building["door"]
	room_id = id
	room_name = selected_room
	_update_lesson()
	floor_level = level
	player = Map.room_spawn(id, selected_room)
	camera = player
	var visit := id + "/" + room_name
	if not visited.has(visit):
		visited.append(visit)
	_held.clear()
	progress_changed.emit(snapshot())
	_last_context = interaction_text()
	context_changed.emit(_last_context)
	queue_redraw()
	return true


func leave_room() -> void:
	room_id = ""
	room_name = ""
	floor_level = 0
	player = _outside
	camera = player
	_held.clear()
	progress_changed.emit(snapshot())
	_last_context = interaction_text()
	context_changed.emit(_last_context)
	queue_redraw()


func change_floor(level: int) -> bool:
	if not _near_stairs() or level < 0 or level >= Map.floor_count(room_id) or absi(level - floor_level) != 1:
		return false
	floor_level = level
	player = Vector2(360, Map.hall_size(room_id).y - 108)
	camera = player
	_held.clear()
	progress_changed.emit(snapshot())
	_last_context = interaction_text()
	context_changed.emit(_last_context)
	queue_redraw()
	return true


func _draw() -> void:
	if size.x < 16 or size.y < 16:
		return
	draw_rect(Rect2(Vector2.ZERO, size), Color("#0c1720"))
	zoom = maxf(2, floorf(minf(size.x / 420.0, size.y / 220.0)))
	if room_id.is_empty():
		zoom += 1
	var world_size := Map.SIZE if room_id.is_empty() else (Map.hall_size(room_id) if room_name.is_empty() else Map.room_size(room_id, room_name))
	var extent := size / zoom
	var origin := camera - extent * 0.5
	origin.x = clampf(origin.x, minf(0, (world_size.x - extent.x) * 0.5), maxf(0, world_size.x - extent.x))
	if room_id.is_empty():
		origin.y = clampf(origin.y, 0, maxf(0, world_size.y - extent.y))
	else:
		# Reserve screen space for status and key hints above the room and below its exit.
		var top := hud_bottom / zoom
		var bottom := 108.0 / zoom
		origin.y = clampf(origin.y + (bottom - top) * 0.5, -top, maxf(-top, world_size.y - extent.y + bottom))
		# Keep the whole board below the HUD as the player approaches it.
		if not room_name.is_empty() and camera.y < 260:
			var limit := minf(150.0, extent.y - top - bottom - 4)
			origin.y = lerpf(-top, origin.y, smoothstep(limit, 260, camera.y))
	draw_set_transform((-origin * zoom).round(), 0, Vector2.ONE * zoom)
	if room_id.is_empty():
		_draw_campus(Rect2(origin, extent))
	elif room_name.is_empty():
		_draw_hall()
	else:
		_draw_room()
	_draw_player()
	draw_set_transform(Vector2.ZERO)
	if animations_enabled and room_id.is_empty():
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.07, 0.12, 0.29, _night_strength() * 0.48))
	if room_id.is_empty():
		_draw_minimap()


func _draw_minimap() -> void:
	var width := clampf(size.x * 0.22, 160, 252)
	var rect := Rect2(Vector2(size.x - width - 14, 32), Vector2(width, width * Map.SIZE.y / Map.SIZE.x))
	draw_rect(Rect2(rect.position - Vector2(2, 23), Vector2(width + 4, 24)), Color("#162e31"))
	draw_string(Neon.PIXEL_FONT, rect.position + Vector2(4, -5), "MINIMAPA   N →", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)
	draw_rect(rect.grow(2), Color("#efc66b"))
	draw_rect(rect, Color("#162e31"))
	draw_rect(Rect2(rect.position.x - 2, rect.end.y + 2, width + 4, 21), Color("#162e31"))
	draw_string(Neon.PIXEL_FONT, Vector2(rect.position.x + 5, rect.end.y + 17), "Tú" + ("    • Objetivo" if destination.is_finite() else ""), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)
	var scale_map := rect.size / Map.SIZE
	for block in buildings:
		var footprint: Rect2 = block["rect"]
		draw_rect(Rect2(rect.position + footprint.position * scale_map, footprint.size * scale_map), Color("#729a87"))
	var here := player
	if destination.is_finite():
		var goal := rect.position + destination * scale_map
		draw_line(rect.position + here * scale_map, goal, Color("#cbb77f"), 1)
		draw_circle(goal, 4, Color("#ffbd50"))
	var marker := rect.position + here * scale_map
	var direction := facing
	draw_colored_polygon(PackedVector2Array([marker + direction * 7, marker - direction * 4 + direction.orthogonal() * 4, marker - direction * 4 - direction.orthogonal() * 4]), Color.WHITE)
	for i in 3:
		draw_rect(Rect2(0, i * 6, 18 - i * 6, 6), Color.BLACK)
		draw_rect(Rect2(size.x - 18 + i * 6, size.y - (i + 1) * 6, 18 - i * 6, 6), Color.BLACK)


func _draw_campus(view: Rect2) -> void:
	var signs := ServiceArt.new(view, player, destination, maxf(hud_bottom / zoom + 3, view.size.y * 0.27))
	Terrain.draw(self, view, _ambient_phase if animations_enabled else 0)
	Perimeter.draw_traffic(self, view, _ambient_phase if animations_enabled else 0)
	for row in Map.COURTS:
		var rect := Map.court_rect(row)
		if not view.intersects(rect):
			continue
		Architecture.court(self, row, rect)
		var corner := rect.position + Vector2(10, 16)
		signs.add(corner, str(row[0]), Rect2(corner, Vector2(4, 4)))
	for building in buildings:
		var rect: Rect2 = building["rect"]
		if not view.grow(80).intersects(rect):
			continue
		_draw_building(building, view)
		signs.add_building(building)
	for id in bottle_positions():
		var spot: Vector2 = bottle_positions()[id]
		if daily.finds.has(id) or not view.grow(12).has_point(spot):
			continue
		var glass := Color("#dab53b") if id == "dorada" else (Color("#538c6c") if id == "vidrio_verde" else Color("#ad7249"))
		draw_rect(Rect2(spot + Vector2(-2, -6), Vector2(5, 7)), glass.darkened(0.22))
		draw_rect(Rect2(spot + Vector2(-1, -10), Vector2(2, 4)), glass)
		draw_rect(Rect2(spot + Vector2(-1, -5), Vector2(1, 4)), glass.lightened(0.4))
	for point in Foliage.visible(view):
		Architecture.tree(self, point)
	for item in Land.landmarks():
		if view.grow(90).has_point(item["point"]):
			draw_texture_rect(LandmarkArt.texture(item["id"]), Rect2(item["point"] - Vector2(14, 32), Vector2(28, 34)), false)
	for item in cast_instances:
		if item.get("state", "WAIT") == "CLASS":
			continue
		if view.grow(44).has_point(item["point"]):
			var dog := ambient_cast.is_dog(item)
			var extent := Scale.DOG_SIZE if dog else Scale.NPC_SIZE
			var destination := Rect2(item["point"] - Vector2(extent.x * 0.5, extent.y - 2), extent)
			var direction: Vector2 = item.get("facing", Vector2.DOWN)
			if direction.x < -0.4:
				destination.size.x *= -1
			var frame := int(item.get("stride", 0.0)) % 2 if item.get("moving", false) and animations_enabled else 0
			draw_texture_rect(Cast.texture(item["id"], frame, direction.y < -0.4), destination, false)
			if item.get("state", "") == "PET":
				for offset in [Vector2(-4, -34), Vector2(2, -34), Vector2(-6, -32), Vector2(4, -32), Vector2(-4, -30), Vector2(2, -30), Vector2(-2, -28), Vector2(0, -28), Vector2(0, -26)]:
					draw_rect(Rect2(Vector2(item["point"]) + offset, Vector2(3, 3)), Color("#f2c477"))
	signs.draw_stalls(self, view, vendor_positions())
	signs.draw_stalls(self, view, service_positions())
	if destination.is_finite() and view.grow(30).has_point(destination):
		# A ground marker leaves the sign and the interaction target visible.
		for side in [-1, 1]:
			var tip := destination + Vector2(14 * side, 4)
			for index in 4:
				draw_rect(Rect2(tip + Vector2(index * 2 * side, -index * 2), Vector2(2, 4 * index + 2)), ServiceArt.GOLD)
	signs.draw_signs(self)


func _draw_building(building: Dictionary, view: Rect2) -> void:
	Architecture.building(self, building, view)
	var door: Vector2 = building["door"]
	if view.grow(40).has_point(door):
		Architecture.entrance(self, building, player.distance_to(door) < Scale.OUTDOOR_REACH)


func _draw_room() -> void:
	var building := Map.building(room_id)
	var kind := Map.room_kind(room_id, room_name)
	var layout := Map.room_layout(room_id, room_name)
	var lines: Array = _lesson.get("lines", []).slice(0, _board_lines)
	var subject := str(_lesson.get("code", ""))
	if _lesson.is_empty() and room_id in [Classes.BUILDING, "fis_mat"]:
		for row in class_schedule:
			if row["room"] == room_name:
				subject = str(row["code"])
				lines = ["Próxima sesión · " + subject, Classes.timing(row), "E · Consultar horario y esperar"]
				break
	if daily.needs_glasses() and (not _lesson.is_empty() or Labs.LESSONS.has(room_name)):
		lines = ["Necesitas lentes · Pulsa E para pedirlos"]
		subject = ""
	RoomArt.draw(self, layout, room_name, lines, subject)
	if not _lesson.is_empty():
		var lectern := Vector2(layout["size"].x / 2 + 130, 142)
		draw_texture_rect(Cast.texture("personal_docente"), Rect2(lectern - Vector2(12, 30), Vector2(24, 32)), false)
	var count := 0
	for actor in cast_instances:
		if actor.get("state", "") == "CLASS" and actor["building_id"] == room_id and actor["room_name"] == room_name:
			var point := _classmate_point(count)
			draw_texture_rect(Cast.texture(actor["id"]), Rect2(point - Vector2(12, 30), Vector2(24, 32)), false)
			count += 1
			if count == 4:
				break
	if kind == "games_room":
		_draw_games_room()
		return
	var cue := "E: ACTIVIDADES"
	if room_id == DEAN_OFFICE:
		cue = "E: TRÁMITES"
	elif room_id == ASSISTANT_OFFICE:
		cue = "E: AUXILIATURAS"
	if kind not in ["classroom", "computer_lab", "physics_virtual", "data_center", "physics_lab", "chemistry_lab"]:
		_sign(Vector2(40, 52), room_name, 10)
		_sign(Vector2(32, 80), cue, 10)
	var exit := Map.room_exit(room_id, room_name)
	draw_rect(Rect2(exit + Vector2(-18, 6), Vector2(36, 16)), Color("#6ddab9"))
	_sign(exit + Vector2(-20, 4), "PASILLO" if building["rooms"].size() > 1 else "SALIR", 10)


func _draw_games_room() -> void:
	_sign(Vector2(174, 48), "SALA DE JUEGOS · E", 10)
	for station in Map.game_stations():
		var rect: Rect2 = station["rect"]
		GameTables.draw_table(self, rect, str(station["id"]))
		_sign(rect.position + Vector2(0, -8), str(station["title"]).to_upper(), 9)
		if player.distance_to(station["approach"]) < 32:
			draw_rect(rect.grow(3), Color("#f2e8a5"), false, 2)
	# Lamps stay clear of the walkable central aisle.
	for x in [52, 408]:
		draw_rect(Rect2(x, 42, 18, 4), Color("#f5dea0"))
	_sign(Vector2(152, 67), "E: ELIGE UNA MESA", 9)
	draw_rect(Rect2(222, 292, 36, 16), Color("#6ddab9"))
	_sign(Vector2(220, 290), "SALIR", 10)


func _draw_hall() -> void:
	var extent := Map.hall_size(room_id)
	draw_rect(Rect2(Vector2.ZERO, extent), Color("#15212b"))
	draw_rect(Rect2(20, 28, 680, extent.y - 44), Color("#a1a394"))
	for y in range(36, int(extent.y - 24), 16):
		for x in range(28, 694, 16):
			draw_rect(Rect2(x, y, 15, 15), Color("#adb0a0") if (x + y) % 32 == 0 else Color("#989f96"))
	draw_rect(Rect2(22, 24, 676, 16), Color("#666c69"))
	var heading := "%s · %s · %s" % [Map.building(room_id)["name"], Map.floor_label(floor_level), Map.levels_label(room_id)]
	var heading_width := Neon.PIXEL_FONT.get_string_size(heading, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
	_sign(Vector2(360 - heading_width * 0.5, 22), heading, 11)
	for space in Map.hall_rooms(room_id, floor_level):
		var rect: Rect2 = space["rect"]
		draw_rect(Rect2(rect.position + Vector2(2, 4), rect.size), Color("#6e7368"))
		draw_rect(rect, Color("#777b70"))
		draw_rect(rect.grow(-5), Color("#c0b99b"))
		var caption := str(space["name"])
		var caption_width := Neon.PIXEL_FONT.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
		var caption_x := rect.end.x - caption_width - 18 if rect.position.x < 360 else rect.position.x + 12
		_sign(Vector2(caption_x, rect.position.y + 20), caption, 11)
		for column in range(4):
			var p := rect.position + Vector2(24 + column * 52, 42)
			draw_rect(Rect2(p, Vector2(30, 13)), Color("#92765a"))
			draw_rect(Rect2(p + Vector2(7, -6), Vector2(16, 10)), Color("#46666e") if Map.room_kind(room_id, caption) in ["computer_lab", "data_center"] else Color("#ddd5b7"))
		var door: Vector2 = space["door"]
		var left := door.x < 360
		var frame := Vector2(298 if left else 416, door.y - 13)
		draw_rect(Rect2(frame, Vector2(6, 26)), Color("#64bda7"))
		draw_rect(Rect2(frame + Vector2(0, 2), Vector2(6, 21)), Color("#315b61"))
		if player.distance_to(door) < 30:
			draw_rect(Rect2(frame - Vector2(2, 2), Vector2(10, 30)), Color("#fff0ac"), false, 2)
	for y in range(72, int(extent.y - 40), 92):
		draw_rect(Rect2(351, y, 18, 3), Color("#eeedcb"))
	draw_rect(Rect2(340, extent.y - 26, 40, 8), Color("#6ddab9"))
	_sign(Vector2(342, extent.y - 30), "SALIDA", 9)
	if Map.floor_count(room_id) > 1:
		Floors._stairs(self, Vector2(329, extent.y - 130))
		_sign(Vector2(312, extent.y - 137), "E: SUBIR / BAJAR", 9)


func _sign(point: Vector2, text: String, font_size: int) -> void:
	var font: Font = Neon.PIXEL_FONT
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	draw_rect(Rect2(point + Vector2(-2, -font_size), Vector2(width + 4, font_size + 4)), Color("#162c35"))
	draw_string(font, point, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color("#e3e5cb"))


func _draw_player() -> void:
	var pose := "side" if absf(facing.x) > absf(facing.y) else ("back" if facing.y < -0.4 else "front")
	var frame := posmod(int(stride * 0.45), 4) if moving and animations_enabled else 0
	var shadow := Vector2(15, 4) if room_id.is_empty() else Vector2(22, 5)
	draw_rect(Rect2(player.round() - shadow / 2, shadow), Color(0.08, 0.13, 0.14, 0.52))
	draw_texture_rect(Cast.player_texture(player_program, pose, frame), player_sprite_rect(), false)
	if daily.student_trait == "Cabeza de pollo":
		var head := player_sprite_rect().abs().get_center() - Vector2(5, 10)
		draw_rect(Rect2(head, Vector2(10, 9)), Color("#fff0cb"))
		draw_rect(Rect2(head + Vector2(3, -3), Vector2(5, 4)), Color("#d45740"))
		draw_rect(Rect2(head + Vector2(-2 if facing.x < 0 else 8, 5), Vector2(4, 2)), Color("#ffc052"))


func player_sprite_rect() -> Rect2:
	# Godot mirrors negative texture widths inside the same destination bounds.
	var extent := Scale.OUTDOOR_SIZE if room_id.is_empty() else Scale.PLAYER_SIZE
	var rect := Rect2(player.round() - Vector2(extent.x / 2, extent.y - extent.y / 16), extent)
	if facing.x < -0.4:
		rect.size.x *= -1
	return rect
