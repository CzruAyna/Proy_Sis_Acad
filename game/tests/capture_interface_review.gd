extends "res://tests/capture_frontend.gd"


func _run() -> void:
	var stage := "antes" if OS.get_cmdline_user_args().has("--before") else "despues"
	target = ProjectSettings.globalize_path("res://../docs/evidencias/interfaz/" + stage + "/")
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
	await _capture("01-campus")
	game._show_campus_section("materias")
	await _capture("02-materias")
	game._campus().open_office(game._show_solo_hub, "decanato")
	game._campus()._new_request_form()
	await _capture("03-formulario-carta")
	game._show_exploration()
	game.exploration_ui.show_vendor("kiosco")
	await _capture("04-kiosco")
	game.exploration_ui.show_world()
	var world = game.find_child("CampusWorld", true, false)
	world.set_process(false)
	world.daily.hunger = 85
	world.daily.thirst = 65
	world.clock_changed.emit(world.clock_text())
	await _capture("05-necesidades")
	var request: Dictionary = game.simulation.state["procedures"][0]
	game.simulation.pay("matricula")
	for index in range(3):
		var step: Dictionary = game.SimulationProcedures.current_step(game.simulation.procedure(str(request["id"])))
		game.simulation.advance_procedure(str(request["id"]), str(step["office"]))
	game.simulation.start_term()
	game._start_subject(str(game.simulation.state["enrollments"].keys()[0]))
	await _capture("06-examen")
	game._create_solo_save("informatica", "desarrollo_sw")
	await _capture("07-campus-informatica")
	root.size = Vector2i(900, 640)
	root.content_scale_size = root.size
	game.settings["font_scale"] = 1.2
	game._show_campus_section("materias")
	await _capture("08-compacto-texto120")
	game.queue_free()
	await process_frame
	quit(0)
