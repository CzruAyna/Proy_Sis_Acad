extends "res://tests/test_compact_navigation.gd"

const Achievements = preload("res://scripts/achievement_catalog.gd")
const Daily = preload("res://scripts/campus_daily.gd")


func _press(key: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = key
	event.pressed = true
	viewport.push_input(event, true)
	event.pressed = false
	viewport.push_input(event, true)
	await _settle()


func _capture(title: String) -> void:
	if not OS.get_cmdline_user_args().has("--capture"):
		return
	await RenderingServer.frame_post_draw
	var folder := ProjectSettings.globalize_path("res://.test-artifacts/logros/")
	DirAccess.make_dir_recursive_absolute(folder)
	_check(viewport.get_texture().get_image().save_png(folder.path_join(title + ".png")) == OK, "Captura " + title)


func _check_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("game", "fullscreen", false)
	config.set_value("game", "low_performance", "false")
	config.set_value("game", "animations", false)
	for invalid in [NAN, INF, -1, 0.01, 30.0, "120%", {}]:
		config.set_value("game", "font_scale", invalid)
		game._read_settings(config)
		_check(game.settings["font_scale"] == 1.2 and not game.settings["low_performance"], "Se recuperan opciones dañadas")
		_check(not game.settings["fullscreen"] and not game.settings["animations"], "Se conservan las opciones válidas")
		_check(not game._settings_notice.is_empty(), "El juego explica la recuperación")
	config.set_value("game", "font_scale", 1)
	config.set_value("game", "low_performance", false)
	game._read_settings(config)
	_check(game.settings["font_scale"] == 1.0 and game._settings_notice.is_empty(), "Se acepta el 100 % guardado como entero")


func _check_catalog() -> void:
	var profile := {}
	var daily := Daily.new()
	daily.shops = {"kiosco": true, "comedor": true, "pollo": true, "cafe": true, "tienda": true, "otro": true}
	daily.notes = {"1/tema": {"title": "Física", "lines": ["F = ma"]}}
	var run := {"campus_exploration": {"daily": daily.snapshot()}}
	Achievements.evaluate(profile, run)
	_check(not profile["achievement_ids"].has("all_shops"), "Los identificadores desconocidos no suman al catálogo")
	var catalog := Achievements.presentation(profile, run)
	for item in catalog["public"]:
		if item["id"] == "all_shops":
			_check(item["progress"] == 5 and item["target"] == Daily.VENDORS.size(), "Progreso basado en puestos distintos")
		if item["id"] == "notebook":
			_check(item["progress"] == 1 and item["target"] == 3, "Progreso basado en apuntes válidos")
	daily.buy("camion", "milanesa")
	daily.photocopy("fotocopias", "1/tema")
	daily.lab_complete = true
	run["campus_exploration"]["daily"] = daily.snapshot()
	_check(Achievements.evaluate(profile, run), "Las nuevas acciones desbloquean logros")
	for id in ["all_shops", "first_copy", "data_lab"]:
		_check(profile["achievement_ids"].count(id) == 1, "Logro persistente " + id)
	_check(not Achievements.evaluate(profile, run), "No se vuelve a conceder una medalla")
	_check(Achievements.presentation(profile)["public_unlocked"] == 3, "Persistencia del catálogo al cerrar la partida")
	var invalid := {"campus_exploration": {"daily": {"copies": {"inventada": true}, "notes": {"x": 3, "y": {}, "z": null}}}}
	var fresh := {}
	Achievements.evaluate(fresh, invalid)
	_check(fresh["achievement_ids"].is_empty(), "Los registros incompletos no conceden logros")


func _run() -> void:
	viewport = SubViewport.new()
	viewport.size = Vector2i(900, 640)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	game = TestGame.new()
	viewport.add_child(game)
	game.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_check_settings()
	_check_catalog()
	game.settings["font_scale"] = 1.2
	game._show_options()
	for index in 3:
		await _press(KEY_1 + index)
		var tabs := game.find_child("OptionsCategories", true, false) as TabContainer
		_check(tabs.current_tab == index, "Se abre la categoría por teclado")
		await _inspect("opciones")
		await _capture("opciones-%d" % index)
	await _press(KEY_2)
	game.find_child("TextScale80", true, false).pressed.emit()
	await _settle()
	var scale_button := game.find_child("TextScale80", true, false) as Button
	_check(scale_button.get_meta("selected") and scale_button.has_focus(), "Se conserva el foco en el tamaño elegido")
	await _press(KEY_DOWN)
	await _press(KEY_ENTER)
	_check(game.settings["font_scale"] == 1.0, "Se elige el tamaño de texto con las flechas y Enter")
	await _press(KEY_ESCAPE)
	_check(game.find_child("MainMenuPanel", true, false) != null, "Esc vuelve al inicio")
	game.settings["font_scale"] = 1.2
	game._show_global_achievements()
	await _inspect("catálogo")
	await _press(KEY_3)
	_check(game.find_child("AchievementGroup2", true, false).get_meta("selected"), "Filtrar sin tener una partida")
	_check(game.find_child("Achievement_notebook", true, false) == null, "El filtro de ganados omite las metas pendientes")
	game.active_slot = 1
	game.draft_player_name = "Prueba compacta"
	game._create_solo_save("informatica", "desarrollo_sw")
	game.current_profile["campus_exploration"] = {"daily": {"lab_complete": true, "shops": {"kiosco": true, "comedor": true}, "notes": {"curso": {"title": "Física", "lines": ["F = ma"]}}}}
	var original := JSON.stringify(game.simulation.snapshot())
	await _press(KEY_O)
	_check(game.find_child("OptionsCategories", true, false) != null, "O abre Opciones desde el campus")
	_check(game.find_child("PlayerIdentity", true, false) != null and game._current_theme["program_id"] == "informatica", "Opciones conserva la identidad de la partida")
	await _inspect("opciones")
	await _press(KEY_ESCAPE)
	_check(game.find_child("CampusOptions", true, false) != null, "Opciones regresa a la partida")
	await _press(KEY_L)
	_check(game.find_child("AchievementFilters", true, false) != null, "L abre los logros en Tu campus")
	await _inspect("logros")
	await _capture("logros")
	var card := game.find_child("Achievement_all_shops", true, false)
	var bar := card.find_child("AchievementProgress", true, false) as ProgressBar
	_check(bar.value == 2 and bar.max_value == 6, "La barra de puestos muestra el progreso de la partida")
	await _press(KEY_PAGEDOWN)
	_check(game.find_child("PageNavigator", true, false).page_index == 1, "Av Pág muestra otros logros")
	await _press(KEY_DOWN)
	_check(game.find_child("AchievementGroup0", true, false).has_focus(), "Las flechas alcanzan los filtros del catálogo")
	await _press(KEY_2)
	_check(game.find_child("Achievement_data_lab", true, false) == null, "El filtro de pendientes omite los logros ganados")
	await _press(KEY_3)
	_check(game.find_child("Achievement_data_lab", true, false).get_meta("unlocked"), "Se ve la medalla conseguida")
	await _press(KEY_4)
	_check(game.find_child("SecretMedals", true, false).get_child_count() == 5, "Se muestran solo siluetas de secretos")
	_check(game.find_child("Achievement_secret_map", true, false) == null, "No se filtra el secreto")
	await _capture("secretos")
	await _press(KEY_ESCAPE)
	_check(game.find_child("CampusAchievements", true, false) != null, "Esc regresa al campus")
	_check(JSON.stringify(game.simulation.snapshot()) == original, "Consultar logros no altera el expediente")
	viewport.queue_free()
	await process_frame
	for failure in failures:
		push_error(failure)
	print("OPTIONS_ACHIEVEMENTS_TESTS: %d assertions, %d failures" % [assertions, failures.size()])
	quit(0 if failures.is_empty() else 1)
