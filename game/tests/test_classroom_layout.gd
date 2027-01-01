extends SceneTree

const Map = preload("res://scripts/campus_map.gd")
const World = preload("res://scripts/campus_world.gd")
const Layout = preload("res://scripts/campus_room_layout.gd")
const Art = preload("res://scripts/campus_room_art.gd")
const Scale = preload("res://scripts/campus_scale.gd")
const Classes = preload("res://scripts/campus_classes.gd")
const Labs = preload("res://scripts/campus_labs.gd")

var assertions := 0
var failures: Array[String] = []
var seat_counts := {}
var footprints := {}
var rooms := 0
var science_labs := 0
var data_rooms := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, message: String) -> void:
	assertions += 1
	if not ok:
		failures.append(message)
		push_error(message)


func _run() -> void:
	var world := World.new()
	var activities: Array[String] = []
	world.activity_requested.connect(func(_building: Dictionary, room: String) -> void: activities.append(room))
	for building in Map.buildings():
		var id: String = building["id"]
		for level in Map.floor_count(id):
			for space in Map.floor_rooms(id, level):
				if space["kind"] in Layout.TEACHING_ROOMS or space["kind"] in ["data_center", "physics_lab", "chemistry_lab"]:
					var room: String = space["id"]
					_check_room(world, id, room, level)
					activities.clear()
					world.interact()
					_check(activities == [room], room + " permite consultar la actividad desde el frente.")
					world.paused = false
	_check(rooms > 0 and data_rooms == 1, "La revisión incluye aulas y el centro de datos recreado.")
	_check(footprints.size() >= 4, "Las aulas varían en ancho y profundidad.")
	_check(seat_counts.size() >= 5, "Hay distintas cantidades de sillas.")
	_check_reproducibility()
	if OS.get_cmdline_user_args().has("--capture"):
		await _capture_rooms(world)
	world.free()
	print("Aulas: %d, capacidades distintas: %d, laboratorios de ciencias: %d, centro de datos: %d" % [rooms, seat_counts.size(), science_labs, data_rooms])
	print("CLASSROOM_LAYOUT_TESTS: %d assertions, %d failures" % [assertions, failures.size()])
	quit(0 if failures.is_empty() else 1)


func _check_room(world: Control, id: String, room: String, level: int) -> void:
	_check(world.enter_room(id, room) and world.floor_level == level, room + " conecta con su planta.")
	var layout := Map.room_layout(id, room)
	var size: Vector2 = layout["size"]
	var floor_area := Rect2(22, 30, size.x - 44, size.y - 50)
	var center := size.x * 0.5
	_check(layout.is_read_only() and layout["items"].is_read_only() and layout["obstacles"].is_read_only(),
		room + " mantiene la misma geometría para dibujo y colisión.")
	_check(world._can_stand(world.player) and world._can_stand(layout["exit"]), room + " cuenta con acceso libre.")
	var items: Array = layout["items"]
	var obstacles := Map.interior_obstacles(id, room, level)
	_check(items.size() == obstacles.size(), room + " registra una colisión por mueble.")
	var kinds := {}
	var seats := 0
	for index in items.size():
		var item: Dictionary = items[index]
		var rect: Rect2 = item["rect"]
		kinds[item["kind"]] = true
		_check(floor_area.encloses(rect) and not world._can_stand(rect.get_center()) and obstacles.has(rect),
			room + " tiene mobiliario sólido dentro de las paredes.")
		if layout["kind"] != "data_center":
			_check(not rect.intersects(Rect2(center - 201, 15, 402, 88)), room + " deja la pizarra libre de mobiliario.")
		for other in range(index):
			if rect.intersects(items[other]["rect"]):
				_check(false, "%s tiene dos muebles superpuestos en %s." % [room, rect])
		# The center aisle connects to each row with clearance for the player's feet.
		var approach := Vector2(rect.get_center().x, rect.end.y + Layout.CROSS_AISLE * 0.5)
		var junction := Vector2(center, approach.y)
		_check(world._can_stand(approach) and _clear_segment(obstacles, junction, approach),
			"%s tiene un corredor transversal hasta %s." % [room, rect])
		if item["kind"] == "tablet_chair":
			_check(rect.size == Vector2(Layout.CHAIR_SIZE), room + " conserva una sola silla con su paleta por puesto.")
			seats += 1
		elif item["kind"] == "computer":
			_check(item["seat_x"] >= 13 and item["seat_x"] + 13 <= rect.size.x, room + " mantiene la silla dentro del puesto.")
			seats += 1
	if layout["kind"] == "data_center":
		data_rooms += 1
		_check(layout["provisional"] and kinds.has("rack") and kinds.has("console"), "Sala técnica simulada con servidores y consolas.")
	elif layout["kind"] in ["physics_lab", "chemistry_lab"]:
		science_labs += 1
		_check(kinds.has("experiment") and Labs.LESSONS.has(room), room + " tiene prácticas y material de laboratorio.")
	else:
		rooms += 1
		footprints[size] = true
		seat_counts[seats] = true
		_check(size.x >= 800 and size.y >= 600 and seats > 0 and kinds.has("lectern"), room + " es amplia y tiene zona docente.")
		if layout["kind"] == "classroom":
			_check(kinds.has("tablet_chair") and not kinds.has("bench") and not kinds.has("desk"), room + " usa sillas individuales.")
		else:
			_check(kinds.has("computer") and kinds.has("rack"), room + " tiene equipamiento informático.")
		for line in Art._idle_board(layout, Art._room_theme(layout)):
			_check(Art.FONT.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x <= 296,
				room + " permite leer la línea completa de la pizarra.")
	var front := Vector2(center, 80)
	_check(_clear_segment(obstacles, world.player, front), room + " tiene un pasillo central continuo.")
	for step in 60:
		if world.player.y <= front.y:
			break
		world.move_player(Vector2.UP, 0.08)
	_check(world.player.y <= front.y, room + " permite caminar desde la puerta hasta el frente.")


