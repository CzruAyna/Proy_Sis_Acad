extends "res://tests/capture_frontend.gd"

const Map = preload("res://scripts/campus_map.gd")
const World = preload("res://scripts/campus_world.gd")
const Services = preload("res://scripts/campus_services_ui.gd")
const Labs = preload("res://scripts/campus_labs.gd")

func _run() -> void:
	target = ProjectSettings.globalize_path("res://.test-artifacts/revision-campus/despues/")
	DirAccess.make_dir_recursive_absolute(target)
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(1152, 720)
	root.content_scale_size = root.size
	game = PreviewGame.new()
	root.add_child(game)
	game.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	game.active_slot = 1
	game.draft_player_name = "Alex"
	game._create_solo_save("sistemas", "gestion_sistemas")
	game._show_exploration()
	var ui = game._explorer()
	var world = game.find_child("CampusWorld", true, false)
	world.set_process(false)
	world.player = World.vendor_positions()["pollo"] + Vector2(28, 24)
	world.camera = world.player
	world.context_changed.emit(world.interaction_text())
	world.queue_redraw()
	await _capture("01-tiendas")
	world.player = Map.building("decanato")["door"] + Vector2(0, 40)
	world.camera = world.player
	world.context_changed.emit(world.interaction_text())
	world.queue_redraw()
	await _capture("02-decanato")
	world.daily.student_trait = "Intolerancia a la lactosa"
	world.daily.minutes = 600
	world.clock_changed.emit(world.clock_text())
	world.enter_room("basicas","BAS-Q1")
	world.player = Vector2(Map.room_size(world.room_id,world.room_name).x / 2, 148)
	world.camera = world.player
	world.context_changed.emit(world.interaction_text())
	world.queue_redraw()
	await _capture("03-aula")
	for room in ["BAS-Q1", "BAS-Q2", "BAS-Q4", "CB-F4", "CU-F1", "LAF-FIS", "CB-AUD", "Taller 300", "Taller 301"]:
		if Map.room_layout("basicas", room)["panelled"] == Map.room_layout("basicas", "BAS-Q1")["panelled"]:
			continue
		_position(world, "basicas", room)
		await _capture("09-otra-aula")
		break
	for pair in [["sis_a", "LSIA-1"], ["sis_b", "LSIB-4"], ["quimica_lab", "CU-L-1"], ["fisica", "CU-20"], ["sis_a", Map.DATA_ROOM]]:
		_position(world, pair[0], pair[1])
		await _capture("10-" + str(pair[1]))
	world.leave_room()
	world.player = Map.SPAWN
	world.camera = world.player
	world.context_changed.emit(world.interaction_text())
	world.queue_redraw()
	await _capture("11-ingreso")
	ui.show_map()
	await _capture("04-mapa")
	var overview = game.find_child("CampusOverview", true, false)
	for i in 4:
		overview.change_zoom(1)
	await _capture("12-mapa-acercado")
	ui.show_directions()
	await _capture("05-guia")
	ui.show_vendor("kiosco")
	await _capture("06-kiosco")
	Services.experiment(ui, "CU-L-1")
	await _capture("13-practica")
	Services.experiment(ui, "CU-L-1", Labs.LESSONS["CU-L-1"][5])
	ui.show_copies("fotocopias")
	await _capture("14-fotocopias")
	Services._copy(ui, "fotocopias", "lab/CU-L-1")
	Services.review(ui, "lab/CU-L-1", ui.show_world)
	await _capture("15-repaso")
	Services.lab(ui)
	await _capture("16-carga")
	game._refresh_global_achievements()
	game._show_options()
	await _capture("07-opciones")
	game._show_titles()
	await _capture("08-logros")
	root.size = Vector2i(900, 640)
	root.content_scale_size = root.size
	game.settings["font_scale"] = 1.2
	ui.show_world()
	world = game.find_child("CampusWorld", true, false)
	world.set_process(false)
	_position(world, "basicas", "BAS-Q1")
	await _capture("17-compacto")
	ui.show_directions(1)
	await _capture("18-tiendas-compacto")
	game.queue_free()
	await process_frame
	quit(0)


func _position(world: Control, building: String, room: String) -> void:
	world.enter_room(building, room)
	world.player = Vector2(Map.room_size(building, room).x / 2, 146)
	world.camera = world.player
	world.context_changed.emit(world.interaction_text())
	world.queue_redraw()
