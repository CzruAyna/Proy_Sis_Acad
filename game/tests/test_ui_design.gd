extends SceneTree

const Components = preload("res://scripts/ui_components.gd")
const Icons = preload("res://scripts/ui_icons.gd")
class PreviewGame extends "res://tests/capture_frontend.gd".PreviewGame:
	pass

var assertions := 0
var failures: Array[String] = []
var game: Control


func _initialize() -> void:
	_run.call_deferred()


func _check(value: bool, message: String) -> void:
	assertions += 1
	if not value:
		failures.append(message)


func _settle() -> void:
	for frame in range(16):
		await process_frame


func _run() -> void:
	var viewport := SubViewport.new()
	root.add_child(viewport)
	game = PreviewGame.new()
	viewport.add_child(game)
	game.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	game.active_slot = 1
	game.draft_player_name = "Alex"
	for id in Icons.IDS:
		var icon := Icons.icon(id)
		_check(icon != null and icon.get_size() == Vector2(16, 16), "Icono pixel disponible: " + id)
	for dimensions in [Vector2i(900, 640), Vector2i(1152, 720)]:
		viewport.size = dimensions
		for scale in [0.8, 1.0, 1.2]:
			game.settings["font_scale"] = scale
			for program in game.Catalog.PROGRAMS:
				for mention in game.Catalog.mentions_for_program(program["id"]):
					game._create_solo_save(program["id"], mention["id"])
					await _settle()
					var tab := game.find_child("CampusTab_resumen", true, false) as Button
					_check(tab != null and tab.get_meta("selected", false), "Campus identifica la pestaña activa")
					var screen := Rect2(Vector2.ZERO, dimensions)
					for button in game.find_child("CampusNavigation", true, false).get_children():
						_check(screen.encloses(button.get_global_rect()), "Pestañas completas en " + str(dimensions) + " al " + str(scale))
						_check(button.icon != null and not button.get_theme_stylebox("normal") is StyleBoxEmpty, "Las acciones tienen icono y marco")
					var model_before := JSON.stringify(game.simulation.snapshot())
					game.find_child("CampusTab_materias", true, false).pressed.emit()
					await _settle()
					_check(game.find_child("CampusTab_materias", true, false).get_meta("selected", false), "Pulsar Materias actualiza el estado activo")
					_check(model_before == JSON.stringify(game.simulation.snapshot()), "Navegar no altera el expediente")
	game.settings["font_scale"] = 1.2
	game._create_solo_save("sistemas", "gestion_sistemas")
	for value in [59, 60, 79, 80, 100]:
		var indicator := Components.need(game, "Hambre", value, "food")
		game.add_child(indicator)
		_check(indicator.get_node("NeedBar").value == value, "Barra conserva el porcentaje real")
		_check(indicator.get_node("NeedLabel").text.contains(str(value) + "%"), "Necesidad identificable sin depender del color")
		_check(indicator.get_node("NeedLabel").text.begins_with("!") == (value >= 60), "Aviso textual desde el 60 por ciento")
		var expected := "danger" if value >= 80 else ("warning" if value >= 60 else "normal")
		_check(indicator.get_meta("need_state") == expected, "Umbral de necesidad: " + str(value))
		Components.update_need(indicator, 0)
		_check(indicator.get_node("NeedBar").value == 0 and not indicator.get_node("NeedLabel").text.begins_with("!"), "Comer actualiza y retira el aviso")
		indicator.queue_free()
	for kind in ["carta", "otra_carrera", "mencion", "carrera"]:
		game._campus().open_office(game._show_solo_hub, "decanato")
		game._campus()._new_request_form()
		game._campus()._change_form(kind, "kind")
		await _settle()
		_check(game.find_child("ProcedureForm", true, false) != null, "Formulario real en Decanato: " + kind)
		_check((game.find_child("RequestReason", true, false) != null) == (kind in ["carta", "otra_carrera"]), "Campos correspondientes al trámite: " + kind)
	game._create_solo_save("sistemas", "gestion_sistemas")
	game.simulation.state["history"] = []
	for key in game.simulation.curriculum():
		game.simulation.state["history"].append({"course_id": key, "term": 1, "score": 100.0, "passed": true, "origin": "ORDINARIA", "program_id": "sistemas", "mention_id": "gestion_sistemas", "credits": 1.0})
	game.simulation._refresh_indexes()
	game._show_campus_section("historial")
	await _settle()
	var pager = game.find_child("PageNavigator", true, false)
	var records := []
	for label in pager.content.find_children("*", "Label", true, false):
		if label.text.begins_with("Semestre cursado"):
			records.append(label)
	_check(records.size() == game.simulation.state["history"].size(), "El historial conserva todos los registros")
	var reachable := {}
	for index in pager.page_offsets.size():
		pager.go_to_page(index)
		await process_frame
		_check(pager.page_index == index, "Selección absoluta de página sin saltos acumulados")
		pager.go_to_page(index)
		_check(pager.page_index == index, "Repetir una página no avanza a otra")
		for label in records:
			if pager._page_clip.get_global_rect().grow(1).encloses(label.get_global_rect()):
				reachable[label.get_instance_id()] = true
	_check(reachable.size() == records.size(), "Cada registro histórico es alcanzable con los botones de página")
	game.simulation.state["history"][0]["program_id"] = "informatica"
	game.simulation.state["history"][0]["mention_id"] = "desarrollo_sw"
	game._show_campus_section("historial")
	await _settle()
	var origins := 0
	for label in game.find_child("PageContent", true, false).find_children("*", "Label", true, false):
		if label.text.begins_with("Plan "):
			origins += 1
		elif label.text.begins_with("Semestre cursado"):
			_check(label.text.contains(" · Plan "), "Cada intento identifica su origen cuando hay varios planes")
	_check(origins == 2, "Los planes diferentes se explican una vez en la cabecera")
	viewport.queue_free()
	await process_frame
	for failure in failures:
		push_error(failure)
	print("UI_DESIGN_TESTS: %d assertions, %d failures" % [assertions, failures.size()])
	quit(0 if failures.is_empty() else 1)