func _clear_segment(obstacles: Array[Rect2], a: Vector2, b: Vector2) -> bool:
	var path := Rect2(a, b - a).abs().grow(Scale.FOOT_RADIUS)
	for rect in obstacles:
		if rect.intersects(path):
			return false
	return true


func _check_reproducibility() -> void:
	var first := Map.room_layout("basicas", "BAS-Q1")
	_check(is_same(first, Map.room_layout("basicas", "BAS-Q1")), "Redibujar reutiliza el perfil de sala.")
	Layout._cache.clear()
	seed(507)
	var expected := randi()
	seed(507)
	Map.room_layout("sis_a", "LSIA-1")
	var rebuilt := Map.room_layout("basicas", "BAS-Q1")
	_check(randi() == expected, "El mobiliario no consume azar de la partida.")
	_check(rebuilt == first, "La distribución se conserva al reconstruir el aula en otro orden.")


func _capture_rooms(world: Control) -> void:
	var directory := ProjectSettings.globalize_path("res://.test-artifacts/aulas-pruebas/capturas")
	DirAccess.make_dir_recursive_absolute(directory)
	var viewport := SubViewport.new()
	viewport.size = Vector2i(1200, 780)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	viewport.add_child(world)
	world.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	world.set_process(false)
	world.class_schedule = Classes.workshops()
	var examples := {}
	for row in world.class_schedule:
		var layout := Map.room_layout(row["building"], row["room"])
		if layout["kind"] == "classroom":
			examples["madera" if layout["panelled"] else "ladrillo"] = row
	_check(examples.size() == 2, "Los talleres representan ambas ambientaciones.")
	examples["servidores"] = {"building": Map.DATA_BUILDING, "room": Map.DATA_ROOM}
	examples["fisica"] = {"building": "fisica", "room": "CU-19"}
	examples["quimica"] = {"building": "quimica_lab", "room": "CU-L-1"}
	examples["computacion"] = {"building": "sis_a", "room": "LSIA-1"}
	for style in examples:
		var row: Dictionary = examples[style]
		if row.has("start"):
			world.daily.minutes = Classes.next_start(row, 0) + 40
		world.enter_room(row["building"], row["room"])
		world.player.y = 144
		world.camera = world.player
		world.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var image := viewport.get_texture().get_image()
		_check(image.save_png(directory.path_join(style + ".png")) == OK, "Captura de " + row["room"])
		print("CAPTURE ", style, " ", row["room"])
	viewport.remove_child(world)
	viewport.free()
